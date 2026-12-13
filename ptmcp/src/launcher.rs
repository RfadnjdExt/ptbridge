// language: Rust, file: ptmcp/src/launcher.rs, target: Windows 11, MSVC
// --up: everything the retired PowerShell launcher did, inside the binary.
//
// The port bind replaces "kill whatever owns :8080". The OS already arbitrates
// that resource, so a second launcher simply fails to bind - no process-name
// regex, which had already killed the caller's own shell twice.

use std::fs;
use std::io::Write;
use std::net::TcpListener;
use std::path::{Path, PathBuf};
use std::process::{Child, Command, Stdio};
use std::sync::atomic::{AtomicIsize, Ordering};
use std::time::{Duration, Instant};

const DEFAULT_HOST: &str = "ptbridge.mettameilia.my.id";
const DEFAULT_ORIGINS: &str = concat!(
    "https://claude.ai,https://www.claude.ai,",
    "https://claude.com,https://www.claude.com,",
    "https://console.anthropic.com,https://anthropic.com"
);
const TUNNEL_WAIT: Duration = Duration::from_secs(20);
const PT_START_TIMEOUT: Duration = Duration::from_secs(60);

pub struct Options {
    pub port: u16,
    pub tunnel: bool,
    pub hostname: String,
    pub token: Option<String>,
    pub rotate: bool,
    /// None disables the origin lock entirely
    pub origins: Option<String>,
}

fn flag(args: &[String], name: &str) -> bool {
    args.iter().any(|a| a == name)
}

fn value(args: &[String], name: &str) -> Option<String> {
    let mut it = args.iter();
    while let Some(a) = it.next() {
        if a == name {
            return it.next().cloned();
        }
        if let Some(v) = a.strip_prefix(&format!("{}=", name)) {
            return Some(v.to_string());
        }
    }
    None
}

/// Some(..) only when --up was asked for; any other invocation stays a
/// transport-only or stdio run.
pub fn parse(args: &[String]) -> Option<Options> {
    if !flag(args, "--up") {
        return None;
    }
    let port = value(args, "--port")
        .and_then(|v| v.parse::<u16>().ok())
        .unwrap_or(8080);
    let origins = if flag(args, "--no-origin-lock") {
        None
    } else {
        Some(value(args, "--trusted-origins").unwrap_or_else(|| DEFAULT_ORIGINS.to_string()))
    };
    Some(Options {
        port,
        tunnel: !flag(args, "--no-tunnel"),
        hostname: value(args, "--hostname").unwrap_or_else(|| DEFAULT_HOST.to_string()),
        token: value(args, "--token"),
        rotate: flag(args, "--rotate-token"),
        origins,
    })
}

// ---------------------------------------------------------------- paths

fn env_path(key: &str) -> PathBuf {
    PathBuf::from(std::env::var(key).unwrap_or_default())
}

fn token_path() -> PathBuf {
    env_path("LOCALAPPDATA")
        .join("ptbridge")
        .join("proxy.token")
}

fn connector_token_path() -> PathBuf {
    env_path("USERPROFILE")
        .join(".cloudflared")
        .join("ptbridge.token")
}

fn tunnel_log_path() -> PathBuf {
    env_path("TEMP").join("cloudflared_tunnel.log")
}

// ---------------------------------------------------------------- packet tracer

pub(crate) fn pt_pids() -> Vec<u32> {
    use std::ptr::null;
    use windows_sys::Win32::Foundation::{CloseHandle, HANDLE};
    use windows_sys::Win32::System::Diagnostics::ToolHelp::{
        CreateToolhelp32Snapshot, Process32FirstW, Process32NextW, PROCESSENTRY32W,
        TH32CS_SNAPPROCESS,
    };

    const INVALID: isize = -1;
    let mut out = Vec::new();
    unsafe {
        let snap = CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0);
        if snap == INVALID as HANDLE {
            return out;
        }
        let mut e: PROCESSENTRY32W = std::mem::zeroed();
        e.dwSize = std::mem::size_of::<PROCESSENTRY32W>() as u32;
        if Process32FirstW(snap, &mut e) != 0 {
            loop {
                let units: Vec<u16> = e
                    .szExeFile
                    .iter()
                    .copied()
                    .take_while(|c| *c != 0)
                    .collect();
                let name = String::from_utf16_lossy(&units).to_ascii_lowercase();
                if name.contains("packettracer") || name.contains("ptseplayer") {
                    out.push(e.th32ProcessID);
                }
                if Process32NextW(snap, &mut e) == 0 {
                    break;
                }
            }
        }
        CloseHandle(snap);
    }
    let _ = null::<u16>();
    out
}

pub(crate) fn find_packet_tracer() -> Option<PathBuf> {
    let root = Path::new("C:\\Program Files");
    let mut best: Option<PathBuf> = None;
    if let Ok(dir) = fs::read_dir(root) {
        for entry in dir.flatten() {
            let name = entry.file_name().to_string_lossy().to_lowercase();
            if !name.starts_with("cisco packet tracer") {
                continue;
            }
            let exe = entry.path().join("bin").join("PacketTracer.exe");
            if exe.is_file() {
                // highest version string wins by lexical order on the directory name
                if best.as_ref().map(|b| &exe > b).unwrap_or(true) {
                    best = Some(exe);
                }
            }
        }
    }
    best
}

fn wait_for_port(budget: Duration) -> Option<u16> {
    let deadline = Instant::now() + budget;
    loop {
        if let Some(port) = crate::discover_ports(crate::PT_PORT_MAX).into_iter().next() {
            return Some(port);
        }
        if Instant::now() >= deadline {
            return None;
        }
        std::thread::sleep(Duration::from_millis(250));
    }
}

/// Spawns Packet Tracer on `file` (or bare when None) and waits for its IPC port.
fn spawn_packet_tracer(exe: &Path, file: Option<&str>) -> Result<(), String> {
    const DETACHED_PROCESS: u32 = 0x0000_0008;
    const CREATE_NEW_PROCESS_GROUP: u32 = 0x0000_0200;
    use std::os::windows::process::CommandExt;
    let mut cmd = Command::new(exe);
    if let Some(f) = file {
        cmd.arg(f);
    }
    cmd.stdin(Stdio::null())
        .stdout(Stdio::null())
        .stderr(Stdio::null())
        .creation_flags(DETACHED_PROCESS | CREATE_NEW_PROCESS_GROUP)
        .spawn()
        .map_err(|e| format!("failed to start {}: {}", exe.display(), e))?;
    Ok(())
}

/// Starts Packet Tracer if it is not already running and returns the IPC port
/// it is listening on, if one was found.
fn prepare_packet_tracer() -> Option<u16> {
    let running = pt_pids();
    if running.is_empty() {
        print!("      Starting Packet Tracer... ");
        let _ = std::io::stdout().flush();
        match find_packet_tracer() {
            Some(exe) => {
                // A bare PT sits on its start screen with no IPC listener, so the
                // bridge is deaf until someone opens a file. Reopen the last lab.
                let hint = crate::last_workspace_hint();
                let _ = spawn_packet_tracer(&exe, hint.as_deref());
                match &hint {
                    Some(f) => println!("spawned with {}", f),
                    None => println!("spawned"),
                }
                // Give a small lab time to load so the first tool call finds the
                // port instead of spawning a second PT window for the same file.
                let _ = wait_for_port(Duration::from_secs(10));
            }
            None => {
                println!("not installed");
                println!("      No Cisco Packet Tracer under C:\\Program Files. Start it by hand.");
            }
        }
    } else {
        println!("      Already running (pid {}).", running[0]);
    }

    // A workspace file must be open before the IPC listener binds, so probing is
    // cheap when PT is idle and authoritative when it is not.
    let found = crate::discover_ports(crate::PT_PORT_MAX);
    if let Some(port) = found.first().copied() {
        crate::SELECTED_PORT.store(port, Ordering::SeqCst);
        println!("      IPC on port {}", port);
        if found.len() > 1 {
            let all: Vec<String> = found.iter().map(|p| p.to_string()).collect();
            println!(
                "      {} instances listening ({}); pinned to {}, use select_instance to switch",
                found.len(),
                all.join(", "),
                port
            );
        }
        Some(port)
    } else {
        println!("      No IPC listener in 39000-39100 yet; tools will retry on first call.");
        None
    }
}

pub(crate) fn ensure_packet_tracer(workspace: Option<&str>) -> Result<u16, String> {
    use std::sync::Mutex;
    static SPAWN_LOCK: Mutex<()> = Mutex::new(());
    let _guard = SPAWN_LOCK.lock().unwrap_or_else(|e| e.into_inner());

    if let Some(port) = crate::discover_ports(crate::PT_PORT_MAX).into_iter().next() {
        return Ok(port);
    }

    let running = pt_pids();
    let mut reopen = None;
    if !running.is_empty() {
        // PT up but deaf is normally a modal dialog. When no dialog is holding it,
        // it is either still loading or idling on its start screen.
        let blocked = !crate::dialogs::blockers().is_empty();
        if !blocked {
            if let Some(port) = wait_for_port(Duration::from_secs(20)) {
                crate::SELECTED_PORT.store(port, Ordering::SeqCst);
                return Ok(port);
            }
        }
        match workspace {
            Some(f) if !blocked => reopen = Some(f),
            _ => {
                return Err(format!(
                    "Packet Tracer is running (pid {}) but nothing answered on {}-{}. It is still loading the workspace, or a modal dialog is holding it - call dialog_status, answer it with choose_dialog, then retry.",
                    running[0],
                    crate::PT_PORT,
                    crate::PT_PORT_MAX
                ))
            }
        }
    }

    let file = match reopen {
        Some(f) => f.to_string(),
        None => workspace.map(str::to_string).ok_or_else(|| {
            format!(
                "[no_path] Packet Tracer is not running and the bridge has no workspace to open, so it cannot start it: PT binds {}-{} only once a .pkt is loaded. Set PTBRIDGE_WORKSPACE to a .pkt path, or open one by hand.",
                crate::PT_PORT, crate::PT_PORT_MAX
            )
        })?,
    };

    let path = Path::new(&file);
    if !path.is_file() {
        return Err(format!(
            "[no_path] workspace for auto-start does not exist: {}",
            file
        ));
    }

    let exe = find_packet_tracer().ok_or_else(|| {
        "Packet Tracer is not installed under C:\\Program Files - start it by hand.".to_string()
    })?;

    spawn_packet_tracer(&exe, Some(&file))?;

    let deadline = Instant::now() + PT_START_TIMEOUT;
    while Instant::now() < deadline {
        std::thread::sleep(Duration::from_millis(250));
        if let Some(port) = crate::discover_ports(crate::PT_PORT_MAX).into_iter().next() {
            return Ok(port);
        }
    }

    Err(format!(
        "started {} with {} but nothing answered on {}-{} within {} s. Look at the window for a dialog, then call dialog_status.",
        exe.display(),
        file,
        crate::PT_PORT,
        crate::PT_PORT_MAX,
        PT_START_TIMEOUT.as_secs()
    ))
}

// ---------------------------------------------------------------- token

fn random_hex(n: usize) -> Result<String, String> {
    use windows_sys::Win32::Security::Cryptography::{
        BCryptGenRandom, BCRYPT_USE_SYSTEM_PREFERRED_RNG,
    };
    let mut buf = vec![0u8; n];
    let status = unsafe {
        BCryptGenRandom(
            std::ptr::null_mut(),
            buf.as_mut_ptr(),
            buf.len() as u32,
            BCRYPT_USE_SYSTEM_PREFERRED_RNG,
        )
    };
    if status != 0 {
        return Err(format!("BCryptGenRandom failed (0x{:08x})", status as u32));
    }
    Ok(buf.iter().map(|b| format!("{:02x}", b)).collect())
}

fn resolve_token(o: &Options) -> Result<String, String> {
    if o.rotate {
        return mint_token();
    }
    if let Some(t) = &o.token {
        if t.len() >= 16 {
            return Ok(t.clone());
        }
        return Err("--token must be at least 16 characters".into());
    }
    let path = token_path();
    if let Ok(raw) = fs::read_to_string(&path) {
        let t = raw.trim().to_string();
        if t.len() >= 16 {
            return Ok(t);
        }
    }
    let t = mint_token()?;
    if let Some(dir) = path.parent() {
        let _ = fs::create_dir_all(dir);
    }
    fs::write(&path, &t)
        .map_err(|e| format!("cannot persist token to {}: {}", path.display(), e))?;
    Ok(t)
}

fn mint_token() -> Result<String, String> {
    let t = random_hex(24)?;
    let path = token_path();
    if let Some(dir) = path.parent() {
        let _ = fs::create_dir_all(dir);
    }
    let _ = fs::write(&path, &t);
    Ok(t)
}

// ---------------------------------------------------------------- cloudflared

fn find_cloudflared() -> Option<PathBuf> {
    let mut cands: Vec<PathBuf> = Vec::new();
    if let Ok(exe) = std::env::current_exe() {
        if let Some(dir) = exe.parent() {
            cands.push(dir.join("cloudflared.exe"));
            if let Some(up) = dir.parent() {
                cands.push(up.join("cloudflared.exe"));
            }
        }
    }
    cands.push(
        env_path("USERPROFILE")
            .join("Downloads")
            .join("cloudflared.exe"),
    );
    for c in &cands {
        if c.is_file() {
            return Some(c.clone());
        }
    }
    // PATH last: no dependency, just ask the shell's own resolver
    let out = Command::new("where.exe").arg("cloudflared").output().ok()?;
    if !out.status.success() {
        return None;
    }
    let first = String::from_utf8_lossy(&out.stdout)
        .lines()
        .next()?
        .trim()
        .to_string();
    let p = PathBuf::from(first);
    p.is_file().then_some(p)
}

/// The job handle is deliberately never closed: KILL_ON_JOB_CLOSE fires when the
/// last handle goes away, so the connector dies with this process even if the
/// process is killed by a panic abort rather than a clean shutdown.
static JOB: AtomicIsize = AtomicIsize::new(0);

fn spawn_killed_with_us(mut cmd: Command) -> std::io::Result<Child> {
    use windows_sys::Win32::System::JobObjects::{
        AssignProcessToJobObject, CreateJobObjectW, JobObjectExtendedLimitInformation,
        SetInformationJobObject, JOBOBJECT_EXTENDED_LIMIT_INFORMATION,
        JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE,
    };
    let child = cmd.spawn()?;
    #[cfg(windows)]
    unsafe {
        use std::os::windows::io::AsRawHandle;
        let job = CreateJobObjectW(std::ptr::null(), std::ptr::null());
        if job.is_null() {
            return Ok(child);
        }
        let mut info: JOBOBJECT_EXTENDED_LIMIT_INFORMATION = std::mem::zeroed();
        info.BasicLimitInformation.LimitFlags = JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE;
        let ok = SetInformationJobObject(
            job,
            JobObjectExtendedLimitInformation,
            &info as *const _ as *const _,
            std::mem::size_of::<JOBOBJECT_EXTENDED_LIMIT_INFORMATION>() as u32,
        ) != 0;
        if ok {
            AssignProcessToJobObject(job, child.as_raw_handle() as *mut _);
            JOB.store(job as isize, Ordering::SeqCst);
        }
    }
    Ok(child)
}

fn start_tunnel(hostname: &str) -> Result<Child, String> {
    let exe = find_cloudflared().ok_or_else(|| {
        "cloudflared.exe not found (exe dir, repo root, %USERPROFILE%\\Downloads, PATH)".to_string()
    })?;
    let token = connector_token_path();
    if !token.is_file() {
        return Err(format!(
            "no connector token at {} - run setup_tunnel.ps1 first, or pass --no-tunnel",
            token.display()
        ));
    }
    let log = tunnel_log_path();
    let _ = fs::remove_file(&log);
    let log_file =
        fs::File::create(&log).map_err(|e| format!("cannot create {}: {}", log.display(), e))?;

    println!("      Opening named Cloudflare Tunnel ({})...", hostname);
    let mut cmd = Command::new(&exe);
    cmd.arg("tunnel")
        .arg("--no-autoupdate")
        .arg("--loglevel")
        .arg("info")
        .arg("run")
        .arg("--token-file")
        .arg(&token)
        .stdin(Stdio::null())
        .stdout(Stdio::null())
        .stderr(Stdio::from(log_file));
    let mut child = spawn_killed_with_us(cmd).map_err(|e| format!("spawn cloudflared: {}", e))?;

    let deadline = Instant::now() + TUNNEL_WAIT;
    loop {
        if let Ok(Some(status)) = child.try_wait() {
            return Err(format!(
                "connector exited ({}) - see {}",
                status,
                log.display()
            ));
        }
        if fs::read_to_string(&log)
            .map(|s| s.contains("Registered tunnel connection"))
            .unwrap_or(false)
        {
            return Ok(child);
        }
        if Instant::now() >= deadline {
            // still alive, just slow: the connector retries on its own
            return Ok(child);
        }
        std::thread::sleep(Duration::from_millis(400));
    }
}

// ---------------------------------------------------------------- clipboard

fn copy_to_clipboard(text: &str) -> bool {
    use windows_sys::Win32::System::DataExchange::{
        CloseClipboard, EmptyClipboard, OpenClipboard, SetClipboardData,
    };
    use windows_sys::Win32::System::Memory::{
        GlobalAlloc, GlobalLock, GlobalUnlock, GMEM_MOVEABLE,
    };

    const CF_UNICODETEXT: u32 = 13;
    unsafe {
        if OpenClipboard(std::ptr::null_mut()) == 0 {
            return false;
        }
        EmptyClipboard();
        let units: Vec<u16> = text.encode_utf16().chain(std::iter::once(0)).collect();
        let bytes = units.len() * 2;
        let mem = GlobalAlloc(GMEM_MOVEABLE, bytes);
        if mem.is_null() {
            CloseClipboard();
            return false;
        }
        let dst = GlobalLock(mem);
        if dst.is_null() {
            CloseClipboard();
            return false;
        }
        std::ptr::copy_nonoverlapping(units.as_ptr() as *const u8, dst as *mut u8, bytes);
        GlobalUnlock(mem);
        // on success the system owns the block, so it must not be freed here
        let ok = !SetClipboardData(CF_UNICODETEXT, mem).is_null();
        CloseClipboard();
        ok
    }
}

// ---------------------------------------------------------------- run

pub fn run(o: Options) -> ! {
    println!("============================================================");
    println!("  PT Bridge MCP Server (built-in Streamable HTTP)");
    println!("============================================================");
    println!(
        "[i] binary: {}",
        std::env::current_exe()
            .map(|p| p.display().to_string())
            .unwrap_or_else(|_| "?".into())
    );

    println!("[1/3] Reserving 127.0.0.1:{}...", o.port);
    let listener: TcpListener = match crate::http::bind("127.0.0.1", o.port) {
        Ok(l) => l,
        Err(e) => {
            println!("      [!] cannot bind 127.0.0.1:{} - {}", o.port, e);
            println!("      Something already serves that port, so this launcher stops here.");
            println!("      Find it with:  netstat -ano | findstr :{}", o.port);
            crate::crashlog::exit_with(
                1,
                format!("launcher: cannot bind 127.0.0.1:{}: {}", o.port, e),
            );
        }
    };
    println!("      Port reserved. A second launcher fails this step, which is the guard.");
    crate::crashlog::note(format!("launcher: reserved 127.0.0.1:{}", o.port));

    println!("[2/3] Packet Tracer");
    prepare_packet_tracer();

    let token = match resolve_token(&o) {
        Ok(t) => t,
        Err(e) => {
            println!("[!] {}", e);
            crate::crashlog::exit_with(1, format!("launcher: token: {}", e));
        }
    };
    std::env::set_var("PTBRIDGE_TOKEN", &token);
    std::env::set_var("PTBRIDGE_BIND", "127.0.0.1");
    if o.tunnel {
        std::env::set_var("PTBRIDGE_PUBLIC_URL", format!("https://{}", o.hostname));
    }
    match &o.origins {
        Some(list) => {
            std::env::set_var("PTBRIDGE_TRUSTED_ORIGINS", list);
            println!("      Origin lock on. A foreign Origin gets 403; no Origin is allowed.");
        }
        None => {
            std::env::remove_var("PTBRIDGE_TRUSTED_ORIGINS");
            println!(
                "      Origin lock off (--no-origin-lock). The bearer token is the only gate."
            );
        }
    }

    println!("[3/3] Transport");
    let cfg = match crate::http::config_from_env() {
        Ok(c) => std::sync::Arc::new(c),
        Err(e) => {
            println!("[!] {}", e);
            crate::crashlog::exit_with(1, format!("launcher: http config: {}", e));
        }
    };

    let tunnel = if o.tunnel {
        match start_tunnel(&o.hostname) {
            Ok(child) => Some(child),
            Err(e) => {
                println!("      [!] {}", e);
                crate::crashlog::exit_with(1, format!("launcher: tunnel: {}", e));
            }
        }
    } else {
        None
    };

    let url = if o.tunnel {
        format!("https://{}/mcp", o.hostname)
    } else {
        format!("http://localhost:{}/mcp", o.port)
    };
    let root = url.trim_end_matches("/mcp").to_string();
    // A real file on disk too, not only the data URI in the handshake: this is
    // the copy that can be dropped into a document or a browser tab.
    let icon_path = env_path("LOCALAPPDATA").join("ptbridge").join("icon.png");
    if let Some(dir) = icon_path.parent() {
        let _ = fs::create_dir_all(dir);
    }
    let icon_written = fs::write(&icon_path, crate::icon::png()).is_ok();
    let copied = copy_to_clipboard(&url);

    println!();
    println!("============================================================");
    println!("              SERVER UP & CONNECTED!");
    println!("============================================================");
    println!();
    if o.tunnel {
        println!("URL for Claude Web - clean URL, no token anywhere in it:");
        println!();
        println!("   URL {}", url);
        println!();
        if copied {
            println!("(URL copied to clipboard)");
            println!();
        }
        println!("Claude registers itself, then opens a consent page on this domain.");
        println!("Paste this token there once - it is the only field you type:");
        println!();
        println!("   {}", token);
        println!();
        println!("Files - screenshots and artifacts as raw bytes, never base64 in a chat:");
        println!();
        println!("   GET {}/files       list", root);
        println!("   GET {}/files.zip   all of them in one download", root);
        println!("   GET {}/files/<name> one file, exact bytes", root);
        println!();
        println!("Icon - the same one the server hands to clients in serverInfo:");
        println!();
        println!("   GET {}/icon.png    no token needed", root);
        if icon_written {
            println!("   file: {}", icon_path.display());
        }
        println!();
        println!("/mcp without a token answers 401 plus discovery metadata, which is what");
        println!("starts that flow. Every other path still returns 404.");
        println!("Anyone holding this token is inside. Sharing it = sharing the keyboard.");
        println!(
            "Token persisted at {} - delete it, or rerun with --rotate-token.",
            token_path().display()
        );
        println!("Connector log: {}", tunnel_log_path().display());
    } else {
        println!("Local only (no tunnel). Loopback: {}", url);
        println!();
        println!("   Header Authorization : Bearer {}", token);
        println!();
        println!("Token file: {}", token_path().display());
    }
    println!();
    println!("Claude Web config:");
    println!(" - Name      : ptbridge");
    println!(" - Transport : Streamable HTTP (or HTTP)");
    println!(" - URL       : {}", url);
    println!();
    println!("============================================================");
    println!("Press CTRL+C or close this window to stop the server.");
    println!("============================================================");
    println!();

    // The connector is the only piece that can die on its own - a blip on the
    // Cloudflare edge, a slept laptop, a DNS hiccup. It is a NAMED tunnel, so a
    // restart keeps the same hostname and the URL the client already holds keeps
    // working. Exiting here is what made the connector look dead until someone
    // relaunched the stack by hand.
    if let Some(mut child) = tunnel {
        let host = o.hostname.clone();
        std::thread::spawn(move || {
            let mut failures = 0u32;
            loop {
                let detail = match child.wait() {
                    Ok(s) => match s.code() {
                        Some(c) => format!("exit code {}", c),
                        None => "terminated".to_string(),
                    },
                    Err(e) => e.to_string(),
                };
                failures += 1;
                if failures > 20 {
                    eprintln!(
                        "[!] cloudflared stopped ({}). 20 restarts failed, giving up - the public URL is down.",
                        detail
                    );
                    crate::crashlog::exit_with(
                        1,
                        format!("tunnel: 20 restarts failed, last={}", detail),
                    );
                }
                let pause = Duration::from_secs((failures as u64 * 3).min(30));
                eprintln!(
                    "[!] cloudflared stopped ({}). Restarting in {}s, hostname stays {} (attempt {}).",
                    detail,
                    pause.as_secs(),
                    host,
                    failures
                );
                crate::crashlog::note(format!(
                    "tunnel: connector stopped ({}), restart in {}s (attempt {})",
                    detail,
                    pause.as_secs(),
                    failures
                ));
                std::thread::sleep(pause);
                match start_tunnel(&host) {
                    Ok(next) => {
                        child = next;
                        eprintln!("[ok] cloudflared is back - {} is reachable again", host);
                        crate::crashlog::note("tunnel: connector back");
                    }
                    Err(e) => {
                        eprintln!("[!] cannot restart cloudflared: {}", e);
                        crate::crashlog::exit_with(1, format!("tunnel: restart failed: {}", e));
                    }
                }
            }
        });
    }

    crate::http::serve_on(listener, cfg)
}
