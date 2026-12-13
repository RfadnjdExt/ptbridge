#requires -Version 5.1
<#
.SYNOPSIS
    Starts the ptbridge stack (ptmcp + Packet Tracer + Cloudflare tunnel).

.DESCRIPTION
    Picks a free local port, points the Cloudflare tunnel ingress at that port
    using CLOUDFLARE_API_TOKEN, starts ptbridge\bin\ptmcp.exe --up, and waits
    until the local MCP endpoint answers. When the tunnel is used the public
    hostname is checked too.

    The script is idempotent: if the instance recorded in
    %LOCALAPPDATA%\ptbridge\autostart.json is still alive it exits without
    starting a second server.

    Invoked without a token (or with -NoTunnel) it starts a local-only server on
    18080, or on a random free port when 18080 is taken.

.PARAMETER Port
    Force a local port. 0 (default) tries 18080 first, then a random free port.

.PARAMETER Hostname
    Public hostname routed by the Cloudflare tunnel.

.PARAMETER TunnelName
    Named tunnel to reconfigure (default: ptbridge).

.PARAMETER Zone
    DNS zone that owns the hostname (default: mettameilia.my.id).

.PARAMETER Workspace
    Optional .pkt file to open through file_open once the server is ready.

.PARAMETER NoTunnel
    Do not start cloudflared and do not touch the Cloudflare ingress.

.PARAMETER RequireTunnel
    Fail instead of falling back to a local-only server when the tunnel cannot
    be configured.

.PARAMETER Stop
    Stop the server recorded in autostart.json and exit.

.PARAMETER Restart
    Stop a healthy server first, then start it again (useful after setting
    CLOUDFLARE_API_TOKEN).

.PARAMETER Status
    Print the recorded state and a health check, then exit.

.EXAMPLE
    .\start-ptbridge.ps1

.EXAMPLE
    .\start-ptbridge.ps1 -NoTunnel -Port 18080

.EXAMPLE
    .\start-ptbridge.ps1 -Status
    .\start-ptbridge.ps1 -Stop
#>
[CmdletBinding()]
param(
    [int]$Port = 0,
    [string]$Hostname = 'ptbridge.mettameilia.my.id',
    [string]$TunnelName = 'ptbridge',
    [string]$Zone = 'mettameilia.my.id',
    [string]$Workspace,
    [switch]$NoTunnel,
    [switch]$RequireTunnel,
    [switch]$Stop,
    [switch]$Status,
    [switch]$Restart,
    [int]$WaitSeconds = 120
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$script:BridgeRoot     = Split-Path -Parent $PSScriptRoot
$script:Exe            = Join-Path $script:BridgeRoot 'bin\ptmcp.exe'
$script:StateDir       = Join-Path $env:LOCALAPPDATA 'ptbridge'
$script:LogDir         = Join-Path $script:StateDir 'logs'
$script:StateFile      = Join-Path $script:StateDir 'autostart.json'
$script:LogFile        = Join-Path $script:LogDir 'autostart.log'
$script:TokenFile      = Join-Path $script:StateDir 'proxy.token'
$script:CfCache        = Join-Path $script:StateDir 'cloudflare.json'
$script:ConnectorToken = Join-Path $env:USERPROFILE '.cloudflared\ptbridge.token'
$script:Hostname       = $Hostname
$script:Zone           = $Zone
$script:TunnelName     = $TunnelName
$script:CfToken        = $null
$script:CfBase         = 'https://api.cloudflare.com/client/v4'
$script:PreferredPort  = 18080
$script:InitBody       = '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-06-18","capabilities":{},"clientInfo":{"name":"ptbridge-autostart","version":"1.0"}}}'

New-Item -ItemType Directory -Force -Path $script:StateDir, $script:LogDir | Out-Null
if ((Test-Path -LiteralPath $script:LogFile) -and ((Get-Item -LiteralPath $script:LogFile).Length -gt 2MB)) {
    Move-Item -LiteralPath $script:LogFile -Destination ($script:LogFile + '.1') -Force
}

# ---------------------------------------------------------------- logging

function Write-Log {
    param(
        [string]$Message,
        [ValidateSet('INFO', 'WARN', 'ERROR')][string]$Level = 'INFO'
    )
    $line = '{0} [{1}] {2}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Level, $Message
    Add-Content -LiteralPath $script:LogFile -Value $line -Encoding UTF8
    Write-Host $line
}

# ---------------------------------------------------------------- helpers

function Test-PortFree {
    param([int]$LocalPort)
    $listener = $null
    try {
        $listener = New-Object System.Net.Sockets.TcpListener([System.Net.IPAddress]::Loopback, $LocalPort)
        $listener.Start()
        return $true
    } catch {
        return $false
    } finally {
        if ($listener) { $listener.Stop() }
    }
}

function Get-FreePort {
    $listener = New-Object System.Net.Sockets.TcpListener([System.Net.IPAddress]::Loopback, 0)
    $listener.Start()
    try {
        return [int]$listener.LocalEndpoint.Port
    } finally {
        $listener.Stop()
    }
}

function Get-ServerToken {
    if (-not (Test-Path -LiteralPath $script:TokenFile)) { return $null }
    $raw = Get-Content -LiteralPath $script:TokenFile -Raw -ErrorAction SilentlyContinue
    if ($null -eq $raw) { return $null }
    return $raw.Trim()
}

function Get-CfToken {
    $fromEnv = $env:CLOUDFLARE_API_TOKEN
    if (-not [string]::IsNullOrWhiteSpace($fromEnv)) { return $fromEnv.Trim() }
    # setx writes the user scope but an already-running shell keeps its old
    # environment; read the persisted value so -Restart works immediately.
    try {
        $fromUser = [Environment]::GetEnvironmentVariable('CLOUDFLARE_API_TOKEN', 'User')
        if (-not [string]::IsNullOrWhiteSpace($fromUser)) { return $fromUser.Trim() }
    } catch {
        # registry read is best-effort
    }
    return $null
}

function Invoke-Mcp {
    param(
        [string]$BaseUrl,
        [string]$Token,
        [string]$Json,
        [int]$TimeoutSec = 20
    )
    $headers = @{
        'Content-Type' = 'application/json'
        'Accept'       = 'application/json, text/event-stream'
    }
    if ($Token) { $headers['Authorization'] = "Bearer $Token" }
    $resp = Invoke-WebRequest -Uri $BaseUrl -Method POST -Headers $headers -Body $Json -TimeoutSec $TimeoutSec -UseBasicParsing
    $text = [string]$resp.Content
    $match = [regex]::Match($text, '(?m)^data:\s*(.+)$')
    if ($match.Success) { $text = $match.Groups[1].Value }
    $parsed = $null
    try { $parsed = $text | ConvertFrom-Json } catch { }
    return [pscustomobject]@{
        Status = [int]$resp.StatusCode
        Body   = $text
        Json   = $parsed
    }
}

function Test-LocalServer {
    param([int]$LocalPort, [string]$Token)
    if (-not $Token) { return $false }
    try {
        $r = Invoke-Mcp -BaseUrl "http://127.0.0.1:$LocalPort/mcp" -Token $Token -Json $script:InitBody -TimeoutSec 10
        return [bool]($r.Status -eq 200 -and $r.Json -and $r.Json.result -and $r.Json.result.serverInfo)
    } catch {
        return $false
    }
}

function Test-PublicServer {
    param([string]$PublicHostname, [string]$Token)
    if (-not $Token) { return $false }
    try {
        $r = Invoke-Mcp -BaseUrl "https://$PublicHostname/mcp" -Token $Token -Json $script:InitBody -TimeoutSec 15
        return [bool]($r.Status -eq 200 -and $r.Json -and $r.Json.result -and $r.Json.result.serverInfo)
    } catch {
        return $false
    }
}

function Test-Cloudflared {
    if (Get-Command 'cloudflared.exe' -ErrorAction SilentlyContinue) { return $true }
    $candidates = @(
        (Join-Path $script:BridgeRoot 'cloudflared.exe'),
        (Join-Path $script:BridgeRoot 'bin\cloudflared.exe'),
        (Join-Path $env:USERPROFILE 'Downloads\cloudflared.exe')
    )
    foreach ($candidate in $candidates) {
        if (Test-Path -LiteralPath $candidate) { return $true }
    }
    return $false
}

function Resolve-WorkspacePath {
    param([string]$Path)
    if ([string]::IsNullOrWhiteSpace($Path)) { return $null }
    if (Test-Path -LiteralPath $Path) { return (Resolve-Path -LiteralPath $Path).Path }
    $alt = Join-Path (Split-Path -Parent $script:BridgeRoot) $Path
    if (Test-Path -LiteralPath $alt) { return (Resolve-Path -LiteralPath $alt).Path }
    return $null
}

# ---------------------------------------------------------------- Cloudflare API

function Invoke-Cf {
    param(
        [string]$Method,
        [string]$Path,
        $Body,
        [int]$Attempts = 3
    )
    if (-not $script:CfToken) { throw 'CLOUDFLARE_API_TOKEN is not set' }
    $uri = $script:CfBase + $Path
    $headers = @{
        Authorization  = "Bearer $($script:CfToken)"
        'Content-Type' = 'application/json'
        Accept         = 'application/json'
    }

    for ($attempt = 1; $attempt -le $Attempts; $attempt++) {
        try {
            $params = @{
                Uri             = $uri
                Method          = $Method
                Headers         = $headers
                TimeoutSec      = 30
                UseBasicParsing = $true
            }
            if ($null -ne $Body) {
                $params['Body'] = ($Body | ConvertTo-Json -Depth 20 -Compress)
            }
            $resp = Invoke-WebRequest @params
            $doc = $resp.Content | ConvertFrom-Json
            if ($null -eq $doc.success) {
                throw "unexpected Cloudflare response for $Method $Path"
            }
            if (-not $doc.success) {
                $detail = (@($doc.errors) | ForEach-Object { "$($_.code): $($_.message)" }) -join '; '
                throw "Cloudflare rejected $Method $Path - $detail"
            }
            return $doc.result
        } catch {
            $response = $_.Exception.Response
            if ($null -ne $response) {
                $status = [int]$response.StatusCode
                $detail = $_.ErrorDetails.Message
                if ([string]::IsNullOrWhiteSpace($detail)) {
                    try {
                        $stream = $response.GetResponseStream()
                        if ($stream) {
                            $reader = New-Object System.IO.StreamReader($stream)
                            $detail = $reader.ReadToEnd()
                            $reader.Dispose()
                        }
                    } catch {
                        # the stream may already be consumed; fall back to the exception text
                    }
                }
                if ([string]::IsNullOrWhiteSpace($detail)) { $detail = $_.Exception.Message }
                throw "Cloudflare API $Method $Path failed (HTTP $status): $detail"
            }
            if ($attempt -eq $Attempts) { throw }
            Start-Sleep -Seconds (2 * $attempt)
        }
    }
}

function Resolve-CfIds {
    if (Test-Path -LiteralPath $script:CfCache) {
        try {
            $cached = Get-Content -LiteralPath $script:CfCache -Raw | ConvertFrom-Json
            if ($cached.account_id -and $cached.zone_id -and $cached.tunnel_id -and $cached.hostname -eq $script:Hostname) {
                return $cached
            }
        } catch {
            # an unreadable cache is simply rebuilt
        }
    }

    $escapedZone = [uri]::EscapeDataString($script:Zone)
    $zones = @(Invoke-Cf -Method 'GET' -Path "/zones?name=$escapedZone")
    if ($zones.Count -eq 0) {
        throw "zone '$($script:Zone)' was not found for this token (the token needs Zone:Read)"
    }
    $zoneId = $zones[0].id
    $accountId = $zones[0].account.id

    $escapedName = [uri]::EscapeDataString($script:TunnelName)
    $tunnels = @(Invoke-Cf -Method 'GET' -Path "/accounts/$accountId/cfd_tunnel?name=$escapedName&is_deleted=false")
    if ($tunnels.Count -eq 0) {
        throw "tunnel '$($script:TunnelName)' was not found in account $accountId"
    }
    $tunnelId = $tunnels[0].id

    $cache = [ordered]@{
        account_id = $accountId
        zone_id    = $zoneId
        tunnel_id  = $tunnelId
        hostname   = $script:Hostname
        cached_at  = (Get-Date).ToString('o')
    }
    ($cache | ConvertTo-Json) | Set-Content -LiteralPath $script:CfCache -Encoding UTF8
    return [pscustomobject]$cache
}

function Set-Ingress {
    param($Ids, [int]$Port)

    $path = "/accounts/$($Ids.account_id)/cfd_tunnel/$($Ids.tunnel_id)/configurations"
    $current = Invoke-Cf -Method 'GET' -Path $path
    $config = $null
    if ($current -and $current.config) { $config = $current.config }

    $rules = New-Object System.Collections.ArrayList
    if ($config -and $config.ingress) {
        foreach ($rule in @($config.ingress)) {
            $copy = [ordered]@{}
            foreach ($prop in $rule.PSObject.Properties) { $copy[$prop.Name] = $prop.Value }
            [void]$rules.Add($copy)
        }
    }

    $service = "http://127.0.0.1:$Port"
    $previous = $null
    $sameHost = @()
    for ($i = 0; $i -lt $rules.Count; $i++) {
        if ($rules[$i]['hostname'] -eq $script:Hostname) { $sameHost += $i }
    }

    if ($sameHost.Count -gt 0) {
        foreach ($i in $sameHost) {
            if ($null -eq $previous) { $previous = $rules[$i]['service'] }
            $rules[$i]['service'] = $service
        }
    } else {
        $newRule = [ordered]@{ hostname = $script:Hostname; service = $service }
        $catchAll = -1
        for ($i = 0; $i -lt $rules.Count; $i++) {
            if (-not $rules[$i]['hostname']) { $catchAll = $i; break }
        }
        if ($catchAll -ge 0) {
            $rules.Insert($catchAll, $newRule)
        } else {
            [void]$rules.Add($newRule)
            [void]$rules.Add([ordered]@{ service = 'http_status:404' })
        }
    }

    $newConfig = [ordered]@{}
    if ($config) {
        foreach ($prop in $config.PSObject.Properties) {
            if ($prop.Name -ne 'ingress') { $newConfig[$prop.Name] = $prop.Value }
        }
    }
    $newConfig['ingress'] = @($rules.ToArray())

    Invoke-Cf -Method 'PUT' -Path $path -Body @{ config = $newConfig } | Out-Null
    return [pscustomobject]@{
        Service  = $service
        Previous = $previous
        Created  = [bool]($sameHost.Count -eq 0)
    }
}

# ---------------------------------------------------------------- state

function Test-PtmcpProcess {
    param([System.Diagnostics.Process]$Proc)
    try {
        $path = $Proc.Path
        return [bool]($path -and ((Split-Path -Leaf $path) -ieq 'ptmcp.exe'))
    } catch {
        return $false
    }
}

function Get-RunningState {
    if (-not (Test-Path -LiteralPath $script:StateFile)) { return $null }
    try {
        $state = Get-Content -LiteralPath $script:StateFile -Raw | ConvertFrom-Json
    } catch {
        Write-Log "state file is unreadable, removing: $($_.Exception.Message)" 'WARN'
        Remove-Item -LiteralPath $script:StateFile -Force -ErrorAction SilentlyContinue
        return $null
    }
    if (-not $state.pid) {
        Remove-Item -LiteralPath $script:StateFile -Force -ErrorAction SilentlyContinue
        return $null
    }
    $proc = Get-Process -Id ([int]$state.pid) -ErrorAction SilentlyContinue
    if (-not $proc) {
        Write-Log "clearing stale state for pid $($state.pid)" 'WARN'
        Remove-Item -LiteralPath $script:StateFile -Force -ErrorAction SilentlyContinue
        return $null
    }
    if (-not (Test-PtmcpProcess -Proc $proc)) {
        Write-Log "pid $($state.pid) is alive but is not ptmcp.exe - clearing stale state" 'WARN'
        Remove-Item -LiteralPath $script:StateFile -Force -ErrorAction SilentlyContinue
        return $null
    }
    return $state
}

function Show-Status {
    if (-not (Test-Path -LiteralPath $script:StateFile)) {
        Write-Log 'status: no autostart state (server was not started by this script)' 'WARN'
        return
    }
    try {
        $state = Get-Content -LiteralPath $script:StateFile -Raw | ConvertFrom-Json
    } catch {
        Write-Log "status: state file is unreadable: $($_.Exception.Message)" 'ERROR'
        return
    }
    $proc = Get-Process -Id ([int]$state.pid) -ErrorAction SilentlyContinue
    $token = Get-ServerToken
    $healthy = $false
    if ($proc -and $token) { $healthy = Test-LocalServer -LocalPort ([int]$state.port) -Token $token }
    Write-Log ("status: pid={0} alive={1} port={2} healthy={3} tunnel={4} local={5} public={6}" -f `
            $state.pid, [bool]$proc, $state.port, $healthy, $state.tunnel, $state.local_url, $state.public_url)
}

function Stop-Server {
    if (-not (Test-Path -LiteralPath $script:StateFile)) {
        Write-Log 'stop: no autostart state file' 'WARN'
        return
    }
    try {
        $state = Get-Content -LiteralPath $script:StateFile -Raw | ConvertFrom-Json
    } catch {
        Write-Log "stop: state file is unreadable: $($_.Exception.Message)" 'ERROR'
        return
    }
    $proc = Get-Process -Id ([int]$state.pid) -ErrorAction SilentlyContinue
    if ($proc) {
        if (-not (Test-PtmcpProcess -Proc $proc)) {
            Write-Log "refusing to stop pid $($state.pid): the process is not ptmcp.exe" 'ERROR'
            Remove-Item -LiteralPath $script:StateFile -Force -ErrorAction SilentlyContinue
            return
        }
        Write-Log "stopping pid $($state.pid) (port $($state.port))"
        Stop-Process -Id $proc.Id -Force -ErrorAction SilentlyContinue
        Wait-Process -Id $proc.Id -Timeout 10 -ErrorAction SilentlyContinue
    } else {
        Write-Log "pid $($state.pid) is already gone"
    }
    Remove-Item -LiteralPath $script:StateFile -Force -ErrorAction SilentlyContinue
    Write-Log 'stopped'
}

# ---------------------------------------------------------------- main

if ($Stop) { Stop-Server; return }
if ($Status) { Show-Status; return }

if (-not (Test-Path -LiteralPath $script:Exe)) {
    Write-Log "ptmcp.exe not found: $($script:Exe)" 'ERROR'
    exit 1
}

$mutex = New-Object System.Threading.Mutex($false, 'Local\ptbridge-autostart')
$acquired = $false
try {
    $acquired = $mutex.WaitOne(0)
} catch [System.Threading.AbandonedMutexException] {
    $acquired = $true
}
if (-not $acquired) {
    Write-Log 'another start is already in progress - exiting' 'WARN'
    $mutex.Dispose()
    return
}

try {
    $running = Get-RunningState
    if ($running) {
        $runningToken = Get-ServerToken
        $runningHealthy = $false
        if ($runningToken) {
            $runningHealthy = Test-LocalServer -LocalPort ([int]$running.port) -Token $runningToken
        }
        if ($runningHealthy -and -not $Restart) {
            Write-Log "already running: pid=$($running.pid) port=$($running.port) local=$($running.local_url)"
            return
        }
        if (-not $runningHealthy -and -not $Restart) {
            Write-Log "pid $($running.pid) is alive but http://127.0.0.1:$($running.port)/mcp is not healthy - use -Restart or -Stop" 'WARN'
            return
        }
        Write-Log "restart requested - stopping pid $($running.pid)"
        Stop-Server
    }

    $chosen = 0
    if ($Port -gt 0) {
        if (-not (Test-PortFree -LocalPort $Port)) {
            Write-Log "requested port $Port is already in use" 'ERROR'
            exit 1
        }
        $chosen = $Port
    } elseif (Test-PortFree -LocalPort $script:PreferredPort) {
        $chosen = $script:PreferredPort
    } else {
        Write-Log "port $($script:PreferredPort) is busy, picking a free port" 'WARN'
        $chosen = Get-FreePort
    }

    $workspacePath = Resolve-WorkspacePath -Path $Workspace
    if ($Workspace -and -not $workspacePath) { Write-Log "workspace not found: $Workspace" 'WARN' }

    $useTunnel = -not $NoTunnel
    $ingressUpdated = $false
    if ($useTunnel) {
        $reason = $null
        $cfToken = Get-CfToken
        if (-not $cfToken) {
            $reason = 'CLOUDFLARE_API_TOKEN is not set (checked process and user environment)'
        } elseif (-not (Test-Path -LiteralPath $script:ConnectorToken)) {
            $reason = "connector token missing at $($script:ConnectorToken)"
        } elseif (-not (Test-Cloudflared)) {
            $reason = 'cloudflared.exe not found'
        }

        if (-not $reason) {
            $script:CfToken = $cfToken
            try {
                $ids = Resolve-CfIds
                $result = Set-Ingress -Ids $ids -Port $chosen
                $ingressUpdated = $true
                $action = if ($result.Created) { 'added' } else { 'updated' }
                Write-Log "ingress ${action}: https://$($script:Hostname) -> $($result.Service) (was $($result.Previous))"
            } catch {
                $firstError = $_.Exception.Message
                Remove-Item -LiteralPath $script:CfCache -Force -ErrorAction SilentlyContinue
                try {
                    $ids = Resolve-CfIds
                    $result = Set-Ingress -Ids $ids -Port $chosen
                    $ingressUpdated = $true
                    Write-Log "ingress updated after cache reset: https://$($script:Hostname) -> $($result.Service)"
                } catch {
                    $secondError = $_.Exception.Message
                    if ($secondError -eq $firstError) {
                        $reason = "Cloudflare ingress update failed: $firstError"
                    } else {
                        $reason = "Cloudflare ingress update failed: $firstError / $secondError"
                    }
                }
            }
        }

        if ($reason) {
            if ($RequireTunnel) {
                Write-Log $reason 'ERROR'
                exit 1
            }
            Write-Log "$reason - starting WITHOUT the tunnel (local only)" 'WARN'
            $useTunnel = $false
        }
    }

    if ($workspacePath) { $env:PTBRIDGE_WORKSPACE = $workspacePath }

    $argList = @('--up', '--port', "$chosen", '--hostname', $script:Hostname)
    if (-not $useTunnel) { $argList += '--no-tunnel' }

    $stdoutLog = Join-Path $script:LogDir ("ptmcp-{0}.out.log" -f $chosen)
    $stderrLog = Join-Path $script:LogDir ("ptmcp-{0}.err.log" -f $chosen)
    Write-Log ("starting: {0} {1}" -f $script:Exe, ($argList -join ' '))
    $proc = Start-Process -FilePath $script:Exe -ArgumentList $argList -PassThru -WindowStyle Hidden `
        -RedirectStandardOutput $stdoutLog -RedirectStandardError $stderrLog
    Write-Log "spawned ptmcp pid=$($proc.Id)"

    $token = $null
    $healthy = $false
    $deadline = (Get-Date).AddSeconds($WaitSeconds)
    while ((Get-Date) -lt $deadline) {
        if ($proc.HasExited) { break }
        if (-not $token) { $token = Get-ServerToken }
        if ($token -and (Test-LocalServer -LocalPort $chosen -Token $token)) {
            $healthy = $true
            break
        }
        Start-Sleep -Milliseconds 750
    }

    if (-not $healthy) {
        Write-Log 'server did not become healthy in time - stopping it' 'ERROR'
        if (-not $proc.HasExited) { Stop-Process -Id $proc.Id -Force -ErrorAction SilentlyContinue }
        $tail = Get-Content -LiteralPath $stdoutLog -Tail 20 -ErrorAction SilentlyContinue
        if ($tail) { $tail | ForEach-Object { Write-Log "  out| $_" 'ERROR' } }
        $tail = Get-Content -LiteralPath $stderrLog -Tail 20 -ErrorAction SilentlyContinue
        if ($tail) { $tail | ForEach-Object { Write-Log "  err| $_" 'ERROR' } }
        exit 1
    }
    Write-Log "local endpoint is healthy: http://127.0.0.1:$chosen/mcp"

    $publicOk = $false
    if ($useTunnel) {
        $publicDeadline = (Get-Date).AddSeconds([Math]::Min(90, $WaitSeconds))
        while ((Get-Date) -lt $publicDeadline) {
            if (Test-PublicServer -PublicHostname $script:Hostname -Token $token) {
                $publicOk = $true
                break
            }
            Start-Sleep -Seconds 2
        }
        if ($publicOk) {
            Write-Log "public endpoint is healthy: https://$($script:Hostname)/mcp"
        } else {
            Write-Log "public endpoint not confirmed yet (the connector may still be connecting): https://$($script:Hostname)/mcp" 'WARN'
        }
    }

    if ($workspacePath) {
        try {
            $call = @{
                jsonrpc = '2.0'
                id      = 2
                method  = 'tools/call'
                params  = @{ name = 'file_open'; arguments = @{ path = $workspacePath } }
            } | ConvertTo-Json -Depth 8 -Compress
            $r = Invoke-Mcp -BaseUrl "http://127.0.0.1:$chosen/mcp" -Token $token -Json $call -TimeoutSec $WaitSeconds
            $text = ($r.Body -replace '\s+', ' ').Trim()
            if ($text.Length -gt 300) { $text = $text.Substring(0, 300) + '...' }
            Write-Log "workspace open requested: $workspacePath :: $text"
        } catch {
            Write-Log "workspace open failed: $($_.Exception.Message)" 'WARN'
        }
    }

    $state = [ordered]@{
        pid             = $proc.Id
        port            = $chosen
        local_url       = "http://127.0.0.1:$chosen/mcp"
        public_url      = if ($useTunnel) { "https://$($script:Hostname)/mcp" } else { $null }
        tunnel          = [bool]$useTunnel
        ingress_updated = [bool]$ingressUpdated
        public_ok       = [bool]$publicOk
        started_at      = (Get-Date).ToString('o')
        token_file      = $script:TokenFile
        stdout_log      = $stdoutLog
        stderr_log      = $stderrLog
        workspace       = $workspacePath
    }
    ($state | ConvertTo-Json -Depth 5) | Set-Content -LiteralPath $script:StateFile -Encoding UTF8
    Write-Log ("ready: " + ($state.local_url) + $(if ($state.public_url) { " / $($state.public_url)" } else { '' }))
    Write-Log "state written to $($script:StateFile)"
} finally {
    try { $mutex.ReleaseMutex() | Out-Null } catch { }
    $mutex.Dispose()
}
