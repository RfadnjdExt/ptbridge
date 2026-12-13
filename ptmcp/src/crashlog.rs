// language: Rust, file: ptmcp/src/crashlog.rs, target: Windows 11, MSVC
// Every exit path in this binary used to be silent: exit(0) leaves no event log
// entry, no stderr line, nothing a post-mortem can hold onto. This module is the
// one sink that survives a clean exit and a panic, and it names the reason.

use std::fs::{self, File, OpenOptions};
use std::io::Write;
use std::path::PathBuf;
use std::sync::{Mutex, OnceLock};
use std::time::{Duration, SystemTime, UNIX_EPOCH};

const MAX_BYTES: u64 = 8 * 1024 * 1024;

static SINK: OnceLock<Mutex<Option<File>>> = OnceLock::new();
static DIR: OnceLock<PathBuf> = OnceLock::new();

fn dir() -> PathBuf {
    DIR.get_or_init(|| {
        let base = std::env::var("LOCALAPPDATA").unwrap_or_else(|_| ".".into());
        PathBuf::from(base).join("ptbridge").join("logs")
    })
    .clone()
}

pub fn path() -> PathBuf {
    dir().join("ptmcp.log")
}

fn civil(t: i64) -> (i64, i64, i64, i64, i64, i64) {
    // Howard Hinnant's civil_from_days, same arithmetic ptmp uses for its stamps.
    let z = t.div_euclid(86_400) + 719_468;
    let era = if z >= 0 { z } else { z - 146_096 } / 146_097;
    let doe = z - era * 146_097;
    let yoe = (doe - doe / 1_460 + doe / 36_524 - doe / 146_096) / 365;
    let y = yoe + era * 400;
    let doy = doe - (365 * yoe + yoe / 4 - yoe / 100);
    let mp = (5 * doy + 2) / 153;
    let d = doy - (153 * mp + 2) / 5 + 1;
    let m = if mp < 10 { mp + 3 } else { mp - 9 };
    let year = if m <= 2 { y + 1 } else { y };
    let rem = t.rem_euclid(86_400);
    (year, m, d, rem / 3_600, (rem % 3_600) / 60, rem % 60)
}

fn stamp() -> String {
    let now = SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .unwrap_or_default();
    let (y, mo, d, h, mi, s) = civil(now.as_secs() as i64);
    format!(
        "{:04}-{:02}-{:02}T{:02}:{:02}:{:02}.{:03}",
        y,
        mo,
        d,
        h,
        mi,
        s,
        now.subsec_millis()
    )
}

fn rotate() {
    let p = path();
    let big = fs::metadata(&p)
        .map(|m| m.len() > MAX_BYTES)
        .unwrap_or(false);
    if big {
        let _ = fs::rename(&p, dir().join("ptmcp.1.log"));
    }
}

/// Opens the log and returns the handle slot. Rotation happens before the open
/// so a full file never swallows the line that explains the death.
fn sink() -> &'static Mutex<Option<File>> {
    SINK.get_or_init(|| {
        let _ = fs::create_dir_all(dir());
        rotate();
        let file = OpenOptions::new()
            .create(true)
            .append(true)
            .open(path())
            .ok();
        Mutex::new(file)
    })
}

/// One line, flushed immediately. An abort or a hard kill still leaves every
/// line written before it.
pub fn note(event: impl AsRef<str>) {
    let line = format!(
        "{} [pid {}] {}\n",
        stamp(),
        std::process::id(),
        event.as_ref()
    );
    let slot = sink();
    let mut guard = slot.lock().unwrap_or_else(|e| e.into_inner());
    if let Some(f) = guard.as_mut() {
        let _ = f.write_all(line.as_bytes());
        let _ = f.flush();
    }
}

#[macro_export]
macro_rules! logline {
    ($($arg:tt)*) => { $crate::crashlog::note(format!($($arg)*)) };
}

fn parent_of(pid: u32) -> Option<u32> {
    use windows_sys::Win32::Foundation::{CloseHandle, HANDLE};
    use windows_sys::Win32::System::Diagnostics::ToolHelp::{
        CreateToolhelp32Snapshot, Process32FirstW, Process32NextW, PROCESSENTRY32W,
        TH32CS_SNAPPROCESS,
    };
    const INVALID: isize = -1;
    unsafe {
        let snap = CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0);
        if snap == INVALID as HANDLE {
            return None;
        }
        let mut e: PROCESSENTRY32W = std::mem::zeroed();
        e.dwSize = std::mem::size_of::<PROCESSENTRY32W>() as u32;
        let mut found = None;
        if Process32FirstW(snap, &mut e) != 0 {
            loop {
                if e.th32ProcessID == pid {
                    found = Some(e.th32ParentProcessID);
                    break;
                }
                if Process32NextW(snap, &mut e) == 0 {
                    break;
                }
            }
        }
        CloseHandle(snap);
        found
    }
}

pub fn self_ppid() -> Option<u32> {
    parent_of(std::process::id())
}

/// A parent that is gone is the most common silent death: the bridge is a child
/// of whatever shell started it, and nothing tells the child when that shell is
/// reaped. This turns that into a named line instead of a missing process.
fn parent_gone(ppid: u32) -> bool {
    use windows_sys::Win32::Foundation::{CloseHandle, WAIT_OBJECT_0, WAIT_TIMEOUT};
    use windows_sys::Win32::System::Threading::{
        OpenProcess, WaitForSingleObject, PROCESS_SYNCHRONIZE,
    };
    unsafe {
        let h = OpenProcess(PROCESS_SYNCHRONIZE, 0, ppid);
        if h.is_null() {
            // cannot open it: treat as gone only if the pid no longer exists
            return parent_of(std::process::id())
                .map(|p| p != ppid)
                .unwrap_or(true);
        }
        let r = WaitForSingleObject(h, 0);
        CloseHandle(h);
        if r == WAIT_TIMEOUT {
            return false;
        }
        r == WAIT_OBJECT_0
    }
}

/// The banner says how this process came into the world: pid, parent, argv and
/// the env keys that change behaviour. Paired with the exit line, it is enough
/// to reconstruct a death without a debugger.
pub fn init(tag: &str) {
    let ppid = self_ppid().unwrap_or(0);
    let argv: Vec<String> = std::env::args().collect();
    note("================================================");
    note(format!(
        "start {} exe={} pid={} ppid={}",
        tag,
        std::env::current_exe()
            .map(|p| p.display().to_string())
            .unwrap_or_else(|_| "?".into()),
        std::process::id(),
        ppid
    ));
    note(format!("argv {}", argv.join(" ")));
    let mut envs = Vec::new();
    for k in [
        "PTBRIDGE_HTTP",
        "PTBRIDGE_BIND",
        "PTBRIDGE_WORKSPACE",
        "PTBRIDGE_TOKEN",
        "PTMCP_PORT",
        "PTBRIDGE_AUTO_START",
        "PTBRIDGE_PUBLIC_URL",
        "PTBRIDGE_TRUSTED_ORIGINS",
    ] {
        if let Ok(v) = std::env::var(k) {
            let shown = if k.contains("TOKEN") {
                format!(
                    "{}…({} chars)",
                    &v.chars().take(6).collect::<String>(),
                    v.len()
                )
            } else {
                v
            };
            envs.push(format!("{}={}", k, shown));
        }
    }
    note(format!("env {}", envs.join(" ")));
    install_panic_hook();
}

/// panic = "abort" in the release profile, but the hook still runs before the
/// abort, so a panic leaves a line with its location instead of vanishing.
pub fn install_panic_hook() {
    let previous = std::panic::take_hook();
    std::panic::set_hook(Box::new(move |info| {
        let where_ = info
            .location()
            .map(|l| format!("{}:{}:{}", l.file(), l.line(), l.column()))
            .unwrap_or_else(|| "?".into());
        let what = if let Some(s) = info.payload().downcast_ref::<&str>() {
            (*s).to_string()
        } else if let Some(s) = info.payload().downcast_ref::<String>() {
            s.clone()
        } else {
            "non-string panic payload".to_string()
        };
        note(format!("PANIC at {} :: {}", where_, what));
        note(format!(
            "backtrace {:?}",
            std::backtrace::Backtrace::force_capture()
        ));
        previous(info);
    }));
}

/// The only sanctioned way out. Every reason is written before the process goes
/// away, so "it just disappeared" has an answer next time.
pub fn exit_with(code: i32, reason: impl AsRef<str>) -> ! {
    note(format!("exit({}) reason={}", code, reason.as_ref()));
    std::process::exit(code)
}

/// Heartbeat + parent watch. A 30 s line means the log always brackets the
/// moment of death: the last heartbeat and the first thing missing after it.
///
/// `exit_on_orphan` is only true for stdio mode, where the parent *is* the MCP
/// client and a lost parent means nobody is left to answer. A detached HTTP
/// server is supposed to outlive the shell that launched it, so there an orphan
/// is a note, not a death sentence - killing it was how the bridge kept
/// vanishing seconds after "SERVER UP".
pub fn spawn_watch(interval: Duration, exit_on_orphan: bool) {
    let ppid = self_ppid().unwrap_or(0);
    std::thread::spawn(move || {
        let mut orphan_noted = false;
        loop {
            std::thread::sleep(interval);
            let alive = if ppid == 0 { true } else { !parent_gone(ppid) };
            note(format!("heartbeat parent={} parent_alive={}", ppid, alive));
            if !alive && !orphan_noted {
                orphan_noted = true;
                if exit_on_orphan {
                    note(format!(
                        "parent {} is gone in stdio mode - nobody is left to answer, exiting(0)",
                        ppid
                    ));
                    std::process::exit(0);
                }
                note(format!(
                    "parent {} is gone but this is a serving instance - staying up",
                    ppid
                ));
            }
        }
    });
}
