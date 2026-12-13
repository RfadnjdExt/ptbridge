// language: Rust, file: pt-patch-core/src/lib.rs, target: Windows 11
// PacketTracer 9.0.1.0858 (x64) patch engine: classify, atomic patch, verify, restore,
// silent Inno install, running-process and file-lock helpers. Frontends render one Event stream.

use std::fs;
use std::io;
use std::os::windows::ffi::OsStrExt;
use std::path::{Path, PathBuf};
use std::process::Command;
use std::sync::atomic::{AtomicBool, Ordering};
use std::time::{Duration, Instant};

use windows_sys::Win32::Foundation::{CloseHandle, ERROR_SHARING_VIOLATION, GetLastError, FALSE, HANDLE};
use windows_sys::Win32::Storage::FileSystem::{MoveFileExW, MOVEFILE_REPLACE_EXISTING, MOVEFILE_WRITE_THROUGH, ReplaceFileW, REPLACEFILE_IGNORE_MERGE_ERRORS};
use windows_sys::Win32::System::RestartManager::{RmEndSession, RmGetList, RmRegisterResources, RmStartSession, RM_PROCESS_INFO};
use windows_sys::Win32::System::Threading::{OpenProcess, QueryFullProcessImageNameW, TerminateProcess, PROCESS_QUERY_LIMITED_INFORMATION, PROCESS_TERMINATE};
use windows_sys::Win32::System::Diagnostics::ToolHelp::{CreateToolhelp32Snapshot, Process32FirstW, Process32NextW, PROCESSENTRY32W, TH32CS_SNAPPROCESS};
use windows_sys::Win32::UI::WindowsAndMessaging::{EnumWindows, GetWindowThreadProcessId, IsWindowVisible, PostMessageW, WM_CLOSE};

pub const IMAGEBASE: u64 = 0x1_4000_0000;
pub const PT_VERSION: &str = "9.0.1.0858";

pub const LOGIN_VA: u64 = 0x14249AEB3;
pub const LOGIN_ORIG: [u8; 5] = [0xE8, 0xF8, 0x9D, 0xFF, 0xFF];
pub const LOGIN_PATCHED: [u8; 5] = [0xB0, 0x01, 0x90, 0x90, 0x90];

pub const QUEST_VA: u64 = 0x1424431F9;
pub const QUEST_ORIG: [u8; 15] = [
    0x8B, 0x05, 0x85, 0xED, 0x38, 0x01, 0x83, 0xF8, 0xFF, 0x0F, 0x85, 0xB1, 0x00, 0x00, 0x00,
];
pub const QUEST_PATCHED: [u8; 15] = [
    0xC7, 0x05, 0x81, 0xED, 0x38, 0x01, 0x00, 0x00, 0x00, 0x00, 0xE9, 0xB1, 0x00, 0x00, 0x00,
];

pub const HIJACK_VA: u64 = 0x14264C70E;
pub const HIJACK_ORIG_TGT: u64 = 0x14264C9E7;
pub const CAVE_VA: u64 = 0x142602620;
pub const REJOIN_VA: u64 = 0x14264C9E9;
pub const FIND_VA: u64 = 0x1426320B0;
pub const LOOKUP_VA: u64 = 0x1427B6591;

pub const CAVE_HEX: &str = concat!(
    "4883ec504889f24889f9e881fa02004885c00f841d0100004889c3488b03ff5050",
    "3d4e0400000f843c0000003d590400000f844b0000003d530400000f845a000000",
    "3d520400000f84690000003d580400000f84780000003d510400000f8487000000",
    "e9cd0000004c8d0d512e1d014c8d054a2d1d014c8d15a3e50100e9820000004c8d",
    "0d57141e014c8d05302d1d014c8d15f9a60400e9680000004c8d0d6d2d1d014c8d",
    "05162d1d014c8d156fe30100e94e0000004c8d0dc3071e014c8d05fc2c1d014c8d",
    "1585e40100e9340000004c8d0d612d1d014c8d05e22c1d014c8d154be60100e91a",
    "0000004c8d0df72c1d014c8d05c82c1d014c8d1561e70100e900000000c7442420",
    "000000004c8954242831d24889d9e8563e1b004885c00f84110000004889f94889",
    "c2ff542428b001e90200000031c04883c450e989a20400"
);

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum SiteId {
    Login,
    Question,
    Canvas,
}

impl SiteId {
    pub const ALL: [SiteId; 3] = [SiteId::Login, SiteId::Question, SiteId::Canvas];
    pub fn name(self) -> &'static str {
        match self {
            SiteId::Login => "Login skip",
            SiteId::Question => "Question skip",
            SiteId::Canvas => "Canvas API",
        }
    }
    pub fn detail(self) -> &'static str {
        match self {
            SiteId::Login => "Skips the sign-in call at startup",
            SiteId::Question => "Answers the first-run multi-user prompt with No. Without it, IPC is blocked on fresh installs.",
            SiteId::Canvas => "Adds note add/remove over IPC",
        }
    }
    pub fn addr(self) -> String {
        match self {
            SiteId::Login => format!("{LOGIN_VA:#x} \u{b7} 5 bytes"),
            SiteId::Question => format!("{QUEST_VA:#x} \u{b7} 15 bytes"),
            SiteId::Canvas => format!("{HIJACK_VA:#x} \u{b7} 320-byte block at {CAVE_VA:#x}"),
        }
    }
}

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum SiteState {
    Pristine,
    Patched,
    Foreign,
}

#[derive(Clone, Debug)]
pub struct SiteStatus {
    pub id: SiteId,
    pub state: SiteState,
    pub found: Vec<u8>,
}

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum TargetKind {
    Installer,
    Executable,
}

#[derive(Clone, Debug)]
pub struct Detected {
    pub path: PathBuf,
    pub kind: TargetKind,
    pub size: u64,
    pub signature: SigState,
}

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum SigState {
    Valid,
    NotTrusted,
    Unknown,
}

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Level {
    Info,
    Ok,
    Warn,
    Err,
}

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum StepId {
    Detect,
    Install,
    Check,
    Backup,
    PatchLogin,
    PatchQuestion,
    PatchCanvas,
    Verify,
}

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum StepState {
    Pending,
    Active,
    Done,
    Skipped,
    Failed,
}

#[derive(Clone, Debug)]
pub enum Event {
    Log { level: Level, text: String },
    Step { id: StepId, state: StepState, detail: Option<String> },
    Site { id: SiteId, state: SiteState },
    Done { outcome: Outcome },
}

#[derive(Clone, Debug)]
pub enum Outcome {
    Pass { written: usize },
    PassNoop,
    NotPatched,
    FailPartial { site: SiteId },
    FailForeign { va: u64 },
    FailVerify { site: SiteId },
    FailWrite(String),
    FailInstall(i32),
    FailLocate,
    FailRestore(String),
    Fail(String),
    Cancelled,
}

#[derive(Clone, Debug)]
pub enum Job {
    Verify { exe: PathBuf },
    Patch { exe: PathBuf },
    InstallAndPatch { installer: PathBuf, dir: PathBuf },
    Restore { exe: PathBuf },
}

pub fn default_install_dir() -> PathBuf {
    PathBuf::from(r"C:\Program Files\Cisco Packet Tracer 9.0.1")
}

pub fn default_exe_path() -> PathBuf {
    default_install_dir().join("bin").join("PacketTracer.exe")
}

pub fn backup_path(exe: &Path) -> PathBuf {
    let mut s = exe.as_os_str().to_os_string();
    s.push(".bak");
    PathBuf::from(s)
}

fn hex(b: &[u8]) -> String {
    b.iter().map(|x| format!("{x:02x}")).collect()
}

fn i32_at(b: &[u8], off: usize) -> i32 {
    i32::from_le_bytes([b[off], b[off + 1], b[off + 2], b[off + 3]])
}

fn u16_at(b: &[u8], off: usize) -> u16 {
    u16::from_le_bytes([b[off], b[off + 1]])
}

fn u32_at(b: &[u8], off: usize) -> u32 {
    u32::from_le_bytes([b[off], b[off + 1], b[off + 2], b[off + 3]])
}

struct Section {
    vsize: u32,
    va: u32,
    raw_size: u32,
    raw_ptr: u32,
}

fn parse_sections(data: &[u8]) -> Result<Vec<Section>, String> {
    if data.len() < 0x40 || &data[0..2] != b"MZ" {
        return Err("it isn't a 64-bit Windows executable".into());
    }
    let pe = u32_at(data, 0x3C) as usize;
    if pe + 24 > data.len() || &data[pe..pe + 4] != b"PE\0\0" {
        return Err("it isn't a 64-bit Windows executable".into());
    }
    let nsec = u16_at(data, pe + 6) as usize;
    let opt_size = u16_at(data, pe + 20) as usize;
    let opt = pe + 24;
    if opt + 2 > data.len() || u16_at(data, opt) != 0x20B {
        return Err("it isn't a 64-bit Windows executable".into());
    }
    let mut secs = Vec::with_capacity(nsec);
    let table = opt + opt_size;
    for i in 0..nsec {
        let s = table + i * 40;
        if s + 40 > data.len() {
            return Err("section table truncated".into());
        }
        secs.push(Section {
            vsize: u32_at(data, s + 8),
            va: u32_at(data, s + 12),
            raw_size: u32_at(data, s + 16),
            raw_ptr: u32_at(data, s + 20),
        });
    }
    Ok(secs)
}

fn rva_to_off(secs: &[Section], rva: u64) -> Option<usize> {
    let rva = rva as u32;
    for s in secs {
        let span = s.vsize.max(s.raw_size);
        if rva >= s.va && rva < s.va.saturating_add(span) {
            return Some((s.raw_ptr + (rva - s.va)) as usize);
        }
    }
    None
}

pub fn cave_bytes() -> Vec<u8> {
    (0..CAVE_HEX.len())
        .step_by(2)
        .map(|i| u8::from_str_radix(&CAVE_HEX[i..i + 2], 16).expect("cave hex"))
        .collect()
}

pub fn verify_static() -> Result<(), String> {
    let cave = cave_bytes();
    if cave.len() != 320 || cave[0..4] != [0x48, 0x83, 0xEC, 0x50] {
        return Err("cave blob".into());
    }
    for (off, want) in [(10usize, FIND_VA), (278, LOOKUP_VA)] {
        if cave[off] != 0xE8 {
            return Err(format!("cave call @{off}"));
        }
        let land = CAVE_VA + off as u64 + 5 + i32_at(&cave, off + 1) as u64;
        if land != want {
            return Err(format!("cave call @{off} -> {land:#x}, want {want:#x}"));
        }
    }
    if cave[315] != 0xE9 || CAVE_VA + 320 + i32_at(&cave, 316) as u64 != REJOIN_VA {
        return Err("cave tail jmp".into());
    }
    if QUEST_ORIG[9] != 0x0F || QUEST_ORIG[10] != 0x85 {
        return Err("quest orig jne".into());
    }
    let jne = QUEST_VA + 15 + i32_at(&QUEST_ORIG, 11) as u64;
    if jne != 0x1424432B9 {
        return Err(format!("quest orig jne -> {jne:#x}"));
    }
    Ok(())
}

pub fn detect(path: &Path) -> Result<Detected, String> {
    let meta = fs::metadata(path).map_err(|e| format!("couldn't read {path:?}: {e}"))?;
    if meta.is_dir() {
        return Err("folders aren't supported — drop a file".into());
    }
    let size = meta.len();
    let data = fs::read(path).map_err(|e| format!("couldn't read {path:?}: {e}"))?;
    let secs = parse_sections(&data)?;

    let fingerprint = [LOGIN_VA, QUEST_VA, HIJACK_VA, CAVE_VA]
        .iter()
        .all(|va| rva_to_off(&secs, va - IMAGEBASE).is_some());

    let kind = if fingerprint && size < 200 * 1024 * 1024 {
        TargetKind::Executable
    } else if (280 * 1024 * 1024..=330 * 1024 * 1024).contains(&size) {
        TargetKind::Installer
    } else {
        return Err(format!(
            "it is {} and {} the Packet Tracer fingerprint of the installer (295-315 MB) or PacketTracer.exe",
            human_size(size),
            if fingerprint { "has" } else { "doesn't have" }
        ));
    };

    Ok(Detected {
        path: path.to_path_buf(),
        kind,
        size,
        signature: sig_state(path, &data),
    })
}

pub fn human_size(n: u64) -> String {
    const UNITS: [&str; 5] = ["B", "KB", "MB", "GB", "TB"];
    let mut v = n as f64;
    let mut u = 0;
    while v >= 1024.0 && u < UNITS.len() - 1 {
        v /= 1024.0;
        u += 1;
    }
    if u == 0 {
        format!("{n} B")
    } else {
        format!("{v:.1} {}", UNITS[u])
    }
}

fn sig_state(_path: &Path, data: &[u8]) -> SigState {
    // Authenticode presence heuristic: certificate table entry in optional header.
    let Ok(pe) = (|| -> Result<usize, String> {
        if data.len() < 0x40 || &data[0..2] != b"MZ" {
            return Err("mz".into());
        }
        Ok(u32_at(data, 0x3C) as usize)
    })() else {
        return SigState::Unknown;
    };
    let opt = pe + 24;
    let cert_off = u32_at(data, opt + 128) as usize;
    let cert_size = u32_at(data, opt + 132) as usize;
    if cert_off == 0 || cert_size == 0 {
        SigState::NotTrusted
    } else {
        SigState::Valid
    }
}

pub fn classify(exe: &Path) -> Result<Vec<SiteStatus>, String> {
    let data = fs::read(exe).map_err(|e| format!("couldn't read {exe:?}: {e}"))?;
    let secs = parse_sections(&data)?;
    let off = |va: u64| rva_to_off(&secs, va - IMAGEBASE).ok_or_else(|| format!("rva {va:#x} not in section"));

    let lo = off(LOGIN_VA)?;
    let qo = off(QUEST_VA)?;
    let ho = off(HIJACK_VA)?;

    let login = &data[lo..lo + 5];
    let quest = &data[qo..qo + 15];
    let hijack = &data[ho..ho + 6];

    let login_state = if login == LOGIN_ORIG {
        SiteState::Pristine
    } else if login == LOGIN_PATCHED {
        SiteState::Patched
    } else {
        SiteState::Foreign
    };
    let quest_state = if quest == QUEST_ORIG {
        SiteState::Pristine
    } else if quest == QUEST_PATCHED {
        SiteState::Patched
    } else {
        SiteState::Foreign
    };
    let canvas_state = if hijack[0] == 0x0F && hijack[1] == 0x83 {
        let tgt = HIJACK_VA + 6 + i32_at(hijack, 2) as u64;
        if tgt == HIJACK_ORIG_TGT {
            SiteState::Pristine
        } else if tgt == CAVE_VA {
            SiteState::Patched
        } else {
            SiteState::Foreign
        }
    } else {
        SiteState::Foreign
    };

    Ok(vec![
        SiteStatus { id: SiteId::Login, state: login_state, found: login.to_vec() },
        SiteStatus { id: SiteId::Question, state: quest_state, found: quest.to_vec() },
        SiteStatus { id: SiteId::Canvas, state: canvas_state, found: hijack.to_vec() },
    ])
}

pub fn is_elevated() -> bool {
    use windows_sys::Win32::Security::{GetTokenInformation, TokenElevation, TOKEN_ELEVATION, TOKEN_QUERY};
    use windows_sys::Win32::System::Threading::{GetCurrentProcess, OpenProcessToken};
    unsafe {
        let mut token: HANDLE = std::ptr::null_mut();
        if OpenProcessToken(GetCurrentProcess(), TOKEN_QUERY, &mut token) == 0 {
            return false;
        }
        let mut elev: TOKEN_ELEVATION = std::mem::zeroed();
        let mut got = 0u32;
        let ok = GetTokenInformation(
            token,
            TokenElevation,
            &mut elev as *mut _ as *mut _,
            std::mem::size_of::<TOKEN_ELEVATION>() as u32,
            &mut got,
        );
        CloseHandle(token);
        ok != 0 && elev.TokenIsElevated != 0
    }
}

pub fn find_pt_process(exe: &Path) -> Option<u32> {
    let want = normalize(&exe.as_os_str().to_string_lossy());
    let snapshot = unsafe { CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0) };
    if snapshot as isize == -1 || snapshot.is_null() {
        return None;
    }
    let mut entry: PROCESSENTRY32W = unsafe { std::mem::zeroed() };
    entry.dwSize = std::mem::size_of::<PROCESSENTRY32W>() as u32;
    let mut found = None;
    unsafe {
        if Process32FirstW(snapshot, &mut entry) != 0 {
            loop {
                let pid = entry.th32ProcessID;
                if let Some(path) = process_image_path(pid) {
                    if normalize(&path) == want {
                        found = Some(pid);
                        break;
                    }
                }
                if Process32NextW(snapshot, &mut entry) == 0 {
                    break;
                }
            }
        }
        CloseHandle(snapshot);
    }
    found
}

fn normalize(p: &str) -> String {
    let p = p.trim_start_matches(r"\??\").trim_start_matches(r"\\?\");
    p.to_lowercase()
}

pub fn process_image_path(pid: u32) -> Option<String> {
    unsafe {
        let h = OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION, FALSE, pid);
        if h.is_null() {
            return None;
        }
        let mut buf = [0u16; 32768];
        let mut len = buf.len() as u32;
        let ok = QueryFullProcessImageNameW(h, 0, buf.as_mut_ptr(), &mut len);
        CloseHandle(h);
        if ok == 0 {
            return None;
        }
        Some(String::from_utf16_lossy(&buf[..len as usize]))
    }
}

pub fn post_close(pid: u32) -> bool {
    struct Ctx {
        pid: u32,
        posted: bool,
    }
    unsafe extern "system" fn enum_proc(hwnd: windows_sys::Win32::Foundation::HWND, lparam: isize) -> windows_sys::Win32::Foundation::BOOL {
        let ctx = &mut *(lparam as *mut Ctx);
        let mut wpid = 0u32;
        GetWindowThreadProcessId(hwnd, &mut wpid);
        if wpid == ctx.pid && IsWindowVisible(hwnd) != 0 {
            PostMessageW(hwnd, WM_CLOSE, 0, 0);
            ctx.posted = true;
        }
        1
    }
    let mut ctx = Ctx { pid, posted: false };
    unsafe {
        EnumWindows(Some(enum_proc), &mut ctx as *mut _ as isize);
    }
    ctx.posted
}

pub fn force_kill(pid: u32) -> bool {
    unsafe {
        let h = OpenProcess(PROCESS_TERMINATE, FALSE, pid);
        if h.is_null() {
            return false;
        }
        let ok = TerminateProcess(h, 1);
        CloseHandle(h);
        ok != 0
    }
}

pub fn who_locks(path: &Path) -> Option<(u32, String)> {
    let wide: Vec<u16> = path.as_os_str().encode_wide().chain(std::iter::once(0)).collect();
    let mut session = 0u32;
    let mut key = [0u16; 32];
    unsafe {
        if RmStartSession(&mut session, 0, key.as_mut_ptr()) != 0 {
            return None;
        }
        let rc = RmRegisterResources(session, 1, &wide.as_ptr(), 0, std::ptr::null(), 0, std::ptr::null());
        if rc != 0 {
            RmEndSession(session);
            return None;
        }
        let mut needed = 0u32;
        let mut count = 0u32;
        let mut reason = 0u32;
        let r = RmGetList(session, &mut needed, &mut count, std::ptr::null_mut(), &mut reason);
        if r == 234 && needed > 0 {
            let mut infos: Vec<RM_PROCESS_INFO> = (0..needed).map(|_| std::mem::zeroed()).collect();
            let mut n = needed;
            let r2 = RmGetList(session, &mut needed, &mut n, infos.as_mut_ptr(), &mut reason);
            if r2 == 0 && n > 0 {
                let pid = infos[0].Process.dwProcessId;
                let app = String::from_utf16_lossy(&infos[0].strAppName).trim_end_matches('\0').to_string();
                RmEndSession(session);
                return Some((pid, app));
            }
        }
        RmEndSession(session);
    }
    None
}

pub fn run_installer(installer: &Path, dir: Option<&Path>, log: &Path) -> io::Result<i32> {
    let mut cmd = Command::new(installer);
    cmd.args(["/VERYSILENT", "/SUPPRESSMSGBOXES", "/NORESTART", "/SP-"]);
    cmd.arg(format!("/LOG={}", log.display()));
    if let Some(d) = dir {
        cmd.arg(format!("/DIR={}", d.display()));
    }
    let st = cmd.status()?;
    Ok(st.code().unwrap_or(-1))
}

fn emit(sink: &mut dyn FnMut(Event), ev: Event) {
    sink(ev);
}

fn step(sink: &mut dyn FnMut(Event), id: StepId, state: StepState, detail: Option<String>) {
    emit(sink, Event::Step { id, state, detail });
}

fn log(sink: &mut dyn FnMut(Event), level: Level, text: impl Into<String>) {
    emit(sink, Event::Log { level, text: text.into() });
}

fn patch_buffer(data: &mut [u8], secs: &[Section]) -> Result<usize, String> {
    let off = |va: u64| rva_to_off(secs, va - IMAGEBASE).ok_or_else(|| format!("rva {va:#x}"));
    let lo = off(LOGIN_VA)?;
    let qo = off(QUEST_VA)?;
    let ho = off(HIJACK_VA)?;
    let co = off(CAVE_VA)?;
    data[lo..lo + 5].copy_from_slice(&LOGIN_PATCHED);
    data[qo..qo + 15].copy_from_slice(&QUEST_PATCHED);
    data[ho + 2..ho + 6].copy_from_slice(&rel32(HIJACK_VA, CAVE_VA, 6));
    let cave = cave_bytes();
    data[co..co + cave.len()].copy_from_slice(&cave);
    Ok(3)
}

fn rel32(site: u64, target: u64, len: u64) -> [u8; 4] {
    ((target as i64 - (site + len) as i64) as i32).to_le_bytes()
}

fn write_atomic(exe: &Path, data: &[u8]) -> Result<(), String> {
    let tmp = {
        let mut s = exe.as_os_str().to_os_string();
        s.push(".ptnew");
        PathBuf::from(s)
    };
    fs::write(&tmp, data).map_err(|e| {
        let _ = fs::remove_file(&tmp);
        if e.raw_os_error() == Some(ERROR_SHARING_VIOLATION as i32) {
            match who_locks(exe) {
                Some((pid, app)) => format!("another program has the file open ({app}, PID {pid})"),
                None => "another program has the file open — possibly antivirus or backup software".into(),
            }
        } else {
            format!("Windows refused to write the file: {e}")
        }
    })?;
    let t = wide(&tmp);
    let e = wide(exe);
    let ok = unsafe {
        ReplaceFileW(
            e.as_ptr(),
            t.as_ptr(),
            std::ptr::null(),
            REPLACEFILE_IGNORE_MERGE_ERRORS,
            std::ptr::null_mut(),
            std::ptr::null_mut(),
        )
    };
    if ok == 0 {
        let ok2 = unsafe { MoveFileExW(t.as_ptr(), e.as_ptr(), MOVEFILE_REPLACE_EXISTING | MOVEFILE_WRITE_THROUGH) };
        if ok2 == 0 {
            let err = unsafe { GetLastError() };
            let _ = fs::remove_file(&tmp);
            return Err(format!("Windows refused to write the file (error {err})"));
        }
    }
    Ok(())
}

fn wide(p: &Path) -> Vec<u16> {
    p.as_os_str().encode_wide().chain(std::iter::once(0)).collect()
}

pub fn run_job(job: Job, cancel: &AtomicBool, sink: &mut dyn FnMut(Event)) -> Outcome {
    match verify_static() {
        Ok(()) => {}
        Err(e) => {
            log(sink, Level::Err, format!("self-check FAILED: {e}"));
            return Outcome::Fail(e);
        }
    }
    let cancelled = |sink: &mut dyn FnMut(Event)| {
        if cancel.load(Ordering::SeqCst) {
            log(sink, Level::Warn, "cancelled — nothing was written");
            true
        } else {
            false
        }
    };

    match job {
        Job::Restore { exe } => {
            let bak = backup_path(&exe);
            if !bak.exists() {
                log(sink, Level::Err, format!("no backup found at {}", bak.display()));
                return Outcome::FailRestore("no backup found".into());
            }
            match fs::copy(&bak, &exe) {
                Ok(_) => {
                    log(sink, Level::Ok, format!("restored from {}", bak.display()));
                    emit(sink, Event::Done { outcome: Outcome::PassNoop });
                    return Outcome::PassNoop;
                }
                Err(e) => {
                    let msg = e.to_string();
                    log(sink, Level::Err, format!("restore failed: {msg}"));
                    return Outcome::FailRestore(msg);
                }
            }
        }
        Job::Verify { exe } => {
            step(sink, StepId::Detect, StepState::Active, None);
            let det = match detect(&exe) {
                Ok(d) => d,
                Err(e) => {
                    step(sink, StepId::Detect, StepState::Failed, Some(e.clone()));
                    log(sink, Level::Err, e.clone());
                    return Outcome::Fail(e);
                }
            };
            step(sink, StepId::Detect, StepState::Done, Some(match det.kind {
                TargetKind::Installer => "Packet Tracer installer (Inno Setup)".into(),
                TargetKind::Executable => "PacketTracer.exe".into(),
            }));
            step(sink, StepId::Check, StepState::Active, Some("Reading 3 sites (read-only)…".into()));
            let sites = match classify(&exe) {
                Ok(s) => s,
                Err(e) => {
                    step(sink, StepId::Check, StepState::Failed, Some(e.clone()));
                    return Outcome::Fail(e);
                }
            };
            let mut patched = 0;
            for s in &sites {
                emit(sink, Event::Site { id: s.id, state: s.state });
                if s.state == SiteState::Patched {
                    patched += 1;
                }
                if s.state == SiteState::Foreign {
                    log(sink, Level::Err, format!("check: {} FOREIGN bytes {}", s.id.name(), hex(&s.found)));
                    step(sink, StepId::Check, StepState::Failed, Some(format!("foreign bytes at {}", s.id.addr())));
                    return Outcome::FailForeign { va: s.id.addr_va() };
                }
            }
            step(sink, StepId::Check, StepState::Done, Some(format!("{patched} of 3 sites patched")));
            log(sink, Level::Ok, format!("verify: {patched}/3 sites patched"));
            let out = match patched {
                3 => Outcome::PassNoop,
                0 => Outcome::NotPatched,
                _ => Outcome::FailPartial { site: SiteId::Login },
            };
            emit(sink, Event::Done { outcome: out.clone() });
            return out;
        }
        Job::Patch { exe } => patch_existing(&exe, cancel, sink),
        Job::InstallAndPatch { installer, dir } => {
            if cancelled(sink) {
                return Outcome::Cancelled;
            }
            step(sink, StepId::Detect, StepState::Active, None);
            let det = match detect(&installer) {
                Ok(d) => d,
                Err(e) => {
                    step(sink, StepId::Detect, StepState::Failed, Some(e.clone()));
                    log(sink, Level::Err, e.clone());
                    return Outcome::Fail(e);
                }
            };
            if det.kind != TargetKind::Installer {
                let e = "that file isn't the Packet Tracer installer".to_string();
                step(sink, StepId::Detect, StepState::Failed, Some(e.clone()));
                return Outcome::Fail(e);
            }
            step(sink, StepId::Detect, StepState::Done, Some("Packet Tracer installer (Inno Setup)".into()));

            step(sink, StepId::Install, StepState::Active, Some("Silent install running — no window will appear".into()));
            let ilog = dir.join("pt-patch-installer.log");
            log(sink, Level::Info, format!("install: silent install started, log {}", ilog.display()));
            let t0 = Instant::now();
            let code = match run_installer(&installer, Some(&dir), &ilog) {
                Ok(c) => c,
                Err(e) => {
                    step(sink, StepId::Install, StepState::Failed, Some(e.to_string()));
                    return Outcome::Fail(format!("installer couldn't start: {e}"));
                }
            };
            log(sink, Level::Info, format!("install: exit code {code} in {:.0}s", t0.elapsed().as_secs()));
            if code != 0 {
                step(sink, StepId::Install, StepState::Failed, Some(format!("exit code {code}")));
                return Outcome::FailInstall(code);
            }
            let exe_path = dir.join("bin").join("PacketTracer.exe");
            if !exe_path.exists() {
                step(sink, StepId::Install, StepState::Failed, Some("PacketTracer.exe not found after install".into()));
                return Outcome::FailLocate;
            }
            step(sink, StepId::Install, StepState::Done, Some(format!("Installed to {}", dir.display())));
            patch_existing(&exe_path, cancel, sink)
        }
    }
}

impl SiteId {
    fn addr_va(self) -> u64 {
        match self {
            SiteId::Login => LOGIN_VA,
            SiteId::Question => QUEST_VA,
            SiteId::Canvas => HIJACK_VA,
        }
    }
}

fn patch_existing(exe: &Path, cancel: &AtomicBool, sink: &mut dyn FnMut(Event)) -> Outcome {
    step(sink, StepId::Detect, StepState::Active, None);
    let det = match detect(exe) {
        Ok(d) => d,
        Err(e) => {
            step(sink, StepId::Detect, StepState::Failed, Some(e.clone()));
            log(sink, Level::Err, e.clone());
            return Outcome::Fail(e);
        }
    };
    step(sink, StepId::Detect, StepState::Done, Some("PacketTracer.exe".into()));
    log(sink, Level::Info, format!("detect: PE32+ x64, {}, fingerprint ok -> executable", human_size(det.size)));

    step(sink, StepId::Check, StepState::Active, Some("Reading 3 sites (read-only)…".into()));
    let sites = match classify(exe) {
        Ok(s) => s,
        Err(e) => {
            step(sink, StepId::Check, StepState::Failed, Some(e.clone()));
            return Outcome::Fail(e);
        }
    };
    for s in &sites {
        emit(sink, Event::Site { id: s.id, state: s.state });
        log(
            sink,
            Level::Info,
            format!(
                "check: {:14} @{}  {}",
                match s.id {
                    SiteId::Login => "login-skip",
                    SiteId::Question => "question-skip",
                    SiteId::Canvas => "canvas-api",
                },
                format!("{:#x}", s.id.addr_va()),
                match s.state {
                    SiteState::Pristine => "PRISTINE",
                    SiteState::Patched => "PATCHED",
                    SiteState::Foreign => "FOREIGN",
                }
            ),
        );
        if s.state == SiteState::Foreign {
            let va = s.id.addr_va();
            let msg = format!("foreign bytes at {va:#x} — this isn't Packet Tracer {PT_VERSION} (x64). Nothing was written.");
            step(sink, StepId::Check, StepState::Failed, Some(msg.clone()));
            log(sink, Level::Err, msg.clone());
            return Outcome::FailForeign { va };
        }
    }
    let n_pristine = sites.iter().filter(|s| s.state == SiteState::Pristine).count();
    step(
        sink,
        StepId::Check,
        StepState::Done,
        Some(format!("3 of 3 sites recognised, {n_pristine} to patch")),
    );

    if n_pristine == 0 {
        step(sink, StepId::Backup, StepState::Skipped, Some("Not needed — nothing to patch".into()));
        for id in SiteId::ALL {
            let sid = match id {
                SiteId::Login => StepId::PatchLogin,
                SiteId::Question => StepId::PatchQuestion,
                SiteId::Canvas => StepId::PatchCanvas,
            };
            step(sink, sid, StepState::Skipped, Some("Already patched".into()));
        }
        step(sink, StepId::Verify, StepState::Active, None);
        let sites2 = classify(exe).unwrap_or_default();
        for s in &sites2 {
            emit(sink, Event::Site { id: s.id, state: s.state });
        }
        let ok = sites2.iter().all(|s| s.state == SiteState::Patched);
        step(
            sink,
            StepId::Verify,
            if ok { StepState::Done } else { StepState::Failed },
            Some("3 of 3 sites verified".into()),
        );
        log(sink, Level::Ok, "verify: 3/3 sites PASS (already patched)");
        let out = Outcome::PassNoop;
        emit(sink, Event::Done { outcome: out.clone() });
        return out;
    }

    if cancel.load(Ordering::SeqCst) {
        log(sink, Level::Warn, "cancelled — nothing was written");
        return Outcome::Cancelled;
    }

    step(sink, StepId::Backup, StepState::Active, Some("Copying to PacketTracer.exe.bak…".into()));
    let bak = backup_path(exe);
    if bak.exists() {
        step(sink, StepId::Backup, StepState::Skipped, Some("Backup already exists — left untouched".into()));
        log(sink, Level::Info, format!("backup: {} exists, left untouched", bak.display()));
    } else {
        match fs::copy(exe, &bak) {
            Ok(_) => {
                step(sink, StepId::Backup, StepState::Done, Some("Saved PacketTracer.exe.bak".into()));
                log(sink, Level::Ok, format!("backup: {} created", bak.display()));
            }
            Err(e) => {
                step(sink, StepId::Backup, StepState::Failed, Some(e.to_string()));
                log(sink, Level::Err, format!("backup failed: {e}"));
                return Outcome::Fail(format!("backup couldn't be created: {e}"));
            }
        }
    }

    let data = match fs::read(exe) {
        Ok(d) => d,
        Err(e) => {
            log(sink, Level::Err, format!("read: {e}"));
            return Outcome::Fail(e.to_string());
        }
    };
    let secs = match parse_sections(&data) {
        Ok(s) => s,
        Err(e) => return Outcome::Fail(e),
    };
    let mut buf = data;
    if let Err(e) = patch_buffer(&mut buf, &secs) {
        return Outcome::Fail(e);
    }

    for (id, sid, detail) in [
        (SiteId::Login, StepId::PatchLogin, format!("Writing 5 bytes at {LOGIN_VA:#x}…")),
        (SiteId::Question, StepId::PatchQuestion, format!("Writing 15 bytes at {QUEST_VA:#x}…")),
        (SiteId::Canvas, StepId::PatchCanvas, format!("Writing hook at {HIJACK_VA:#x} and 320-byte block at {CAVE_VA:#x}…")),
    ] {
        let was = sites.iter().find(|s| s.id == id).map(|s| s.state);
        if was == Some(SiteState::Pristine) {
            step(sink, sid, StepState::Active, Some(detail));
        }
    }

    if let Err(e) = write_atomic(exe, &buf) {
        for sid in [StepId::PatchLogin, StepId::PatchQuestion, StepId::PatchCanvas] {
            step(sink, sid, StepState::Failed, Some(e.clone()));
        }
        log(sink, Level::Err, e.clone());
        return Outcome::FailWrite(e);
    }
    for (id, sid) in [
        (SiteId::Login, StepId::PatchLogin),
        (SiteId::Question, StepId::PatchQuestion),
        (SiteId::Canvas, StepId::PatchCanvas),
    ] {
        let was = sites.iter().find(|s| s.id == id).map(|s| s.state);
        if was == Some(SiteState::Pristine) {
            step(sink, sid, StepState::Done, Some("Patched".into()));
        } else {
            step(sink, sid, StepState::Skipped, Some("Already patched".into()));
        }
    }
    log(sink, Level::Ok, "patch: written (atomic replace)");

    step(sink, StepId::Verify, StepState::Active, Some("Re-reading the file and checking all 3 sites…".into()));
    let sites2 = match classify(exe) {
        Ok(s) => s,
        Err(e) => {
            step(sink, StepId::Verify, StepState::Failed, Some(e.clone()));
            return Outcome::Fail(e);
        }
    };
    for s in &sites2 {
        emit(sink, Event::Site { id: s.id, state: s.state });
        if s.state != SiteState::Patched {
            step(sink, StepId::Verify, StepState::Failed, Some(format!("{} doesn't match after writing", s.id.name())));
            log(sink, Level::Err, format!("verify: {} MISMATCH", s.id.name()));
            return Outcome::FailVerify { site: s.id };
        }
    }
    step(sink, StepId::Verify, StepState::Done, Some("3 of 3 sites verified".into()));
    log(sink, Level::Ok, "verify: 3/3 sites PASS");
    let out = Outcome::Pass { written: n_pristine };
    emit(sink, Event::Done { outcome: out.clone() });
    out
}

pub fn is_sharing_violation(e: &io::Error) -> bool {
    e.raw_os_error() == Some(ERROR_SHARING_VIOLATION as i32)
}

pub fn retry_open<F: FnMut() -> bool>(mut f: F, tries: u32, delay: Duration) -> bool {
    for i in 0..tries {
        if f() {
            return true;
        }
        if i + 1 < tries {
            std::thread::sleep(delay);
        }
    }
    false
}
