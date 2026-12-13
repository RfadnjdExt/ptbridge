// language: Rust, file: ptmcp/src/http.rs, target: Windows 11, MSVC
// Streamable HTTP transport that runs inside the ptmcp process itself.
// No child process and no JSON-RPC id remapping: handle() already echoes the
// client's own id, so the bridge that existed only to translate ids is gone.
//
// The HTTP/1.1 layer is written here rather than taken from a crate because the
// only crate that fits the blocking style (tiny_http) flushes once, after the
// body copy finishes, which makes server-sent events impossible by construction.

use std::collections::HashMap;
use std::io::{BufRead, BufReader, Read, Write};
use std::net::{Shutdown, TcpListener, TcpStream};
use std::sync::atomic::{AtomicBool, AtomicU64, Ordering};
use std::sync::mpsc::RecvTimeoutError;
use std::sync::{Arc, LazyLock, Mutex};
use std::time::{Duration, Instant, SystemTime, UNIX_EPOCH};

use serde_json::{json, Value};

use crate::oauth;

const SUPPORTED_VERSIONS: &[&str] = &["2025-11-25", "2025-06-18", "2025-03-26", "2024-11-05"];
const MAX_WORKERS: u64 = 64;
const MAX_HEADERS: usize = 64;
const MAX_HEAD_LINE: u64 = 8 * 1024;
const DRAIN_CAP: usize = 64 * 1024 * 1024;
const PING_EVERY: Duration = Duration::from_secs(25);
const IDLE_TIMEOUT: Duration = Duration::from_secs(75);

// ---------------------------------------------------------------- config

#[derive(PartialEq)]
enum Mode {
    Auto,
    Json,
    Sse,
}

pub(crate) struct Config {
    token: String,
    origins: Vec<String>,
    response_mode: Mode,
    max_body: usize,
    public_url: Option<String>,
}

impl Config {
    fn from_env() -> Result<Config, String> {
        let token = std::env::var("PTBRIDGE_TOKEN").unwrap_or_default();
        if token.len() < 16 {
            return Err("PTBRIDGE_TOKEN must be at least 16 chars".into());
        }
        Ok(Config {
            token,
            origins: std::env::var("PTBRIDGE_TRUSTED_ORIGINS")
                .unwrap_or_default()
                .split(',')
                .map(|s| s.trim().to_string())
                .filter(|s| !s.is_empty())
                .collect(),
            response_mode: match std::env::var("PTBRIDGE_RESPONSE_MODE")
                .unwrap_or_else(|_| "auto".into())
                .to_lowercase()
                .as_str()
            {
                "json" => Mode::Json,
                "sse" => Mode::Sse,
                _ => Mode::Auto,
            },
            max_body: std::env::var("PTBRIDGE_MAX_BODY")
                .ok()
                .and_then(|v| v.parse::<usize>().ok())
                .unwrap_or(8 * 1024 * 1024),
            public_url: std::env::var("PTBRIDGE_PUBLIC_URL")
                .ok()
                .map(|s| s.trim().trim_end_matches('/').to_string())
                .filter(|s| !s.is_empty()),
        })
    }
}

// ---------------------------------------------------------------- small helpers

fn safe_equal(presented: &[u8], expected: &[u8]) -> bool {
    if presented.len() != expected.len() {
        // touch the whole expected buffer so the timing does not leak the length
        let mut acc = 0u8;
        for b in expected {
            acc |= *b;
        }
        std::hint::black_box(acc);
        return false;
    }
    let mut diff = 0u8;
    for i in 0..expected.len() {
        diff |= presented[i] ^ expected[i];
    }
    diff == 0
}

static UUID_COUNTER: AtomicU64 = AtomicU64::new(0);

fn uuid_v4() -> String {
    use std::collections::hash_map::RandomState;
    use std::hash::{BuildHasher, Hasher};

    let mut bytes = [0u8; 16];
    for half in 0..2u64 {
        // RandomState is seeded from OS entropy, mixed with a counter and the
        // clock so two calls inside the same nanosecond still differ
        let mut hasher = RandomState::new().build_hasher();
        hasher.write_u64(UUID_COUNTER.fetch_add(1, Ordering::Relaxed));
        hasher.write_u64(half);
        if let Ok(d) = SystemTime::now().duration_since(UNIX_EPOCH) {
            hasher.write_u128(d.as_nanos());
        }
        bytes[(half as usize) * 8..(half as usize) * 8 + 8]
            .copy_from_slice(&hasher.finish().to_le_bytes());
    }
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    let h = |b: &[u8]| b.iter().map(|x| format!("{:02x}", x)).collect::<String>();
    format!(
        "{}-{}-{}-{}-{}",
        h(&bytes[0..4]),
        h(&bytes[4..6]),
        h(&bytes[6..8]),
        h(&bytes[8..10]),
        h(&bytes[10..16])
    )
}

// ---------------------------------------------------------------- sessions

struct Session {
    initialized: AtomicBool,
    /// one liveness flag per open GET stream; DELETE flips them to end the streams
    streams: Mutex<Vec<Arc<AtomicBool>>>,
    last_seen: Mutex<Instant>,
}

impl Session {
    fn new() -> Session {
        Session {
            initialized: AtomicBool::new(false),
            streams: Mutex::new(Vec::new()),
            last_seen: Mutex::new(Instant::now()),
        }
    }
    fn touch(&self) {
        *self.last_seen.lock().unwrap_or_else(|e| e.into_inner()) = Instant::now();
    }
    fn idle_for(&self) -> Duration {
        self.last_seen
            .lock()
            .unwrap_or_else(|e| e.into_inner())
            .elapsed()
    }
    fn has_streams(&self) -> bool {
        !self
            .streams
            .lock()
            .unwrap_or_else(|e| e.into_inner())
            .is_empty()
    }
}

static SESSIONS: LazyLock<Mutex<HashMap<String, Arc<Session>>>> =
    LazyLock::new(|| Mutex::new(HashMap::new()));

const MAX_SESSIONS: usize = 16;
const SESSION_IDLE: Duration = Duration::from_secs(2 * 60 * 60);

fn session_get(id: &str) -> Option<Arc<Session>> {
    SESSIONS
        .lock()
        .unwrap_or_else(|e| e.into_inner())
        .get(id)
        .cloned()
}

fn session_new() -> (String, Arc<Session>) {
    let mut map = SESSIONS.lock().unwrap_or_else(|e| e.into_inner());
    if map.len() >= MAX_SESSIONS {
        let victim = map
            .iter()
            .max_by_key(|(_, s)| s.idle_for())
            .map(|(k, _)| k.clone());
        if let Some(k) = victim {
            map.remove(&k);
        }
    }
    let id = uuid_v4();
    let s = Arc::new(Session::new());
    map.insert(id.clone(), s.clone());
    (id, s)
}

fn session_drop(id: &str) -> bool {
    let removed = SESSIONS
        .lock()
        .unwrap_or_else(|e| e.into_inner())
        .remove(id);
    match removed {
        Some(s) => {
            for flag in s.streams.lock().unwrap_or_else(|e| e.into_inner()).iter() {
                flag.store(false, Ordering::SeqCst);
            }
            true
        }
        None => false,
    }
}

fn reap_sessions() {
    let mut map = SESSIONS.lock().unwrap_or_else(|e| e.into_inner());
    map.retain(|_, s| !(s.idle_for() > SESSION_IDLE && !s.has_streams()));
}

// ---------------------------------------------------------------- request head

struct Head {
    method: String,
    path: String,
    keep_alive: bool,
    headers: Vec<(String, String)>,
}

impl Head {
    fn header(&self, name: &str) -> Option<&str> {
        self.headers
            .iter()
            .find(|(k, _)| k.eq_ignore_ascii_case(name))
            .map(|(_, v)| v.as_str())
    }
    fn content_length(&self) -> Option<usize> {
        self.header("content-length")
            .and_then(|v| v.trim().parse::<usize>().ok())
    }
}

fn public_base(cfg: &Config, head: &Head) -> String {
    if let Some(url) = &cfg.public_url {
        return url.clone();
    }
    let host = head.header("host").unwrap_or("127.0.0.1").to_string();
    let local =
        host.starts_with("127.0.0.1") || host.starts_with("localhost") || host.starts_with("[::1]");
    format!("{}://{}", if local { "http" } else { "https" }, host)
}

fn read_line(r: &mut BufReader<TcpStream>) -> Result<Option<String>, String> {
    let mut buf = Vec::new();
    let n = match r.by_ref().take(MAX_HEAD_LINE).read_until(b'\n', &mut buf) {
        Ok(n) => n,
        Err(e) => {
            // an idle keep-alive socket must close quietly. Writing a 400 here
            // would land on a pooled connection and corrupt the next request.
            let idle = buf.is_empty()
                && matches!(
                    e.kind(),
                    std::io::ErrorKind::WouldBlock | std::io::ErrorKind::TimedOut
                );
            if idle {
                return Ok(None);
            }
            return Err(e.to_string());
        }
    };
    if n == 0 {
        return Ok(None);
    }
    if buf.last() != Some(&b'\n') {
        return Err("request line too long".into());
    }
    Ok(Some(
        String::from_utf8_lossy(&buf)
            .trim_end_matches(['\r', '\n'])
            .to_string(),
    ))
}

fn read_head(r: &mut BufReader<TcpStream>) -> Result<Option<Head>, String> {
    let mut request_line = match read_line(r)? {
        Some(s) => s,
        None => return Ok(None),
    };
    // tolerate stray blank lines between keep-alive requests
    let mut guard = 0;
    while request_line.is_empty() {
        guard += 1;
        if guard > 4 {
            return Ok(None);
        }
        request_line = match read_line(r)? {
            Some(s) => s,
            None => return Ok(None),
        };
    }

    let mut parts = request_line.split_whitespace();
    let method = parts.next().unwrap_or("").to_uppercase();
    let path = parts.next().unwrap_or("/").to_string();
    let version = parts.next().unwrap_or("HTTP/1.1");
    if method.is_empty() || !path.starts_with('/') {
        return Err("malformed request line".into());
    }
    let http_11 = version.eq_ignore_ascii_case("HTTP/1.1");

    let mut headers = Vec::new();
    loop {
        let line = match read_line(r)? {
            Some(s) => s,
            None => return Err("truncated headers".into()),
        };
        if line.is_empty() {
            break;
        }
        if headers.len() >= MAX_HEADERS {
            return Err("too many headers".into());
        }
        if let Some((k, v)) = line.split_once(':') {
            headers.push((k.trim().to_string(), v.trim().to_string()));
        }
    }

    let connection = headers
        .iter()
        .find(|(k, _)| k.eq_ignore_ascii_case("connection"))
        .map(|(_, v)| v.to_lowercase())
        .unwrap_or_default();
    let keep_alive = if connection.contains("close") {
        false
    } else if connection.contains("keep-alive") {
        true
    } else {
        http_11
    };

    Ok(Some(Head {
        method,
        path,
        keep_alive,
        headers,
    }))
}

enum BodyError {
    Io(String),
}

fn read_body(r: &mut BufReader<TcpStream>, len: usize) -> Result<Vec<u8>, BodyError> {
    let mut buf = vec![0u8; len];
    r.read_exact(&mut buf)
        .map_err(|e| BodyError::Io(e.to_string()))?;
    Ok(buf)
}

/// Consume up to `budget` bytes the peer already announced so the socket can be
/// closed with a FIN instead of a RST that would destroy the response we wrote.
fn drain_body(r: &mut BufReader<TcpStream>, len: usize) {
    let mut left = len.min(DRAIN_CAP);
    let mut buf = vec![0u8; 64 * 1024];
    while left > 0 {
        let want = left.min(buf.len());
        match r.read(&mut buf[..want]) {
            Ok(0) => break,
            Ok(n) => left -= n,
            Err(_) => break,
        }
    }
}

// ---------------------------------------------------------------- responses

fn reason(status: u16) -> &'static str {
    match status {
        200 => "OK",
        201 => "Created",
        202 => "Accepted",
        204 => "No Content",
        302 => "Found",
        400 => "Bad Request",
        401 => "Unauthorized",
        403 => "Forbidden",
        404 => "Not Found",
        405 => "Method Not Allowed",
        406 => "Not Acceptable",
        413 => "Payload Too Large",
        415 => "Unsupported Media Type",
        503 => "Service Unavailable",
        _ => "OK",
    }
}

fn write_head(
    w: &mut TcpStream,
    status: u16,
    extra: &[(String, String)],
    close: bool,
) -> std::io::Result<()> {
    let mut out = format!("HTTP/1.1 {} {}\r\n", status, reason(status));
    for (k, v) in extra {
        out.push_str(&format!("{}: {}\r\n", k, v));
    }
    out.push_str(if close {
        "Connection: close\r\n\r\n"
    } else {
        "Connection: keep-alive\r\n\r\n"
    });
    w.write_all(out.as_bytes())?;
    w.flush()
}

fn respond_body(
    w: &mut TcpStream,
    status: u16,
    mut extra: Vec<(String, String)>,
    body: &[u8],
    close: bool,
) -> std::io::Result<()> {
    extra.push(("Content-Type".into(), "text/plain; charset=utf-8".into()));
    extra.push(("Content-Length".into(), body.len().to_string()));
    extra.push(("Cache-Control".into(), "no-store".into()));
    write_head(w, status, &extra, close)?;
    w.write_all(body)?;
    w.flush()
}

fn respond_text(w: &mut TcpStream, status: u16, text: &str, close: bool) -> std::io::Result<()> {
    respond_body(w, status, vec![], format!("{}\n", text).as_bytes(), close)
}

fn respond_json(
    w: &mut TcpStream,
    status: u16,
    body: &Value,
    mut extra: Vec<(String, String)>,
    close: bool,
) -> std::io::Result<()> {
    let text = body.to_string();
    extra.push(("Content-Type".into(), "application/json".into()));
    extra.push(("Content-Length".into(), text.len().to_string()));
    extra.push(("Cache-Control".into(), "no-store".into()));
    write_head(w, status, &extra, close)?;
    w.write_all(text.as_bytes())?;
    w.flush()
}

/// A response with no body. Without Content-Length a keep-alive client cannot
/// tell where the message ends, so the zero is mandatory rather than cosmetic.
fn respond_empty(
    w: &mut TcpStream,
    status: u16,
    mut extra: Vec<(String, String)>,
    close: bool,
) -> std::io::Result<()> {
    extra.push(("Content-Length".into(), "0".into()));
    extra.push(("Cache-Control".into(), "no-store".into()));
    write_head(w, status, &extra, close)
}

/// CORS headers for a browser-side caller.
///
/// Claude's "add custom connector" dialog inspects the server from the page
/// itself, not from Anthropic's backend. A cross-origin fetch is only allowed
/// when the reply names the calling origin, so a correct 401 that carries no
/// `Access-Control-Allow-Origin` reads to the browser as a dead server - the
/// dialog then says it cannot determine how to sign in, even though every route
/// answers properly over plain HTTP. Echo the caller's origin back, and make the
/// auth header readable, because `WWW-Authenticate` is what carries the hint to
/// the discovery document.
fn cors_headers(cfg: &Config, head: &Head) -> Vec<(String, String)> {
    let Some(origin) = head.header("origin").map(|s| s.trim().to_string()) else {
        return Vec::new();
    };
    if origin.is_empty() || origin == "null" {
        return Vec::new();
    }
    // An empty allowlist means "no origin lock configured" and is answered with
    // the caller's own origin; a configured list is enforced by the caller
    // before this point, so anything that arrives here is already trusted.
    if !cfg.origins.is_empty() && !cfg.origins.iter().any(|o| o == &origin) {
        return Vec::new();
    }
    vec![
        ("Access-Control-Allow-Origin".into(), origin),
        ("Vary".into(), "Origin".into()),
        (
            "Access-Control-Expose-Headers".into(),
            "mcp-session-id, www-authenticate, content-length".into(),
        ),
    ]
}

fn send_reply(w: &mut TcpStream, reply: oauth::Reply, close: bool) -> std::io::Result<()> {
    let mut extra = reply.extra;
    extra.push(("Content-Type".into(), reply.content_type));
    extra.push(("Content-Length".into(), reply.body.len().to_string()));
    write_head(w, reply.status, &extra, close)?;
    if !reply.body.is_empty() {
        w.write_all(reply.body.as_bytes())?;
    }
    w.flush()
}

fn sse_chunk(w: &mut TcpStream, data: &[u8]) -> std::io::Result<()> {
    w.write_all(format!("{:x}\r\n", data.len()).as_bytes())?;
    w.write_all(data)?;
    w.write_all(b"\r\n")?;
    w.flush()
}

fn rpc_error(code: i64, message: &str) -> Value {
    json!({"jsonrpc": "2.0", "id": null, "error": {"code": code, "message": message}})
}

fn rpc_error_with_data(code: i64, message: &str, data: &str) -> Value {
    json!({"jsonrpc": "2.0", "id": null, "error": {"code": code, "message": message, "data": data}})
}

fn sse_frame(payload: &Value) -> String {
    let list: Vec<&Value> = match payload.as_array() {
        Some(a) => a.iter().collect(),
        None => vec![payload],
    };
    let mut out = String::new();
    for m in list {
        out.push_str("event: message\ndata: ");
        out.push_str(&m.to_string());
        out.push_str("\n\n");
    }
    out
}

// ---------------------------------------------------------------- dispatch

/// One JSON-RPC message in, at most one reply out.
fn dispatch(msg: &Value, session: &Session) -> Option<Value> {
    if msg.get("jsonrpc").and_then(|v| v.as_str()) != Some("2.0") {
        return Some(json!({
            "jsonrpc": "2.0",
            "id": msg.get("id").cloned().unwrap_or(Value::Null),
            "error": {"code": -32600, "message": "Invalid Request"}
        }));
    }
    let method = match msg.get("method").and_then(|m| m.as_str()) {
        Some(m) => m.to_string(),
        None => {
            return Some(json!({
                "jsonrpc": "2.0",
                "id": msg.get("id").cloned().unwrap_or(Value::Null),
                "error": {"code": -32600, "message": "Client responses are not accepted on this endpoint"}
            }))
        }
    };

    let is_notification = msg.get("id").map(|v| v.is_null()).unwrap_or(true);
    if is_notification {
        if method == "notifications/initialized" {
            session.initialized.store(true, Ordering::SeqCst);
        }
        // notification egress for tools lives in crate::notify(); nothing to send back
        return None;
    }

    let text = crate::handle(msg)?;
    if method == "initialize" {
        if let Ok(v) = serde_json::from_str::<Value>(&text) {
            let r = v.get("result").cloned().unwrap_or(Value::Null);
            eprintln!(
                "mcp: initialize asked={} answered={} caps={} server={}",
                msg.get("params")
                    .and_then(|p| p.get("protocolVersion"))
                    .and_then(|x| x.as_str())
                    .unwrap_or("-"),
                r.get("protocolVersion")
                    .and_then(|x| x.as_str())
                    .unwrap_or("-"),
                r.get("capabilities")
                    .map(|c| c.to_string())
                    .unwrap_or_default(),
                r.get("serverInfo")
                    .map(|c| c.to_string())
                    .unwrap_or_default()
            );
        }
        session.initialized.store(true, Ordering::SeqCst);
    }
    serde_json::from_str::<Value>(&text).ok()
}

// ---------------------------------------------------------------- POST

fn handle_post(w: &mut TcpStream, head: &Head, cfg: &Config, body: &[u8]) -> bool {
    let ctype = head.header("content-type").unwrap_or("").to_lowercase();
    if !ctype.contains("application/json") {
        let _ = respond_text(w, 415, "Content-Type must be application/json", false);
        return head.keep_alive;
    }
    let accept = head.header("accept").unwrap_or("").to_lowercase();
    if !accept.is_empty()
        && !accept.contains("application/json")
        && !accept.contains("text/event-stream")
        && !accept.contains("*/*")
    {
        let _ = respond_text(
            w,
            406,
            "Accept must include application/json or text/event-stream",
            false,
        );
        return head.keep_alive;
    }

    let parsed: Value = match serde_json::from_str(&String::from_utf8_lossy(body)) {
        Ok(v) => v,
        Err(e) => {
            let _ = respond_json(
                w,
                400,
                &rpc_error_with_data(-32700, "Parse error", &e.to_string()),
                vec![],
                false,
            );
            return head.keep_alive;
        }
    };

    let batch = parsed.is_array();
    let messages: Vec<Value> = if batch {
        parsed.as_array().cloned().unwrap_or_default()
    } else {
        vec![parsed]
    };
    if batch && messages.is_empty() {
        let _ = respond_json(
            w,
            400,
            &rpc_error(-32600, "Invalid Request: empty batch"),
            vec![],
            false,
        );
        return head.keep_alive;
    }

    let sid = head.header("mcp-session-id").map(|s| s.to_string());
    let mut session = sid.as_deref().and_then(session_get);

    if session.is_none() {
        let only_init = !batch
            && messages.len() == 1
            && messages[0].get("method").and_then(|m| m.as_str()) == Some("initialize");
        if !only_init {
            let _ = respond_json(
                w,
                400,
                &rpc_error(-32600, "Missing Mcp-Session-Id: initialize first"),
                vec![],
                false,
            );
            return head.keep_alive;
        }
    }

    let mut results: Vec<Value> = Vec::new();
    let mut new_sid: Option<String> = None;

    for msg in &messages {
        if session.is_none() && msg.get("method").and_then(|m| m.as_str()) == Some("initialize") {
            let (id, s) = session_new();
            new_sid = Some(id);
            session = Some(s);
        }
        let Some(s) = session.clone() else {
            results.push(json!({
                "jsonrpc": "2.0",
                "id": msg.get("id").cloned().unwrap_or(Value::Null),
                "error": {"code": -32600, "message": "Invalid Request"}
            }));
            continue;
        };
        s.touch();
        if let Some(reply) = dispatch(msg, &s) {
            results.push(reply);
        }
    }

    for msg in &messages {
        eprintln!(
            "mcp: in {} id={}",
            msg.get("method").and_then(|m| m.as_str()).unwrap_or("-"),
            msg.get("id").map(|i| i.to_string()).unwrap_or_default()
        );
    }
    for r in &results {
        let tools = r
            .get("result")
            .and_then(|x| x.get("tools"))
            .and_then(|t| t.as_array())
            .map(|t| t.len());
        eprintln!(
            "mcp: out id={} error={} tools={:?}",
            r.get("id").map(|i| i.to_string()).unwrap_or_default(),
            r.get("error")
                .and_then(|e| e.get("message"))
                .and_then(|m| m.as_str())
                .unwrap_or("-"),
            tools
        );
    }

    if let Some(s) = &session {
        s.touch();
    }

    let sid_out = new_sid.or(sid);
    let mut extra = Vec::new();
    if let Some(id) = &sid_out {
        extra.push(("Mcp-Session-Id".to_string(), id.clone()));
    }

    if results.is_empty() {
        let _ = respond_empty(w, 202, extra, !head.keep_alive);
        return head.keep_alive;
    }

    let payload: Value = if batch {
        Value::Array(results)
    } else {
        results.into_iter().next().unwrap_or(Value::Null)
    };

    let wants_sse = cfg.response_mode == Mode::Sse
        || (cfg.response_mode == Mode::Auto
            && accept.contains("text/event-stream")
            && !accept.contains("application/json"));

    eprintln!(
        "mcp: reply mode={} bytes={}",
        if wants_sse { "sse" } else { "json" },
        payload.to_string().len()
    );

    if wants_sse {
        extra.push(("Content-Type".into(), "text/event-stream".into()));
        extra.push(("Cache-Control".into(), "no-store".into()));
        extra.push(("Transfer-Encoding".into(), "chunked".into()));
        if write_head(w, 200, &extra, !head.keep_alive).is_err() {
            return false;
        }
        let frame = sse_frame(&payload);
        let _ = sse_chunk(w, frame.as_bytes());
        let _ = w.write_all(b"0\r\n\r\n");
        let _ = w.flush();
        return head.keep_alive;
    }

    let _ = respond_json(w, 200, &payload, extra, !head.keep_alive);
    head.keep_alive
}

// ---------------------------------------------------------------- GET

fn handle_get(w: &mut TcpStream, head: &Head, session: Arc<Session>) -> bool {
    let accept = head.header("accept").unwrap_or("").to_lowercase();
    if !accept.contains("text/event-stream") {
        let _ = respond_text(w, 406, "Accept must include text/event-stream", false);
        return head.keep_alive;
    }
    if !session.initialized.load(Ordering::SeqCst) {
        let _ = respond_text(w, 400, "session is not initialized", false);
        return head.keep_alive;
    }

    let alive = Arc::new(AtomicBool::new(true));
    session
        .streams
        .lock()
        .unwrap_or_else(|e| e.into_inner())
        .push(alive.clone());

    let headers = vec![
        ("Content-Type".to_string(), "text/event-stream".to_string()),
        ("Cache-Control".to_string(), "no-store".to_string()),
        ("Transfer-Encoding".to_string(), "chunked".into()),
        ("X-Accel-Buffering".to_string(), "no".to_string()),
    ];
    if write_head(w, 200, &headers, true).is_err() {
        session
            .streams
            .lock()
            .unwrap_or_else(|e| e.into_inner())
            .retain(|f| !Arc::ptr_eq(f, &alive));
        return false;
    }
    let _ = sse_chunk(w, b": connected\n\n");

    let rx = crate::subscribe_notifications();
    while alive.load(Ordering::SeqCst) {
        let frame: Vec<u8> = match rx.recv_timeout(PING_EVERY) {
            Ok(msg) => format!("event: message\ndata: {}\n\n", msg).into_bytes(),
            Err(RecvTimeoutError::Timeout) => b": ping\n\n".to_vec(),
            Err(RecvTimeoutError::Disconnected) => break,
        };
        if sse_chunk(w, &frame).is_err() {
            break;
        }
    }
    let _ = w.write_all(b"0\r\n\r\n");
    let _ = w.flush();

    session
        .streams
        .lock()
        .unwrap_or_else(|e| e.into_inner())
        .retain(|f| !Arc::ptr_eq(f, &alive));
    false
}

// ---------------------------------------------------------------- connection

fn serve_requests(r: &mut BufReader<TcpStream>, w: &mut TcpStream, cfg: &Config) {
    loop {
        let head = match read_head(r) {
            Ok(Some(h)) => h,
            Ok(None) => return,
            Err(e) => {
                let _ = respond_text(w, 400, &e, true);
                return;
            }
        };

        let path = head.path.split('?').next().unwrap_or("/").to_string();
        let query = head
            .path
            .split_once('?')
            .map(|(_, q)| q.to_string())
            .unwrap_or_default();
        let base = public_base(cfg, &head);

        // origin lock: a foreign Origin is refused before the token is read.
        // The OAuth endpoints are exempt because the consent page is a normal
        // top-level navigation from this server's own origin, not from claude.ai.
        if !cfg.origins.is_empty() && !oauth::is_endpoint(&path) {
            if let Some(origin) = head.header("origin") {
                if !origin.is_empty() && !cfg.origins.iter().any(|o| o == origin) {
                    eprintln!(
                        "mcp-http: origin rejected  {}  (allowed: {})",
                        origin,
                        cfg.origins.join(", ")
                    );
                    let _ = respond_text(w, 403, "origin not allowed", true);
                    return;
                }
            }
        }

        // A browser caller (Claude's connector dialog) needs its origin echoed on
        // every answer, including refusals, or the fetch is discarded unread.
        let cors = cors_headers(cfg, &head);

        // A preflight must be answered before the auth gate. Leaving it to the
        // 401 path means the browser sees a CORS failure instead of a challenge,
        // and the dialog reports the server as uninspectable.
        if head.method == "OPTIONS" {
            let mut headers = cors.clone();
            headers.push((
                "Access-Control-Allow-Headers".into(),
                "authorization, content-type, accept, mcp-session-id, \
                 mcp-protocol-version, last-event-id"
                    .into(),
            ));
            headers.push((
                "Access-Control-Allow-Methods".into(),
                "GET, POST, DELETE, OPTIONS".into(),
            ));
            headers.push(("Access-Control-Max-Age".into(), "600".into()));
            let _ = respond_empty(w, 204, headers, !head.keep_alive);
            if !head.keep_alive {
                return;
            }
            continue;
        }

        if oauth::is_endpoint(&path) {
            let declared = head.content_length().unwrap_or(0);
            let mut body: Vec<u8> = Vec::new();
            if declared > 0 {
                if declared > cfg.max_body {
                    let _ = respond_text(w, 413, "payload too large", true);
                    let _ = w.shutdown(Shutdown::Write);
                    drain_body(r, declared);
                    return;
                }
                match read_body(r, declared) {
                    Ok(b) => body = b,
                    Err(BodyError::Io(e)) => {
                        let _ = respond_text(w, 400, &format!("read error: {}", e), true);
                        return;
                    }
                }
            }
            if let Some(mut reply) =
                oauth::handle(&path, &query, &head.method, &body, &base, &cfg.token)
            {
                reply.extra.extend(cors.clone());
                let _ = send_reply(w, reply, !head.keep_alive);
                if !head.keep_alive {
                    return;
                }
                continue;
            }
        }

        // auth: bearer header first, then the legacy /<token>/mcp path form
        let bearer = head
            .header("authorization")
            .and_then(|v| {
                let t = v.trim();
                t.strip_prefix("Bearer ")
                    .or_else(|| t.strip_prefix("bearer "))
                    .map(|s| s.trim().to_string())
            })
            .or_else(|| {
                head.header("x-ptbridge-token")
                    .map(|s| s.trim().to_string())
            });

        let prefix = format!("/{}", cfg.token);
        let via_path = path == prefix || path.starts_with(&format!("{}/", prefix));

        let authorised = match &bearer {
            Some(b) => safe_equal(b.as_bytes(), cfg.token.as_bytes()) || oauth::access_valid(b),
            None if via_path => true,
            None => false,
        };

        let route = if via_path {
            let rest = path[prefix.len()..].to_string();
            if rest.is_empty() {
                "/".to_string()
            } else {
                rest
            }
        } else {
            path
        };

        let wants_files =
            route == "/files" || route == "/files.zip" || route.starts_with("/files/");
        // The icon is the one asset that may be fetched without a token: a
        // connector UI or a browser tab usually cannot attach a header, and a
        // 96x96 logo leaks nothing. Every other route stays gated.
        let wants_icon = (route == "/icon.png" || route == "/favicon.ico") && head.method == "GET";
        // A bare landing page, also public. Connector setup and any browser tab
        // pointed at the host start here, and a 404 at the root reads as "nothing
        // is running" even when the MCP endpoint is healthy. It carries the
        // <link rel="icon"> that gets the icon into a tab and a connector row.
        let wants_home = route == "/" && head.method == "GET";

        if route != "/mcp" && !wants_files && !wants_icon && !wants_home {
            let _ = respond_text(w, 404, "not found", true);
            return;
        }

        if route == "/mcp" {
            eprintln!(
                "mcp: {} {} accept=[{}] ctype=[{}] ua=[{}]",
                head.method,
                route,
                head.header("accept").unwrap_or("-"),
                head.header("content-type").unwrap_or("-"),
                head.header("user-agent").unwrap_or("-")
            );
        }

        // An unauthenticated MCP call answers 401 with discovery metadata. That
        // is what lets a client run the OAuth flow by itself; answering 404 left
        // it believing the server did not exist.
        if !authorised && !wants_icon && !wants_home {
            eprintln!(
                "mcp: 401 on {}  bearer={} pathform={}",
                route,
                bearer.is_some(),
                via_path
            );
            let mut reply = oauth::challenge(&base);
            reply.extra.extend(cors.clone());
            let _ = send_reply(w, reply, true);
            return;
        }

        // The body is taken off the wire before any decision that can keep the
        // connection alive. Leaving it unread desynchronises the next request on
        // a keep-alive socket: the leftover bytes become the next request line.
        let declared = head.content_length().unwrap_or(0);
        let mut body: Vec<u8> = Vec::new();
        if declared > 0 {
            if declared > cfg.max_body {
                let _ = respond_text(w, 413, "payload too large", true);
                let _ = w.flush();
                let _ = w.shutdown(Shutdown::Write);
                drain_body(r, declared);
                return;
            }
            match read_body(r, declared) {
                Ok(b) => body = b,
                Err(BodyError::Io(e)) => {
                    let _ = respond_text(w, 400, &format!("read error: {}", e), true);
                    return;
                }
            }
        }

        // ---------------------------------------------------------- file bytes
        // Screenshots come back from a tool as base64 inside the conversation,
        // which is unreadable for a remote sandbox: sixty thousand characters per
        // image cannot be retyped. These routes hand out the raw bytes instead, so
        // `curl -o shot.png <base>/files/<name>` produces a byte-identical file and
        // nothing enters the model's context.
        // Anything public is worth a log line: whether Claude's own frontend ever
        // asks for the icon is the only way to tell "not rendered" apart from
        // "never fetched", and those need different answers.
        if wants_home || wants_icon {
            eprintln!(
                "public: {} {} ua=[{}] referer=[{}]",
                head.method,
                route,
                head.header("user-agent").unwrap_or("-"),
                head.header("referer").unwrap_or("-")
            );
        }

        if wants_home {
            // Public on purpose, and deliberately empty of anything secret: a
            // name, an icon, and where the real endpoint is.
            const HOME: &str = r#"<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>ptbridge - Packet Tracer bridge</title>
<link rel="icon" type="image/png" href="/icon.png">
<link rel="apple-touch-icon" href="/icon.png">
<style>
:root { color-scheme: dark }
body { margin: 0; min-height: 100vh; display: grid; place-items: center;
       background: #0f1720; color: #e8f6f3;
       font: 15px/1.6 ui-sans-serif, system-ui, -apple-system, "Segoe UI", sans-serif }
main { max-width: 34rem; padding: 2.5rem }
img { width: 96px; height: 96px; border-radius: 20px }
h1 { margin: 1.1rem 0 .2rem; font-size: 1.35rem; letter-spacing: -.01em }
p { margin: .5rem 0; color: #9fb3bf }
code { background: #1b2733; color: #d8fff6; padding: .15rem .35rem; border-radius: 4px }
</style>
</head>
<body>
<main>
<img src="/icon.png" width="96" height="96" alt="ptbridge">
<h1>ptbridge</h1>
<p>Packet Tracer bridge, served over MCP.</p>
<p>Endpoint: <code>/mcp</code> &mdash; authorization required.</p>
<p>Files: <code>/files</code>, <code>/files.zip</code>, <code>/files/&lt;name&gt;</code>.</p>
</main>
</body>
</html>
"#;
            let mut headers = cors.clone();
            headers.push(("Content-Type".into(), "text/html; charset=utf-8".into()));
            let _ = respond_bytes(w, 200, headers, HOME.as_bytes(), !head.keep_alive);
            if !head.keep_alive {
                return;
            }
            continue;
        }

        if wants_icon {
            static ICON: LazyLock<Vec<u8>> = LazyLock::new(crate::icon::png);
            static ICO: LazyLock<Vec<u8>> = LazyLock::new(crate::icon::ico);
            let (ctype, bytes) = if route == "/favicon.ico" {
                ("image/x-icon", &*ICO)
            } else {
                ("image/png", &*ICON)
            };
            let mut headers = cors.clone();
            headers.push(("Content-Type".into(), ctype.into()));
            headers.push(("Cache-Control".into(), "public, max-age=86400".into()));
            let _ = respond_bytes(w, 200, headers, bytes, !head.keep_alive);
            if !head.keep_alive {
                return;
            }
            continue;
        }

        if wants_files && head.method == "GET" {
            let _ = serve_files(w, &route, !head.keep_alive);
            if !head.keep_alive {
                return;
            }
            continue;
        }

        if let Some(v) = head.header("mcp-protocol-version") {
            if !v.is_empty() && !SUPPORTED_VERSIONS.contains(&v) {
                // Echoing an unknown version is a negotiation detail, not a
                // reason to refuse the request: the client keeps sending the
                // version it asked for in initialize, and dropping those calls
                // makes the connector look empty.
                eprintln!("mcp: unexpected MCP-Protocol-Version {} (accepted)", v);
            }
        }

        let sid = head.header("mcp-session-id").map(|s| s.to_string());
        let session = match &sid {
            Some(id) => match session_get(id) {
                Some(s) => Some(s),
                None => {
                    let _ = respond_text(w, 404, "unknown session", !head.keep_alive);
                    if !head.keep_alive {
                        return;
                    }
                    continue;
                }
            },
            None => None,
        };

        let keep = match head.method.as_str() {
            "POST" => handle_post(w, &head, cfg, &body),
            "GET" => match session {
                Some(s) => handle_get(w, &head, s),
                None => {
                    let headers = vec![
                        ("Content-Type".to_string(), "text/event-stream".to_string()),
                        ("Cache-Control".to_string(), "no-cache".to_string()),
                        ("Content-Length".to_string(), "0".to_string()),
                    ];
                    let _ = write_head(w, 200, &headers, !head.keep_alive);
                    head.keep_alive
                }
            },
            "DELETE" => {
                match &sid {
                    Some(id) if session_drop(id) => {
                        let _ = respond_json(
                            w,
                            200,
                            &json!({"deleted": true}),
                            vec![],
                            !head.keep_alive,
                        );
                    }
                    _ => {
                        let _ = respond_text(w, 404, "unknown session", !head.keep_alive);
                    }
                }
                head.keep_alive
            }
            _ => {
                let headers = vec![(
                    "Allow".to_string(),
                    "GET, POST, DELETE, OPTIONS".to_string(),
                )];
                let _ = write_head(w, 405, &headers, !head.keep_alive);
                head.keep_alive
            }
        };

        if !keep {
            return;
        }
    }
}

fn finish(w: &mut TcpStream, r: &mut BufReader<TcpStream>) {
    let _ = w.flush();
    let _ = w.shutdown(Shutdown::Write);
    // drain what the peer is still sending so the kernel sends FIN rather than RST
    let _ = r
        .get_ref()
        .set_read_timeout(Some(Duration::from_millis(750)));
    let mut sink = [0u8; 4096];
    loop {
        match r.get_mut().read(&mut sink) {
            Ok(0) => break,
            Ok(_) => {}
            Err(_) => break,
        }
    }
}

/// Where the screenshot tools write. Same folder `shot::default_path` uses.
fn shots_dir() -> std::path::PathBuf {
    let base = std::env::var("LOCALAPPDATA").unwrap_or_else(|_| ".".to_string());
    std::path::PathBuf::from(base)
        .join("ptbridge")
        .join("shots")
}

fn respond_bytes(
    w: &mut TcpStream,
    status: u16,
    mut extra: Vec<(String, String)>,
    body: &[u8],
    close: bool,
) -> std::io::Result<()> {
    extra.push(("Content-Length".into(), body.len().to_string()));
    // a caller that set its own cache policy keeps it - two Cache-Control
    // headers on one response is a protocol violation, not a preference
    if !extra
        .iter()
        .any(|(k, _)| k.eq_ignore_ascii_case("cache-control"))
    {
        extra.push(("Cache-Control".into(), "no-store".into()));
    }
    write_head(w, status, &extra, close)?;
    w.write_all(body)?;
    w.flush()
}

fn content_type(name: &str) -> &'static str {
    let low = name.to_ascii_lowercase();
    if low.ends_with(".png") {
        "image/png"
    } else if low.ends_with(".jpg") || low.ends_with(".jpeg") {
        "image/jpeg"
    } else if low.ends_with(".json") {
        "application/json"
    } else if low.ends_with(".txt") || low.ends_with(".log") {
        "text/plain; charset=utf-8"
    } else if low.ends_with(".pkt") || low.ends_with(".pka") {
        "application/octet-stream"
    } else {
        "application/octet-stream"
    }
}

/// Zip container, stored (no deflate): PNGs are already compressed, so a second
/// pass costs CPU and saves nothing. Every entry carries its CRC32, so `unzip`
/// verifies the payload for the reader - no manual checksum step needed.
fn zip_store(entries: &[(String, Vec<u8>)]) -> Vec<u8> {
    let mut out: Vec<u8> = Vec::new();
    let mut central: Vec<u8> = Vec::new();
    let put16 = |v: &mut Vec<u8>, x: u16| v.extend_from_slice(&x.to_le_bytes());
    let put32 = |v: &mut Vec<u8>, x: u32| v.extend_from_slice(&x.to_le_bytes());
    // 1980-01-01 00:00:00, the zip epoch
    let (ztime, zdate) = (0u16, 0x0021u16);
    let mut count = 0u16;
    for (name, data) in entries {
        let offset = out.len() as u32;
        let crc = crate::shot::crc32(data);
        let nb = name.as_bytes();
        put32(&mut out, 0x0403_4b50);
        put16(&mut out, 20);
        put16(&mut out, 0x0800); // names are UTF-8
        put16(&mut out, 0); // stored
        put16(&mut out, ztime);
        put16(&mut out, zdate);
        put32(&mut out, crc);
        put32(&mut out, data.len() as u32);
        put32(&mut out, data.len() as u32);
        put16(&mut out, nb.len() as u16);
        put16(&mut out, 0);
        out.extend_from_slice(nb);
        out.extend_from_slice(data);

        put32(&mut central, 0x0201_4b50);
        put16(&mut central, 20);
        put16(&mut central, 20);
        put16(&mut central, 0x0800);
        put16(&mut central, 0);
        put16(&mut central, ztime);
        put16(&mut central, zdate);
        put32(&mut central, crc);
        put32(&mut central, data.len() as u32);
        put32(&mut central, data.len() as u32);
        put16(&mut central, nb.len() as u16);
        put16(&mut central, 0); // extra
        put16(&mut central, 0); // comment
        put16(&mut central, 0); // disk
        put16(&mut central, 0); // internal attrs
        put32(&mut central, 0); // external attrs
        put32(&mut central, offset);
        central.extend_from_slice(nb);
        count += 1;
    }
    let cd_offset = out.len() as u32;
    out.extend_from_slice(&central);
    put32(&mut out, 0x0605_4b50);
    put16(&mut out, 0);
    put16(&mut out, 0);
    put16(&mut out, count);
    put16(&mut out, count);
    put32(&mut out, central.len() as u32);
    put32(&mut out, cd_offset);
    put16(&mut out, 0);
    out
}

fn serve_files(w: &mut TcpStream, route: &str, close: bool) -> std::io::Result<()> {
    let dir = shots_dir();
    let _ = std::fs::create_dir_all(&dir);

    if route == "/files" {
        let mut rows: Vec<Value> = Vec::new();
        let mut total = 0u64;
        if let Ok(rd) = std::fs::read_dir(&dir) {
            for e in rd.flatten() {
                let path = e.path();
                if !path.is_file() {
                    continue;
                }
                let Ok(md) = e.metadata() else { continue };
                let name = e.file_name().to_string_lossy().to_string();
                total += md.len();
                rows.push(json!({
                    "name": name,
                    "bytes": md.len(),
                    "modified": md.modified().ok()
                        .and_then(|t| t.duration_since(UNIX_EPOCH).ok())
                        .map(|d| d.as_secs()).unwrap_or(0),
                    "url": format!("/files/{}", name),
                }));
            }
        }
        rows.sort_by(|a, b| {
            b["modified"]
                .as_u64()
                .unwrap_or(0)
                .cmp(&a["modified"].as_u64().unwrap_or(0))
        });
        let body = json!({
            "dir": dir.display().to_string(),
            "count": rows.len(),
            "total_bytes": total,
            "zip": "/files.zip",
            "files": rows,
            "note": "GET /files/<name> returns the raw bytes; /files.zip returns all of them in one stored-zip download. Both need the same Authorization header as /mcp. Nothing here is base64: curl -o file.png <base>/files/<name> is byte-identical to what is on disk.",
        });
        return respond_json(w, 200, &body, vec![], close);
    }

    if route == "/files.zip" {
        let mut entries: Vec<(String, Vec<u8>)> = Vec::new();
        if let Ok(rd) = std::fs::read_dir(&dir) {
            for e in rd.flatten() {
                let path = e.path();
                if !path.is_file() {
                    continue;
                }
                let Ok(data) = std::fs::read(&path) else {
                    continue;
                };
                entries.push((e.file_name().to_string_lossy().to_string(), data));
            }
        }
        entries.sort_by(|a, b| a.0.cmp(&b.0));
        if entries.is_empty() {
            return respond_text(w, 404, "no files to zip yet", close);
        }
        let zip = zip_store(&entries);
        return respond_bytes(
            w,
            200,
            vec![
                ("Content-Type".into(), "application/zip".into()),
                (
                    "Content-Disposition".into(),
                    "attachment; filename=\"ptbridge-shots.zip\"".into(),
                ),
                ("X-File-Count".into(), entries.len().to_string()),
            ],
            &zip,
            close,
        );
    }

    let name = route.trim_start_matches("/files/");
    if name.is_empty()
        || name.contains("..")
        || name.contains('/')
        || name.contains('\\')
        || name.contains(':')
    {
        return respond_text(w, 400, "bad file name", close);
    }
    let path = dir.join(name);
    let Ok(bytes) = std::fs::read(&path) else {
        return respond_text(
            w,
            404,
            &format!(
                "{} is not in {} - GET /files lists what is",
                name,
                dir.display()
            ),
            close,
        );
    };
    let crc = crate::shot::crc32(&bytes);
    respond_bytes(
        w,
        200,
        vec![
            ("Content-Type".into(), content_type(name).into()),
            (
                "Content-Disposition".into(),
                format!("attachment; filename=\"{}\"", name),
            ),
            ("X-CRC32".into(), format!("{:08x}", crc)),
            ("X-Content-Bytes".into(), bytes.len().to_string()),
        ],
        &bytes,
        close,
    )
}

fn handle_connection(stream: TcpStream, cfg: Arc<Config>) {
    let _ = stream.set_read_timeout(Some(IDLE_TIMEOUT));
    let _ = stream.set_write_timeout(Some(Duration::from_secs(30)));
    let _ = stream.set_nodelay(true);

    let mut writer = match stream.try_clone() {
        Ok(s) => s,
        Err(_) => return,
    };
    let mut reader = BufReader::new(stream);

    serve_requests(&mut reader, &mut writer, &cfg);
    finish(&mut writer, &mut reader);
}

// ---------------------------------------------------------------- serve

static ACTIVE: AtomicU64 = AtomicU64::new(0);

struct ActiveGuard;

impl Drop for ActiveGuard {
    fn drop(&mut self) {
        ACTIVE.fetch_sub(1, Ordering::SeqCst);
    }
}

pub(crate) fn config_from_env() -> Result<Config, String> {
    Config::from_env()
}

/// Binds the listener without announcing anything. The launcher reserves the
/// port before it touches Packet Tracer or the tunnel, so an already-running
/// instance is reported here instead of being killed from a process listing.
pub(crate) fn bind(host: &str, port: u16) -> std::io::Result<TcpListener> {
    TcpListener::bind(format!("{}:{}", host, port))
}

pub fn serve(port: u16, host: &str) -> ! {
    let cfg = match Config::from_env() {
        Ok(c) => Arc::new(c),
        Err(e) => {
            eprintln!("mcp-http: {}", e);
            crate::crashlog::exit_with(1, format!("http config rejected: {}", e));
        }
    };
    let listener = match bind(host, port) {
        Ok(l) => l,
        Err(e) => {
            eprintln!("mcp-http: cannot bind {}:{}: {}", host, port, e);
            crate::crashlog::exit_with(1, format!("http bind {}:{} failed: {}", host, port, e));
        }
    };
    serve_on(listener, cfg)
}

pub(crate) fn serve_on(listener: TcpListener, cfg: Arc<Config>) -> ! {
    let addr = listener
        .local_addr()
        .map(|a| a.to_string())
        .unwrap_or_else(|_| "127.0.0.1:?".to_string());

    std::thread::spawn(|| loop {
        std::thread::sleep(Duration::from_secs(60));
        reap_sessions();
    });

    eprintln!("mcp-http listening on http://{}/mcp", addr);
    crate::crashlog::note(format!("http listening on http://{}/mcp", addr));
    eprintln!("child              in-process (no stdio bridge)");
    eprintln!("auth               Authorization: Bearer <token>  |  /<token>/mcp");
    eprintln!(
        "response mode      {}",
        match cfg.response_mode {
            Mode::Auto => "auto",
            Mode::Json => "json",
            Mode::Sse => "sse",
        }
    );
    eprintln!("protocol versions  {}", SUPPORTED_VERSIONS.join(", "));
    eprintln!(
        "origin check       {}",
        if cfg.origins.is_empty() {
            "off (bearer token is the gate)".to_string()
        } else {
            format!(
                "enforced: {} (requests without Origin are allowed)",
                cfg.origins.join(", ")
            )
        }
    );

    for incoming in listener.incoming() {
        let stream = match incoming {
            Ok(s) => s,
            Err(_) => continue,
        };
        if ACTIVE.load(Ordering::SeqCst) >= MAX_WORKERS {
            let mut s = stream;
            let _ = respond_text(&mut s, 503, "too many concurrent requests", true);
            continue;
        }
        ACTIVE.fetch_add(1, Ordering::SeqCst);
        let cfg = cfg.clone();
        std::thread::spawn(move || {
            let _guard = ActiveGuard;
            handle_connection(stream, cfg);
        });
    }

    crate::crashlog::exit_with(0, "http accept loop ended");
}
