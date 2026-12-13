import fs from 'fs';
const path = 'C:\\Users\\User\\Downloads\\0c00f9529f2830fbde93bad13d33a6cf\\ptbridge\\ptmcp\\src\\main.rs';
let text = fs.readFileSync(path, 'utf8');

const oldCode = `fn resolve_port() -> Result<u16, String> {
    let sel = SELECTED_PORT.load(Ordering::SeqCst);
    if sel != 0 {
        return Ok(sel);
    }
    discover_ports(PT_PORT_MAX).into_iter().next().ok_or_else(|| {
        format!(
            "io: no Packet Tracer instance reachable (scanned ports {}-{}; is Packet Tracer running?)",
            PT_PORT, PT_PORT_MAX
        )
    })
}`;

const newCode = `fn resolve_port() -> Result<u16, String> {
    let sel = SELECTED_PORT.load(Ordering::SeqCst);
    if sel != 0 {
        return Ok(sel);
    }
    if TcpStream::connect(("127.0.0.1", PT_PORT)).is_ok() {
        SELECTED_PORT.store(PT_PORT, Ordering::SeqCst);
        return Ok(PT_PORT);
    }
    let found = discover_ports(PT_PORT_MAX).into_iter().next().ok_or_else(|| {
        format!(
            "io: no Packet Tracer instance reachable (scanned ports {}-{}; is Packet Tracer running?)",
            PT_PORT, PT_PORT_MAX
        )
    })?;
    SELECTED_PORT.store(found, Ordering::SeqCst);
    Ok(found)
}`;

const norm = t => t.replace(/\r\n/g, '\n');
if (norm(text).includes(norm(oldCode))) {
    text = norm(text).replace(norm(oldCode), norm(newCode));
    fs.writeFileSync(path, text.replace(/\n/g, '\r\n'), 'utf8');
    console.log('REPLACED_OK');
} else {
    console.log('PATTERN_NOT_FOUND');
}
