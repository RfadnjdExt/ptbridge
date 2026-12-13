# ptbridge autostart

Two scripts:

| file | role |
|---|---|
| `start-ptbridge.ps1` | pick a free port, point the Cloudflare tunnel ingress at it, start `bin\ptmcp.exe --up`, wait until healthy, record state |
| `install-ptbridge-autostart.ps1` | register a Scheduled Task at logon (30 s delay, Startup-folder shortcut as fallback) |

## Prerequisites

- Cisco Packet Tracer 9.x installed under `C:\Program Files\Cisco Packet Tracer *`
- `cloudflared.exe` on `PATH` (or next to the scripts / in `%USERPROFILE%\Downloads`)
- Connector token at `%USERPROFILE%\.cloudflared\ptbridge.token` (written by `setup_tunnel.ps1`)
- `CLOUDFLARE_API_TOKEN` in the user environment for automatic ingress updates

## Cloudflare token

Create an API token (Cloudflare dashboard -> My Profile -> API Tokens) with:

- **Account -> Cloudflare Tunnel -> Edit** (required: update ingress)
- **Zone -> Zone -> Read** (required: resolve zone/account by name)

Then persist it for the user (new shells and logon tasks pick it up):

```powershell
setx CLOUDFLARE_API_TOKEN "your-token-here"
```

PowerShell started before `setx` will not see it. The token is read at runtime and
never written to disk by these scripts.

After setting the token, restart a local-only instance so it picks up the tunnel:

```powershell
.\start-ptbridge.ps1 -Restart
```

## Install

```powershell
cd C:\dev\Praktikum-Jaringan-Komputer\ptbridge\scripts
powershell -NoProfile -ExecutionPolicy Bypass -File .\install-ptbridge-autostart.ps1 -StartNow
```

Remove it again:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\install-ptbridge-autostart.ps1 -Remove
```

## Manual use

```powershell
.\start-ptbridge.ps1                 # normal start (tunnel when possible)
.\start-ptbridge.ps1 -NoTunnel       # local only
.\start-ptbridge.ps1 -Port 18080     # force a port
.\start-ptbridge.ps1 -Workspace ..\..\labs\RIPv2_Topologi_Final.pkt
.\start-ptbridge.ps1 -Status
.\start-ptbridge.ps1 -Stop
.\start-ptbridge.ps1 -Restart        # after setting CLOUDFLARE_API_TOKEN
```

## What happens on start

1. Port: `-Port` if given, else `18080` when free, else a random free port.
2. If `CLOUDFLARE_API_TOKEN` is set, the tunnel's ingress rule for
   `ptbridge.mettameilia.my.id` is re-pointed at the chosen port. Other ingress
   rules and the `http_status:404` catch-all are preserved. DNS is not touched.
3. `ptmcp.exe --up --port <port> --hostname <hostname>` starts Packet Tracer if
   needed, then the connector.
4. The script polls the local `/mcp` endpoint (`initialize`) until it answers,
   then the public `https://<hostname>/mcp` when the tunnel is on.
5. State is written to `%LOCALAPPDATA%\ptbridge\autostart.json`.

If the token is missing, the API fails, `cloudflared` is absent, or the connector
token is missing, the script logs why and starts a **local-only** server unless
`-RequireTunnel` was passed.

## Files

| path | contents |
|---|---|
| `%LOCALAPPDATA%\ptbridge\autostart.json` | pid, port, local/public URL, tunnel flags |
| `%LOCALAPPDATA%\ptbridge\logs\autostart.log` | script log (rotated at 2 MB) |
| `%LOCALAPPDATA%\ptbridge\logs\ptmcp-<port>.out.log` | launcher output (includes the local bearer token) |
| `%LOCALAPPDATA%\ptbridge\logs\ptmcp-<port>.err.log` | launcher stderr |
| `%LOCALAPPDATA%\ptbridge\cloudflare.json` | cached account/zone/tunnel ids (safe to delete) |
| `%LOCALAPPDATA%\ptbridge\proxy.token` | MCP bearer token (managed by ptmcp) |

## Troubleshooting

- **Token is set but the task starts local-only.** The task runs
  `powershell.exe -NoProfile`, so variables set only in `$PROFILE` are invisible.
  Set it at user scope with `setx CLOUDFLARE_API_TOKEN "..."` and sign out/in.
- **`Cloudflare rejected PUT ...configurations`.** The tunnel must be
  remotely-managed (`config_src: cloudflare`, which `setup_tunnel.ps1` creates).
  A locally-managed tunnel takes its ingress from `config.yml`; use `-NoTunnel`
  or recreate it with `setup_tunnel.ps1`.
- **`zone ... was not found for this token`.** The token is missing *Zone -> Zone
  -> Read* or is scoped to a different account.
- **Public endpoint not confirmed.** Check
  `%TEMP%\cloudflared_tunnel.log`, then `https://<hostname>/mcp` from a browser
  (401 with `Bearer` metadata means the tunnel reached ptmcp).
- **Two servers / port already reserved.** `start-ptbridge.ps1 -Status`, then
  `-Restart`. The launcher refuses to bind an occupied port by design.

## Notes

- Port `8080` is intentionally not preferred: qBittorrent's Web UI usually owns it.
- The ingress update is idempotent; a stale `cloudflare.json` is rebuilt once if
  the API rejects the cached tunnel id.
- If the Scheduled Task cannot be registered without elevation, the installer
  falls back to `shell:startup`. Delete it with `-Remove`.
- The MCP token is stable in `proxy.token`; it is not printed to the log by these
  scripts, but `ptmcp-<port>.out.log` contains it because the launcher prints it.
