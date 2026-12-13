use std::io::{BufReader, Write};
use std::net::TcpStream;
use std::time::Duration;
use ptmp::*;

fn apply_args(mut call: IpcCall, sargs: &[String]) -> IpcCall {
    for a in sargs {
        let (kind, val) = a.split_once(':').unwrap_or(("qstring", a.as_str()));
        call = match kind {
            "int" => call.int(val.parse().expect("int arg")),
            "bool" => call.bool(matches!(val, "1" | "true" | "yes")),
            "double" => call.double(val.parse().expect("double arg")),
            "ip" => call.ip(val),
            "uuid" => call.uuid(val),
            "string" => call.string(val),
            _ => call.qstring(val),
        };
    }
    call
}

fn main() {
    let mut port: u16 = 39000;
    let mut app_id = String::from("net.netacad.cisco.ipctest");
    let mut secret = String::from("cisco");
    let mut segments: Vec<(String, Vec<String>)> = Vec::new();
    let mut msg_id: i32 = 1;
    let mut timeout_secs: u64 = 3;

    let argv: Vec<String> = std::env::args().skip(1).collect();
    let mut i = 0;
    while i < argv.len() {
        match argv[i].as_str() {
            "--port" => {
                port = argv[i + 1].parse().expect("port");
                i += 2;
            }
            "--id" => {
                app_id = argv[i + 1].clone();
                i += 2;
            }
            "--secret" => {
                secret = argv[i + 1].clone();
                i += 2;
            }
            "--call" => {
                segments = argv[i + 1]
                    .split(',')
                    .map(|s| (s.to_string(), Vec::new()))
                    .collect();
                i += 2;
            }
            "--seg" => {
                segments.push((argv[i + 1].clone(), Vec::new()));
                i += 2;
            }
            "--arg" => {
                segments
                    .last_mut()
                    .expect("--arg before any segment")
                    .1
                    .push(argv[i + 1].clone());
                i += 2;
            }
            "--msgid" => {
                msg_id = argv[i + 1].parse().expect("msgid");
                i += 2;
            }
            "--timeout" => {
                timeout_secs = argv[i + 1].parse().expect("timeout");
                i += 2;
            }
            other => {
                eprintln!("unknown arg {}", other);
                std::process::exit(2);
            }
        }
    }

    let stream = match TcpStream::connect(("127.0.0.1", port)) {
        Ok(s) => s,
        Err(e) => {
            eprintln!("connect failed: {}", e);
            std::process::exit(1);
        }
    };
    stream
        .set_read_timeout(Some(Duration::from_secs(timeout_secs)))
        .unwrap();
    stream
        .set_write_timeout(Some(Duration::from_secs(timeout_secs)))
        .unwrap();
    let mut writer = stream.try_clone().expect("clone");
    let mut reader = BufReader::new(stream);

    println!("== nego -> {}", port);
    let props = NegotiationProps::default();
    let nego = negotiate(&mut writer, &mut reader, &props);
    match &nego {
        Ok(n) => {
            println!(
                "nego ok: ver={} uuid={} enc={} encr={} comp={} auth={} ts={} ka={}",
                n.version, n.server_uuid, n.encoding, n.encryption, n.compression,
                n.authentication, n.server_timestamp, n.keepalive_secs
            );
            println!("raw: {:?}", n.raw.replace('\0', "|"));
        }
        Err(e) => {
            eprintln!("nego failed: {}", e);
            std::process::exit(1);
        }
    }
    writer.flush().ok();

    let negotiated = nego.unwrap();
    println!("== auth id={} type={}", app_id, negotiated.authentication);
    writer.write_all(&auth_request(&app_id)).expect("send auth req");
    writer.flush().ok();
    let (t, chal_val) = read_ltv(&mut reader).expect("read challenge");
    println!("-- ltv type={} len={}", t, chal_val.len());
    print!("{}", hexdump(&chal_val));
    if t == LTV_DISCONNECT {
        eprintln!("disconnect during challenge: {}", String::from_utf8_lossy(&chal_val));
        std::process::exit(3);
    }
    if t != LTV_AUTH_CHALLENGE {
        eprintln!("expected challenge(3), got {}", t);
        std::process::exit(3);
    }
    let challenge = auth_challenge_value(&chal_val);
    println!("challenge: {:?}", challenge);
    let digest = digest_for(negotiated.authentication, &challenge, &secret);
    println!("digest: {}", String::from_utf8_lossy(&digest));
    writer.write_all(&auth_response(&app_id, &digest)).expect("send auth resp");
    writer.flush().ok();
    let (t, status) = read_ltv(&mut reader).expect("read status");
    println!("-- ltv type={} len={}", t, status.len());
    print!("{}", hexdump(&status));
    println!("ascii: {}", String::from_utf8_lossy(&status).replace('\0', "|"));
    if t == LTV_DISCONNECT {
        eprintln!("AUTH PHASE: server disconnected");
        std::process::exit(3);
    }
    if t != LTV_AUTH_STATUS || status.is_empty() || status[0] == 0 {
        println!("AUTH REJECTED");
        std::process::exit(3);
    }
    println!("AUTH OK");

    let names: Vec<&str> = segments.iter().map(|(n, _)| n.as_str()).collect();
    let mut call = IpcCall::new(msg_id, &names[..1]);
    call = apply_args(call, &segments[0].1);
    for (name, sargs) in segments.iter().skip(1) {
        call = call.push_segment(name);
        call = apply_args(call, sargs);
    }
    let bytes = call.encode();
    println!("== ipc call {}", segments.iter().map(|(n, _)| n.as_str()).collect::<Vec<_>>().join("."));
    print!("{}", hexdump(&bytes));
    writer.write_all(&bytes).expect("send call");
    writer.flush().ok();

    loop {
        match read_ltv(&mut reader) {
            Ok((t, v)) => {
                println!("-- ltv type={} len={}", t, v.len());
                print!("{}", hexdump(&v));
                if t == LTV_KEEPALIVE {
                    continue;
                }
                if t == LTV_IPC_RESPONSE {
                    match decode_response(&v) {
                        Ok((id, vals)) => println!("msg_id={} values={:?}", id, vals),
                        Err(e) => println!("decode: {}", e),
                    }
                    break;
                }
                if t == LTV_IPC_ERROR || t == LTV_DISCONNECT {
                    match decode_status(&v) {
                        Ok((id, class, text)) => {
                            println!("error msg_id={} class={} text={}", id, class, text)
                        }
                        Err(_) => {
                            let end = v.iter().position(|&b| b == 0).unwrap_or(v.len().min(256));
                            println!(
                                "ascii: {}",
                                String::from_utf8_lossy(&v[..end]).replace('\0', "|")
                            );
                        }
                    }
                    break;
                }
            }
            Err(e) => {
                eprintln!("read: {}", e);
                break;
            }
        }
    }
}
