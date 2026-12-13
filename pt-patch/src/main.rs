// language: Rust, file: pt-patch/src/main.rs, target: Windows 11
// pt-patch CLI — patch / verify / restore Packet Tracer 9.0.1.0858 (x64). Runs standalone from PowerShell.

use std::path::PathBuf;
use std::process::exit;

use pt_patch_core::{
    classify, default_exe_path, default_install_dir, detect, human_size, is_elevated, run_job, Event, Job, Level,
    Outcome, StepId,
};

const HELP: &str = "\
pt-patch — Packet Tracer 9.0.1.0858 (x64) binary patcher

USAGE:
  pt-patch [OPTIONS]

OPTIONS:
  (none)              Patch the default install: C:\\Program Files\\Cisco Packet Tracer 9.0.1\\bin\\PacketTracer.exe
  --exe PATH          Patch a specific PacketTracer.exe
  --verify-only       Read-only check of the 3 patch sites (exit 0 only if all 3 patched)
  --restore           Restore PacketTracer.exe from PacketTracer.exe.bak
  --install PATH      Run the Cisco installer silently (no windows), then patch the result
  --dir PATH          Install folder for --install (default: C:\\Program Files\\Cisco Packet Tracer 9.0.1)
  --help, -h          Show this help

PATCH SITES:
  login-skip      0x14249AEB3   skip the sign-in call at startup
  question-skip   0x1424431F9   answer the first-run multi-user prompt with No
  canvas-api      0x14264C70E   add note add/remove over IPC (port 39000)

NOTES:
  Needs Administrator rights to write under Program Files.
  A backup, PacketTracer.exe.bak, is saved next to the target before the first write.
  Existing backups are never overwritten. Offline — no network, no telemetry.

EXIT CODES:
  0   success (patched / verified / restored)
  1   failure (foreign bytes, verify fail, write fail, bad args)
";

fn level_tag(l: Level) -> &'static str {
    match l {
        Level::Info => "INFO",
        Level::Ok => "OK  ",
        Level::Warn => "WARN",
        Level::Err => "ERR ",
    }
}

fn step_name(id: StepId) -> &'static str {
    match id {
        StepId::Detect => "detect",
        StepId::Install => "install",
        StepId::Check => "check",
        StepId::Backup => "backup",
        StepId::PatchLogin => "login-skip",
        StepId::PatchQuestion => "question-skip",
        StepId::PatchCanvas => "canvas-api",
        StepId::Verify => "verify",
    }
}

fn main() {
    let mut exe: Option<PathBuf> = None;
    let mut verify_only = false;
    let mut restore = false;
    let mut installer: Option<PathBuf> = None;
    let mut install_dir: Option<PathBuf> = None;

    let mut args = std::env::args().skip(1).peekable();
    while let Some(a) = args.next() {
        match a.as_str() {
            "--exe" => {
                exe = Some(PathBuf::from(args.next().unwrap_or_else(|| need("--exe"))));
            }
            "--verify-only" => verify_only = true,
            "--restore" => restore = true,
            "--install" => {
                installer = Some(PathBuf::from(args.next().unwrap_or_else(|| need("--install"))));
            }
            "--dir" => {
                install_dir = Some(PathBuf::from(args.next().unwrap_or_else(|| need("--dir"))));
            }
            "--help" | "-h" => {
                print!("{HELP}");
                return;
            }
            other => {
                eprintln!("unknown arg: {other}");
                eprintln!("run: pt-patch --help");
                exit(1);
            }
        }
    }

    if !is_elevated() {
        eprintln!("WARN  not running as Administrator — writes under Program Files will fail");
    }

    let cancel = std::sync::atomic::AtomicBool::new(false);
    let mut sink = |ev: Event| match ev {
        Event::Log { level, text } => println!("{}  {text}", level_tag(level)),
        Event::Step { id, state, detail } => {
            if matches!(state, pt_patch_core::StepState::Failed) {
                eprintln!(
                    "step {} FAILED{}",
                    step_name(id),
                    detail.map(|d| format!(": {d}")).unwrap_or_default()
                );
            }
        }
        Event::Site { .. } => {}
        Event::Done { .. } => {}
    };

    if verify_only {
        let path = exe.unwrap_or_else(default_exe_path);
        let sites = match classify(&path) {
            Ok(s) => s,
            Err(e) => {
                eprintln!("{e}");
                exit(1);
            }
        };
        let mut patched = 0;
        for s in &sites {
            println!("{}: {:?}", s.id.name(), s.state);
            if s.state == pt_patch_core::SiteState::Patched {
                patched += 1;
            }
        }
        if let Ok(d) = detect(&path) {
            println!("target: {:?}, {}", d.kind, human_size(d.size));
        }
        println!("{patched}/3 sites patched");
        exit(if patched == 3 { 0 } else { 1 });
    }

    if restore {
        let path = exe.unwrap_or_else(default_exe_path);
        let out = run_job(Job::Restore { exe: path }, &cancel, &mut sink);
        match out {
            Outcome::Pass { .. } | Outcome::PassNoop => {
                println!("RESTORED");
                return;
            }
            other => {
                eprintln!("{other:?}");
                exit(1);
            }
        }
    }

    let job = if let Some(inst) = installer {
        Job::InstallAndPatch {
            installer: inst,
            dir: install_dir.unwrap_or_else(default_install_dir),
        }
    } else {
        Job::Patch { exe: exe.unwrap_or_else(default_exe_path) }
    };

    let out = run_job(job, &cancel, &mut sink);
    match out {
        Outcome::Pass { .. } | Outcome::PassNoop => {
            println!("ALL OK");
        }
        other => {
            eprintln!("{other:?}");
            exit(1);
        }
    }
}

fn need(flag: &str) -> String {
    eprintln!("missing value for {flag}");
    exit(1);
}
