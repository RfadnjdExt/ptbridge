// language: Rust, file: ptmcp/src/oauth.rs, target: Windows 11, MSVC
// Minimal OAuth 2.1 authorization server so an MCP client can register itself
// and obtain a bearer token. Claude Web will not send a hand-typed header, but
// it does complete this flow, which keeps the public URL free of secrets.

use std::collections::HashMap;
use std::sync::{LazyLock, Mutex};
use std::time::{SystemTime, UNIX_EPOCH};

use serde_json::{json, Value};

const ACCESS_TTL: u64 = 3600;
const REFRESH_TTL: u64 = 60 * 60 * 24 * 30;
const CODE_TTL: u64 = 300;

pub(crate) struct Reply {
    pub status: u16,
    pub content_type: String,
    pub extra: Vec<(String, String)>,
    pub body: String,
}

impl Reply {
    fn json(status: u16, body: Value) -> Reply {
        Reply {
            status,
            content_type: "application/json".into(),
            extra: vec![("Cache-Control".into(), "no-store".into())],
            body: body.to_string(),
        }
    }
    fn redirect(location: String) -> Reply {
        Reply {
            status: 302,
            content_type: "text/plain; charset=utf-8".into(),
            extra: vec![("Location".into(), location)],
            body: String::new(),
        }
    }
    fn oauth_error(status: u16, code: &str, description: &str) -> Reply {
        Reply::json(
            status,
            json!({"error": code, "error_description": description}),
        )
    }
}

// ---------------------------------------------------------------- store

struct Client {
    id: String,
    uris: Vec<String>,
    name: String,
}

struct Access {
    token: String,
    expires: u64,
    client: String,
}

struct Refresh {
    token: String,
    expires: u64,
    client: String,
}

struct Code {
    code: String,
    client: String,
    redirect: String,
    challenge: Option<String>,
    expires: u64,
}

#[derive(Default)]
struct Store {
    clients: Vec<Client>,
    access: Vec<Access>,
    refresh: Vec<Refresh>,
    codes: Vec<Code>,
}

fn now() -> u64 {
    SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .map(|d| d.as_secs())
        .unwrap_or(0)
}

fn store_path() -> std::path::PathBuf {
    let base = std::env::var("LOCALAPPDATA").unwrap_or_else(|_| ".".into());
    std::path::PathBuf::from(base)
        .join("ptbridge")
        .join("oauth.json")
}

fn load() -> Store {
    let mut s = Store::default();
    let Ok(text) = std::fs::read_to_string(store_path()) else {
        return s;
    };
    let Ok(v) = serde_json::from_str::<Value>(&text) else {
        return s;
    };
    let t = now();
    for c in arr(&v, "clients") {
        let id = str_of(c, "client_id");
        if id.is_empty() {
            continue;
        }
        s.clients.push(Client {
            id,
            uris: c
                .get("redirect_uris")
                .and_then(|u| u.as_array())
                .map(|u| {
                    u.iter()
                        .filter_map(|x| x.as_str().map(|s| s.to_string()))
                        .collect()
                })
                .unwrap_or_default(),
            name: str_of(c, "client_name"),
        });
    }
    for a in arr(&v, "access") {
        let token = str_of(a, "token");
        let expires = a.get("expires").and_then(|e| e.as_u64()).unwrap_or(0);
        if token.is_empty() || expires <= t {
            continue;
        }
        s.access.push(Access {
            token,
            expires,
            client: str_of(a, "client"),
        });
    }
    for r in arr(&v, "refresh") {
        let token = str_of(r, "token");
        let expires = r.get("expires").and_then(|e| e.as_u64()).unwrap_or(0);
        if token.is_empty() || expires <= t {
            continue;
        }
        s.refresh.push(Refresh {
            token,
            expires,
            client: str_of(r, "client"),
        });
    }
    s
}

fn arr<'a>(v: &'a Value, key: &str) -> &'a [Value] {
    v.get(key)
        .and_then(|a| a.as_array())
        .map(|a| a.as_slice())
        .unwrap_or(&[])
}

fn str_of(v: &Value, key: &str) -> String {
    v.get(key)
        .and_then(|x| x.as_str())
        .unwrap_or("")
        .to_string()
}

fn persist(s: &Store) {
    let clients: Vec<Value> = s
        .clients
        .iter()
        .map(|c| json!({"client_id": c.id, "redirect_uris": c.uris, "client_name": c.name}))
        .collect();
    let access: Vec<Value> = s
        .access
        .iter()
        .map(|a| json!({"token": a.token, "expires": a.expires, "client": a.client}))
        .collect();
    let refresh: Vec<Value> = s
        .refresh
        .iter()
        .map(|r| json!({"token": r.token, "expires": r.expires, "client": r.client}))
        .collect();
    let doc = json!({"clients": clients, "access": access, "refresh": refresh});
    let path = store_path();
    if let Some(dir) = path.parent() {
        let _ = std::fs::create_dir_all(dir);
    }
    let _ = std::fs::write(path, doc.to_string());
}

static STORE: LazyLock<Mutex<Store>> = LazyLock::new(|| Mutex::new(load()));

fn lock() -> std::sync::MutexGuard<'static, Store> {
    STORE.lock().unwrap_or_else(|e| e.into_inner())
}

pub(crate) fn access_valid(token: &str) -> bool {
    if token.is_empty() {
        return false;
    }
    let mut s = lock();
    let t = now();
    let hit = s.access.iter().any(|a| a.token == token && a.expires > t);
    if !hit {
        return false;
    }
    let before = s.access.len();
    s.access.retain(|a| a.expires > t);
    if s.access.len() != before {
        persist(&s);
    }
    true
}

// ---------------------------------------------------------------- crypto

const K: [u32; 64] = [
    0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
    0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
    0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
    0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
    0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
    0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
    0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
    0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
];

fn sha256(data: &[u8]) -> [u8; 32] {
    let mut h: [u32; 8] = [
        0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a, 0x510e527f, 0x9b05688c, 0x1f83d9ab,
        0x5be0cd19,
    ];
    let mut msg = data.to_vec();
    let bits = (data.len() as u64) * 8;
    msg.push(0x80);
    while msg.len() % 64 != 56 {
        msg.push(0);
    }
    msg.extend_from_slice(&bits.to_be_bytes());

    for chunk in msg.chunks(64) {
        let mut w = [0u32; 64];
        for i in 0..16 {
            w[i] = u32::from_be_bytes([
                chunk[i * 4],
                chunk[i * 4 + 1],
                chunk[i * 4 + 2],
                chunk[i * 4 + 3],
            ]);
        }
        for i in 16..64 {
            let s0 = w[i - 15].rotate_right(7) ^ w[i - 15].rotate_right(18) ^ (w[i - 15] >> 3);
            let s1 = w[i - 2].rotate_right(17) ^ w[i - 2].rotate_right(19) ^ (w[i - 2] >> 10);
            w[i] = w[i - 16]
                .wrapping_add(s0)
                .wrapping_add(w[i - 7])
                .wrapping_add(s1);
        }
        let (mut a, mut b, mut c, mut d, mut e, mut f, mut g, mut hh) =
            (h[0], h[1], h[2], h[3], h[4], h[5], h[6], h[7]);
        for i in 0..64 {
            let s1 = e.rotate_right(6) ^ e.rotate_right(11) ^ e.rotate_right(25);
            let ch = (e & f) ^ ((!e) & g);
            let t1 = hh
                .wrapping_add(s1)
                .wrapping_add(ch)
                .wrapping_add(K[i])
                .wrapping_add(w[i]);
            let s0 = a.rotate_right(2) ^ a.rotate_right(13) ^ a.rotate_right(22);
            let maj = (a & b) ^ (a & c) ^ (b & c);
            let t2 = s0.wrapping_add(maj);
            hh = g;
            g = f;
            f = e;
            e = d.wrapping_add(t1);
            d = c;
            c = b;
            b = a;
            a = t1.wrapping_add(t2);
        }
        h[0] = h[0].wrapping_add(a);
        h[1] = h[1].wrapping_add(b);
        h[2] = h[2].wrapping_add(c);
        h[3] = h[3].wrapping_add(d);
        h[4] = h[4].wrapping_add(e);
        h[5] = h[5].wrapping_add(f);
        h[6] = h[6].wrapping_add(g);
        h[7] = h[7].wrapping_add(hh);
    }

    let mut out = [0u8; 32];
    for (i, v) in h.iter().enumerate() {
        out[i * 4..i * 4 + 4].copy_from_slice(&v.to_be_bytes());
    }
    out
}

const B64: &[u8; 64] = b"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_";

fn b64url(bytes: &[u8]) -> String {
    let mut out = String::new();
    for c in bytes.chunks(3) {
        let b = [c[0], *c.get(1).unwrap_or(&0), *c.get(2).unwrap_or(&0)];
        let n = ((b[0] as u32) << 16) | ((b[1] as u32) << 8) | b[2] as u32;
        out.push(B64[(n >> 18) as usize & 63] as char);
        out.push(B64[(n >> 12) as usize & 63] as char);
        if c.len() > 1 {
            out.push(B64[(n >> 6) as usize & 63] as char);
        }
        if c.len() > 2 {
            out.push(B64[n as usize & 63] as char);
        }
    }
    out
}

fn ct_eq(a: &str, b: &str) -> bool {
    let (a, b) = (a.as_bytes(), b.as_bytes());
    if a.len() != b.len() {
        let mut acc = 0u8;
        for x in b {
            acc |= *x;
        }
        std::hint::black_box(acc);
        return false;
    }
    let mut diff = 0u8;
    for i in 0..b.len() {
        diff |= a[i] ^ b[i];
    }
    diff == 0
}

fn rand_bytes(n: usize) -> Vec<u8> {
    let mut buf = vec![0u8; n];
    #[cfg(windows)]
    {
        use windows_sys::Win32::Security::Cryptography::{
            BCryptGenRandom, BCRYPT_USE_SYSTEM_PREFERRED_RNG,
        };
        let ok = unsafe {
            BCryptGenRandom(
                std::ptr::null_mut(),
                buf.as_mut_ptr(),
                buf.len() as u32,
                BCRYPT_USE_SYSTEM_PREFERRED_RNG,
            )
        } == 0;
        if ok {
            return buf;
        }
    }
    #[cfg(not(windows))]
    {
        use std::collections::hash_map::RandomState;
        use std::hash::{BuildHasher, Hasher};
        for (i, slot) in buf.iter_mut().enumerate() {
            let mut h = RandomState::new().build_hasher();
            h.write_usize(i);
            h.write_u128(now() as u128);
            *slot = h.finish() as u8;
        }
    }
    buf
}

fn rand_hex(n: usize) -> String {
    rand_bytes(n).iter().map(|b| format!("{:02x}", b)).collect()
}

// ---------------------------------------------------------------- form/query

fn urldecode(s: &str) -> String {
    let b = s.as_bytes();
    let mut out = Vec::with_capacity(b.len());
    let mut i = 0;
    while i < b.len() {
        match b[i] {
            b'+' => {
                out.push(b' ');
                i += 1;
            }
            b'%' if i + 2 < b.len() => {
                let hex = std::str::from_utf8(&b[i + 1..i + 3]).unwrap_or("");
                match u8::from_str_radix(hex, 16) {
                    Ok(v) => {
                        out.push(v);
                        i += 3;
                    }
                    Err(_) => {
                        out.push(b[i]);
                        i += 1;
                    }
                }
            }
            c => {
                out.push(c);
                i += 1;
            }
        }
    }
    String::from_utf8_lossy(&out).to_string()
}

fn urlencode(s: &str) -> String {
    let mut out = String::new();
    for b in s.as_bytes() {
        match b {
            b'A'..=b'Z' | b'a'..=b'z' | b'0'..=b'9' | b'-' | b'.' | b'_' | b'~' | b':' | b'/' => {
                out.push(*b as char)
            }
            _ => out.push_str(&format!("%{:02X}", b)),
        }
    }
    out
}

fn parse_pairs(s: &str) -> HashMap<String, String> {
    let mut map = HashMap::new();
    for part in s.split('&') {
        if part.is_empty() {
            continue;
        }
        let (k, v) = part.split_once('=').unwrap_or((part, ""));
        map.insert(urldecode(k), urldecode(v));
    }
    map
}

fn html_escape(s: &str) -> String {
    s.replace('&', "&amp;")
        .replace('<', "&lt;")
        .replace('>', "&gt;")
        .replace('"', "&quot;")
        .replace('\'', "&#39;")
}

// ---------------------------------------------------------------- endpoints

pub(crate) fn is_endpoint(path: &str) -> bool {
    matches!(
        path,
        "/register"
            | "/authorize"
            | "/token"
            | "/.well-known/oauth-protected-resource"
            | "/.well-known/oauth-protected-resource/mcp"
            | "/.well-known/oauth-authorization-server"
            | "/.well-known/oauth-authorization-server/mcp"
            | "/.well-known/openid-configuration"
    )
}

pub(crate) fn challenge(base: &str) -> Reply {
    Reply {
        status: 401,
        content_type: "text/plain; charset=utf-8".into(),
        extra: vec![
            (
                "WWW-Authenticate".into(),
                format!(
                    "Bearer resource_metadata=\"{}/.well-known/oauth-protected-resource/mcp\"",
                    base
                ),
            ),
            ("Cache-Control".into(), "no-store".into()),
        ],
        body: "authorization required\n".into(),
    }
}

fn protected_resource(base: &str, scoped: bool) -> Reply {
    let resource = if scoped {
        format!("{}/mcp", base)
    } else {
        base.to_string()
    };
    Reply::json(
        200,
        json!({
            "resource": resource,
            "authorization_servers": [base],
            "bearer_methods_supported": ["header"],
            "resource_documentation": format!("{}/", base),
            "scopes_supported": ["mcp"]
        }),
    )
}

fn auth_server(base: &str) -> Reply {
    Reply::json(
        200,
        json!({
            "issuer": base,
            "authorization_endpoint": format!("{}/authorize", base),
            "token_endpoint": format!("{}/token", base),
            "registration_endpoint": format!("{}/register", base),
            "response_types_supported": ["code"],
            "grant_types_supported": ["authorization_code", "refresh_token"],
            "response_modes_supported": ["query"],
            "token_endpoint_auth_methods_supported": ["none"],
            "code_challenge_methods_supported": ["S256"],
            "client_id_metadata_document_supported": true,
            "scopes_supported": ["mcp"],
            "service_documentation": format!("{}/", base)
        }),
    )
}

fn register(base: &str, body: &[u8]) -> Reply {
    let doc: Value = match serde_json::from_slice(body) {
        Ok(v) => v,
        Err(_) => return Reply::oauth_error(400, "invalid_client_metadata", "body is not JSON"),
    };
    let uris: Vec<String> = doc
        .get("redirect_uris")
        .and_then(|u| u.as_array())
        .map(|u| {
            u.iter()
                .filter_map(|x| x.as_str().map(|s| s.to_string()))
                .collect()
        })
        .unwrap_or_default();
    if uris.is_empty() {
        return Reply::oauth_error(400, "invalid_redirect_uri", "redirect_uris is required");
    }
    let name = str_of(&doc, "client_name");
    let id = rand_hex(16);
    {
        let mut s = lock();
        s.clients.push(Client {
            id: id.clone(),
            uris: uris.clone(),
            name: if name.is_empty() {
                "MCP client".into()
            } else {
                name.clone()
            },
        });
        persist(&s);
    }
    eprintln!("oauth: registered client {} {} {:?}", id, name, uris);
    let _ = base;
    Reply::json(
        201,
        json!({
            "client_id": id,
            "client_id_issued_at": now(),
            "client_name": if name.is_empty() { "MCP client".to_string() } else { name },
            "redirect_uris": uris,
            "grant_types": ["authorization_code", "refresh_token"],
            "response_types": ["code"],
            "token_endpoint_auth_method": "none"
        }),
    )
}

fn client_lookup(id: &str) -> Option<(Vec<String>, String)> {
    let s = lock();
    s.clients
        .iter()
        .find(|c| c.id == id)
        .map(|c| (c.uris.clone(), c.name.clone()))
}

// ---------------------------------------------------------------- client identity (CIMD)

const CIMD_TTL: u64 = 600;

static CIMD: LazyLock<Mutex<HashMap<String, (u64, Vec<String>, String)>>> =
    LazyLock::new(|| Mutex::new(HashMap::new()));

struct Identity {
    uris: Vec<String>,
    name: String,
    note: String,
}

fn host_of(url: &str) -> Option<String> {
    let rest = url.split_once("://")?.1;
    let host = rest.split(['/', '?', '#']).next()?.split(':').next()?;
    let host = host.to_lowercase();
    if host.is_empty() {
        None
    } else {
        Some(host)
    }
}

fn known_claude_host(host: &str) -> bool {
    matches!(host, "claude.ai" | "claude.com" | "anthropic.com")
        || host.ends_with(".claude.ai")
        || host.ends_with(".claude.com")
        || host.ends_with(".anthropic.com")
}

fn parse_cimd(v: &Value) -> Option<(Vec<String>, String)> {
    let doc = v.get("client_metadata").unwrap_or(v);
    let uris: Vec<String> = doc
        .get("redirect_uris")?
        .as_array()?
        .iter()
        .filter_map(|x| x.as_str().map(|s| s.to_string()))
        .collect();
    if uris.is_empty() {
        return None;
    }
    let mut name = str_of(doc, "client_name");
    if name.is_empty() {
        name = doc
            .get("client_uri")
            .and_then(|c| c.as_str())
            .unwrap_or("MCP client")
            .to_string();
    }
    Some((uris, name))
}

fn fetch_cimd(url: &str) -> Option<(Vec<String>, String)> {
    let t = now();
    {
        let cache = CIMD.lock().unwrap_or_else(|e| e.into_inner());
        if let Some((at, uris, name)) = cache.get(url) {
            if t.saturating_sub(*at) < CIMD_TTL {
                return Some((uris.clone(), name.clone()));
            }
        }
    }
    let out = std::process::Command::new("curl.exe")
        .arg("-sS")
        .arg("--max-time")
        .arg("8")
        .arg("-H")
        .arg("Accept: application/json")
        .arg(url)
        .output()
        .ok()?;
    if !out.status.success() {
        eprintln!(
            "oauth: CIMD fetch failed {} {}",
            url,
            String::from_utf8_lossy(&out.stderr).trim()
        );
        return None;
    }
    let v: Value = match serde_json::from_slice(&out.stdout) {
        Ok(v) => v,
        Err(e) => {
            eprintln!("oauth: CIMD not json {} {}", url, e);
            return None;
        }
    };
    let (uris, name) = parse_cimd(&v)?;
    eprintln!("oauth: CIMD {} name={} uris={:?}", url, name, uris);
    let mut cache = CIMD.lock().unwrap_or_else(|e| e.into_inner());
    cache.insert(url.to_string(), (t, uris.clone(), name.clone()));
    Some((uris, name))
}

fn identify(id: &str) -> Option<Identity> {
    if id.starts_with("https://") {
        let host = host_of(id).unwrap_or_default();
        if let Some((uris, name)) = fetch_cimd(id) {
            return Some(Identity {
                uris,
                name,
                note: format!("Client identity read from {}", id),
            });
        }
        if known_claude_host(&host) {
            eprintln!("oauth: CIMD unreadable, trusting known host {}", host);
            return Some(Identity {
                uris: Vec::new(),
                name: "Claude".into(),
                note: format!(
                    "Client identity URL {} could not be read from this machine, so {} is trusted by host only.",
                    id, host
                ),
            });
        }
        return None;
    }
    client_lookup(id).map(|(uris, name)| Identity {
        uris,
        name,
        note: String::new(),
    })
}

fn redirect_ok(id: &str, uris: &[String], redirect: &str) -> bool {
    if !id.starts_with("https://") {
        return uris.iter().any(|u| u == redirect);
    }
    let (Some(a), Some(b)) = (host_of(id), host_of(redirect)) else {
        return false;
    };
    if known_claude_host(&a) && known_claude_host(&b) {
        return true;
    }
    uris.iter().any(|u| u == redirect) && a == b
}

fn page(title: &str, body: &str, status: u16) -> Reply {
    let html = format!(
        "<!doctype html><html lang=\"en\"><head><meta charset=\"utf-8\">\
<meta name=\"viewport\" content=\"width=device-width,initial-scale=1\">\
<title>{title}</title><style>\
:root{{color-scheme:dark}}\
body{{margin:0;min-height:100vh;display:flex;align-items:center;justify-content:center;\
background:#1f1e1c;color:#e8e6e1;font:15px/1.5 ui-sans-serif,system-ui,-apple-system,Segoe UI,Roboto,sans-serif}}\
.card{{width:min(92vw,26rem);background:#262523;border:1px solid #3a3835;border-radius:.9rem;padding:1.6rem}}\
h1{{margin:0 0 .3rem;font-size:1.1rem;font-weight:600}}\
p{{margin:.4rem 0 1rem;color:#b3afa8;font-size:.88rem}}\
code{{background:#1a1918;border:1px solid #33312f;border-radius:.35rem;padding:.1rem .35rem;font-size:.82rem;color:#d9d5cd}}\
label{{display:block;margin:1rem 0 .35rem;font-size:.8rem;color:#b3afa8}}\
input[type=password]{{width:100%;box-sizing:border-box;padding:.6rem .7rem;border-radius:.5rem;\
border:1px solid #3f3d39;background:#1a1918;color:#e8e6e1;font:13px ui-monospace,SFMono-Regular,Consolas,monospace}}\
button{{margin-top:1.1rem;width:100%;padding:.65rem;border-radius:.5rem;border:0;background:#d97757;\
color:#1a1918;font-weight:600;font-size:.9rem;cursor:pointer}}\
button:hover{{background:#e5866a}}\
.err{{margin-top:.9rem;padding:.6rem .7rem;border-radius:.5rem;background:#3a2320;border:1px solid #5b2f28;color:#f0c2b8;font-size:.82rem}}\
</style></head><body><div class=\"card\">{body}</div></body></html>"
    );
    Reply {
        status,
        content_type: "text/html; charset=utf-8".into(),
        extra: vec![
            ("Cache-Control".into(), "no-store".into()),
            ("X-Frame-Options".into(), "DENY".into()),
        ],
        body: html,
    }
}

fn authorize_page(q: &HashMap<String, String>, name: &str, note: &str, err: Option<&str>) -> Reply {
    let fields = [
        "response_type",
        "client_id",
        "redirect_uri",
        "state",
        "code_challenge",
        "code_challenge_method",
        "scope",
    ];
    let hidden = fields
        .iter()
        .map(|field| {
            format!(
                "<input type=\"hidden\" name=\"{}\" value=\"{}\">",
                field,
                html_escape(q.get(*field).map(|s| s.as_str()).unwrap_or(""))
            )
        })
        .collect::<String>();
    let action = format!(
        "/authorize?{}",
        fields
            .iter()
            .filter_map(|f| q.get(*f).filter(|v| !v.is_empty()).map(|v| format!(
                "{}={}",
                f,
                urlencode(v)
            )))
            .collect::<Vec<_>>()
            .join("&")
    );

    let target = q.get("redirect_uri").cloned().unwrap_or_default();
    let box_err = err
        .map(|e| format!("<div class=\"err\">{}</div>", html_escape(e)))
        .unwrap_or_default();
    let box_note = if note.is_empty() {
        String::new()
    } else {
        format!(
            "<p style=\"margin:.2rem 0 .8rem;font-size:.78rem;color:#8f8b84\">{}</p>",
            html_escape(note)
        )
    };
    let body = format!(
        "<h1>Authorize {name}</h1>\
<p>An MCP client wants to control Packet Tracer on this machine. \
It will be sent back to <code>{target}</code>.</p>\
{box_note}\
{box_err}\
<form method=\"post\" action=\"{action}\">{hidden}\
<label for=\"t\">ptbridge token</label>\
<input id=\"t\" name=\"token\" type=\"password\" autocomplete=\"off\" autofocus required \
placeholder=\"paste the token printed by ptmcp --up\">\
<button type=\"submit\">Authorize</button></form>\
<p style=\"margin:.9rem 0 0;font-size:.78rem;color:#8f8b84\">\
The token sits in <code>%LOCALAPPDATA%\\ptbridge\\proxy.token</code>, and in the banner printed by <code>ptmcp --up</code>.</p>"
    );
    page(
        "Authorize ptbridge",
        &body,
        if err.is_some() { 401 } else { 200 },
    )
}

fn authorize_get(q: &HashMap<String, String>) -> Reply {
    let client = q.get("client_id").cloned().unwrap_or_default();
    let redirect = q.get("redirect_uri").cloned().unwrap_or_default();
    if client.is_empty() || redirect.is_empty() {
        return page(
            "Authorize ptbridge",
            "<h1>ptbridge authorization endpoint</h1>\
<p>This page only answers a full request from an MCP client. \
Start the connector from Claude and keep the URL it opens - reloading or trimming the query string breaks it.</p>",
            400,
        );
    }
    let Some(id) = identify(&client) else {
        return page(
            "Authorize ptbridge",
            "<h1>Unknown client</h1><p>This client was never registered here, and its identity URL could not be read. Start the connector again, or pick \"Register automatically\".</p>",
            400,
        );
    };
    if !redirect_ok(&client, &id.uris, &redirect) {
        return page(
            "Authorize ptbridge",
            &format!(
                "<h1>Redirect not allowed</h1><p><code>{}</code> is not declared for this client.</p>",
                html_escape(&redirect)
            ),
            400,
        );
    }
    if q.get("response_type").map(|s| s.as_str()) != Some("code") {
        return page(
            "Authorize ptbridge",
            "<h1>Unsupported request</h1><p>Only response_type=code is served.</p>",
            400,
        );
    }
    eprintln!("oauth: authorize client={} redirect={}", client, redirect);
    authorize_page(q, &id.name, &id.note, None)
}

fn authorize_post(master: &str, q: &HashMap<String, String>, body: &str) -> Reply {
    let form = parse_pairs(body);
    let given = form.get("token").cloned().unwrap_or_default();
    let client = q.get("client_id").cloned().unwrap_or_default();
    let redirect = q.get("redirect_uri").cloned().unwrap_or_default();
    let Some(id) = identify(&client) else {
        return page(
            "Authorize ptbridge",
            "<h1>Unknown client</h1><p>This client was never registered here, and its identity URL could not be read.</p>",
            400,
        );
    };
    if !redirect_ok(&client, &id.uris, &redirect) {
        return page(
            "Authorize ptbridge",
            "<h1>Redirect not allowed</h1><p>That redirect_uri is not declared for this client.</p>",
            400,
        );
    }
    if !ct_eq(&given, master) {
        eprintln!("oauth: wrong token on consent page for client {}", client);
        return authorize_page(
            q,
            &id.name,
            &id.note,
            Some("Wrong token. Nothing was authorized."),
        );
    }

    let code = rand_hex(24);
    {
        let mut s = lock();
        s.codes.retain(|c| c.expires > now());
        s.codes.push(Code {
            code: code.clone(),
            client: client.clone(),
            redirect: redirect.clone(),
            challenge: q.get("code_challenge").cloned().filter(|c| !c.is_empty()),
            expires: now() + CODE_TTL,
        });
    }
    eprintln!("oauth: code issued for client {}", client);

    let sep = if redirect.contains('?') { '&' } else { '?' };
    let mut target = format!("{}{}code={}", redirect, sep, urlencode(&code));
    if let Some(state) = q.get("state") {
        if !state.is_empty() {
            target.push_str(&format!("&state={}", urlencode(state)));
        }
    }
    Reply::redirect(target)
}

fn form_reply(token: &str, refresh: Option<String>, scope: Option<String>) -> Reply {
    let mut doc = json!({
        "access_token": token,
        "token_type": "Bearer",
        "expires_in": ACCESS_TTL
    });
    if let Some(r) = refresh {
        doc["refresh_token"] = json!(r);
    }
    if let Some(s) = scope {
        doc["scope"] = json!(s);
    }
    Reply::json(200, doc)
}

fn token(master: &str, body: &str) -> Reply {
    let form = parse_pairs(body);
    let grant = form.get("grant_type").cloned().unwrap_or_default();
    let client = form.get("client_id").cloned().unwrap_or_default();
    let t = now();

    match grant.as_str() {
        "authorization_code" => {
            let code_val = form.get("code").cloned().unwrap_or_default();
            let redirect = form.get("redirect_uri").cloned().unwrap_or_default();
            let verifier = form.get("code_verifier").cloned().unwrap_or_default();

            let entry = {
                let mut s = lock();
                let idx = s
                    .codes
                    .iter()
                    .position(|c| c.code == code_val && c.expires > t);
                idx.map(|i| s.codes.remove(i))
            };
            let Some(c) = entry else {
                return Reply::oauth_error(400, "invalid_grant", "unknown or expired code");
            };
            if !client.is_empty() && c.client != client {
                return Reply::oauth_error(400, "invalid_grant", "client mismatch");
            }
            if !redirect.is_empty() && c.redirect != redirect {
                return Reply::oauth_error(400, "invalid_grant", "redirect_uri mismatch");
            }
            if let Some(challenge) = &c.challenge {
                if verifier.is_empty() {
                    return Reply::oauth_error(400, "invalid_grant", "code_verifier required");
                }
                let computed = b64url(&sha256(verifier.as_bytes()));
                if !ct_eq(&computed, challenge) {
                    return Reply::oauth_error(400, "invalid_grant", "code_verifier mismatch");
                }
            }

            let access = if ct_eq(&client, master) {
                master.to_string()
            } else {
                rand_hex(32)
            };
            let refresh_token = rand_hex(32);
            {
                let mut s = lock();
                s.access.retain(|a| a.expires > t);
                s.refresh.retain(|r| r.expires > t);
                s.access.push(Access {
                    token: access.clone(),
                    expires: t + ACCESS_TTL,
                    client: c.client.clone(),
                });
                s.refresh.push(Refresh {
                    token: refresh_token.clone(),
                    expires: t + REFRESH_TTL,
                    client: c.client.clone(),
                });
                persist(&s);
            }
            eprintln!("oauth: access token issued for client {}", c.client);
            form_reply(&access, Some(refresh_token), form.get("scope").cloned())
        }
        "refresh_token" => {
            let presented = form.get("refresh_token").cloned().unwrap_or_default();
            let found = {
                let mut s = lock();
                let idx = s
                    .refresh
                    .iter()
                    .position(|r| r.token == presented && r.expires > t);
                idx.map(|i| s.refresh.remove(i))
            };
            let Some(old) = found else {
                return Reply::oauth_error(400, "invalid_grant", "unknown refresh token");
            };
            let access = rand_hex(32);
            let rotated = rand_hex(32);
            {
                let mut s = lock();
                s.access.push(Access {
                    token: access.clone(),
                    expires: t + ACCESS_TTL,
                    client: old.client.clone(),
                });
                s.refresh.push(Refresh {
                    token: rotated.clone(),
                    expires: t + REFRESH_TTL,
                    client: old.client.clone(),
                });
                persist(&s);
            }
            form_reply(&access, Some(rotated), None)
        }
        "" => Reply::oauth_error(400, "invalid_request", "grant_type is required"),
        other => Reply::oauth_error(
            400,
            "unsupported_grant_type",
            &format!("{} is not served here", other),
        ),
    }
}

pub(crate) fn handle(
    path: &str,
    query: &str,
    method: &str,
    body: &[u8],
    base: &str,
    master: &str,
) -> Option<Reply> {
    let q = parse_pairs(query);
    let text = String::from_utf8_lossy(body).to_string();

    Some(match path {
        "/.well-known/oauth-protected-resource" => protected_resource(base, false),
        "/.well-known/oauth-protected-resource/mcp" => protected_resource(base, true),
        "/.well-known/oauth-authorization-server"
        | "/.well-known/oauth-authorization-server/mcp"
        | "/.well-known/openid-configuration" => auth_server(base),
        "/register" => match method {
            "POST" => register(base, body),
            _ => Reply::oauth_error(405, "invalid_request", "POST only"),
        },
        "/authorize" => {
            eprintln!("oauth: {} /authorize query={} bytes", method, query.len());
            match method {
                "GET" => authorize_get(&q),
                "POST" => authorize_post(master, &q, &text),
                _ => Reply::oauth_error(405, "invalid_request", "GET or POST only"),
            }
        }
        "/token" => match method {
            "POST" => token(master, &text),
            _ => Reply::oauth_error(405, "invalid_request", "POST only"),
        },
        _ => return None,
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    fn hex(b: &[u8]) -> String {
        b.iter().map(|x| format!("{:02x}", x)).collect()
    }

    #[test]
    fn sha256_matches_known_vectors() {
        assert_eq!(
            hex(&sha256(b"")),
            "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"
        );
        assert_eq!(
            hex(&sha256(b"abc")),
            "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"
        );
        assert_eq!(
            hex(&sha256(b"The quick brown fox jumps over the lazy dog")),
            "d7a8fbb307d7809469ca9abcb0082e4f8d5651e46d3cdb762d02d0bf37c9e592"
        );
    }

    #[test]
    fn base64url_has_no_padding() {
        assert_eq!(b64url(b""), "");
        assert_eq!(b64url(b"f"), "Zg");
        assert_eq!(b64url(b"fo"), "Zm8");
        assert_eq!(b64url(b"foo"), "Zm9v");
        assert_eq!(b64url(&[0xfb, 0xff]), "-_8");
    }

    #[test]
    fn pkce_s256_vector() {
        let verifier = "dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk";
        assert_eq!(
            b64url(&sha256(verifier.as_bytes())),
            "E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM"
        );
    }

    #[test]
    fn form_parsing_decodes() {
        let m = parse_pairs("a=1&b=hello+world&c=%2Ftmp%2Fx&d");
        assert_eq!(m.get("a").map(|s| s.as_str()), Some("1"));
        assert_eq!(m.get("b").map(|s| s.as_str()), Some("hello world"));
        assert_eq!(m.get("c").map(|s| s.as_str()), Some("/tmp/x"));
        assert_eq!(m.get("d").map(|s| s.as_str()), Some(""));
    }

    #[test]
    fn html_is_escaped() {
        assert_eq!(
            html_escape("<b>\"x\"</b>"),
            "&lt;b&gt;&quot;x&quot;&lt;/b&gt;"
        );
    }

    #[test]
    fn challenge_points_at_metadata() {
        let r = challenge("https://example.test");
        assert_eq!(r.status, 401);
        assert!(r
            .extra
            .iter()
            .any(|(k, v)| k == "WWW-Authenticate" && v.contains("resource_metadata")));
    }

    #[test]
    fn host_extraction() {
        assert_eq!(
            host_of("https://claude.ai/cb").as_deref(),
            Some("claude.ai")
        );
        assert_eq!(
            host_of("https://Claude.AI:443/x?y=1").as_deref(),
            Some("claude.ai")
        );
        assert_eq!(host_of("nope").is_none(), true);
    }

    #[test]
    fn cimd_document_is_parsed() {
        let v: Value = serde_json::from_str(
            r#"{"client_id":"https://claude.ai/meta","client_name":"Claude",
                "redirect_uris":["https://claude.ai/api/mcp/auth_callback"]}"#,
        )
        .unwrap();
        let (uris, name) = parse_cimd(&v).unwrap();
        assert_eq!(name, "Claude");
        assert_eq!(uris, vec!["https://claude.ai/api/mcp/auth_callback"]);
    }

    #[test]
    fn cimd_document_wrapped_is_parsed() {
        let v: Value = serde_json::from_str(
            r#"{"client_metadata":{"client_uri":"https://claude.ai",
                "redirect_uris":["https://claude.ai/cb"]}}"#,
        )
        .unwrap();
        let (uris, name) = parse_cimd(&v).unwrap();
        assert_eq!(name, "https://claude.ai");
        assert_eq!(uris, vec!["https://claude.ai/cb"]);
    }

    #[test]
    fn cimd_needs_same_host_unless_both_claude() {
        let uris = vec!["https://claude.ai/cb".to_string()];
        assert!(redirect_ok(
            "https://claude.ai/meta",
            &uris,
            "https://claude.ai/cb"
        ));
        assert!(redirect_ok(
            "https://claude.com/meta",
            &uris,
            "https://claude.ai/cb"
        ));
        assert!(!redirect_ok(
            "https://evil.example/meta",
            &uris,
            "https://claude.ai/cb"
        ));
        assert!(!redirect_ok(
            "https://claude.ai/meta",
            &uris,
            "https://evil.example/cb"
        ));
        assert!(redirect_ok(
            "https://claude.ai/meta",
            &[],
            "https://claude.ai/cb"
        ));

        let other = vec!["https://app.example/cb".to_string()];
        assert!(redirect_ok(
            "https://app.example/meta",
            &other,
            "https://app.example/cb"
        ));
        assert!(!redirect_ok(
            "https://app.example/meta",
            &other,
            "https://app.example/other"
        ));
        assert!(!redirect_ok(
            "https://app.example/meta",
            &[],
            "https://app.example/cb"
        ));
    }
}
