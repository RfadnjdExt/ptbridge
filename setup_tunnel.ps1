param(
    [Parameter(Mandatory = $true)][string]$Zone,
    [string]$Subdomain = "ptbridge",
    [string]$TunnelName = "ptbridge",
    [string]$Service = "http://127.0.0.1:8080"
)

$ErrorActionPreference = "Stop"

$apiToken = $env:CLOUDFLARE_API_TOKEN
if ([string]::IsNullOrWhiteSpace($apiToken)) {
    Write-Host "[!] CLOUDFLARE_API_TOKEN is not set in this shell." -ForegroundColor Red
    exit 1
}

$ApiBase = "https://api.cloudflare.com/client/v4"
$Headers = @{
    "Authorization" = "Bearer $apiToken"
    "Content-Type"  = "application/json"
}

function Invoke-Cf {
    param(
        [string]$Method,
        [string]$Path,
        $Body = $null
    )
    $uri = "$ApiBase$Path"
    $params = @{
        Uri         = $uri
        Method      = $Method
        Headers     = $Headers
        TimeoutSec  = 60
        ErrorAction = "Stop"
    }
    if ($null -ne $Body) {
        $params["Body"] = ($Body | ConvertTo-Json -Depth 12 -Compress)
    }
    try {
        $resp = Invoke-RestMethod @params
    } catch {
        $detail = $_.Exception.Message
        $reader = $_.Exception.Response.GetResponseStream()
        if ($reader) {
            $sr = New-Object System.IO.StreamReader($reader)
            $raw = $sr.ReadToEnd()
            if ($raw) { $detail = $raw }
        }
        throw "Cloudflare API $Method $Path failed: $detail"
    }
    if (-not $resp.success) {
        $joined = ($resp.errors | ForEach-Object { "$($_.code): $($_.message)" }) -join "; "
        throw "Cloudflare API $Method $Path rejected: $joined"
    }
    return $resp.result
}

Write-Host "== 1. resolve zone ==" -ForegroundColor Cyan
$zones = Invoke-Cf -Method GET -Path "/zones?name=$Zone"
if (@($zones).Count -eq 0) {
    Write-Host "[!] zone $Zone not found for this token." -ForegroundColor Red
    exit 1
}
$zoneId = $zones[0].id
$accountId = $zones[0].account.id
Write-Host "   zone    $zoneId"
Write-Host "   account $accountId"

$fqdn = "$Subdomain.$Zone"

Write-Host "== 2. tunnel ==" -ForegroundColor Cyan
$existing = Invoke-Cf -Method GET -Path "/accounts/$accountId/cfd_tunnel?name=$TunnelName&is_deleted=false"
$tunnel = $null
if (@($existing).Count -gt 0) {
    $tunnel = $existing[0]
    Write-Host "   reusing existing tunnel $($tunnel.id)" -ForegroundColor Yellow
} else {
    $secretBytes = New-Object byte[] 32
    [Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($secretBytes)
    $secret = [Convert]::ToBase64String($secretBytes)
    $created = Invoke-Cf -Method POST -Path "/accounts/$accountId/cfd_tunnel" -Body @{
        name          = $TunnelName
        tunnel_secret = $secret
        config_src    = "cloudflare"
    }
    $tunnel = $created
    Write-Host "   created tunnel $($tunnel.id)" -ForegroundColor Green
}

$tunnelId = $tunnel.id
if (-not $tunnel.token) {
    $withToken = Invoke-Cf -Method GET -Path "/accounts/$accountId/cfd_tunnel/$tunnelId"
    $tunnel = $withToken
}

Write-Host "== 3. ingress config ==" -ForegroundColor Cyan
Invoke-Cf -Method PUT -Path "/accounts/$accountId/cfd_tunnel/$tunnelId/configurations" -Body @{
    config = @{
        ingress = @(
            @{ hostname = $fqdn; service = $Service },
            @{ service = "http_status:404" }
        )
    }
} | Out-Null
Write-Host "   $fqdn -> $Service"

Write-Host "== 4. DNS record ==" -ForegroundColor Cyan
$records = Invoke-Cf -Method GET -Path "/zones/$zoneId/dns_records?name=$fqdn"
$cnameTarget = "$tunnelId.cfargotunnel.com"
if (@($records).Count -gt 0) {
    $rec = $records[0]
    Invoke-Cf -Method PATCH -Path "/zones/$zoneId/dns_records/$($rec.id)" -Body @{
        type    = "CNAME"
        name    = $fqdn
        content = $cnameTarget
        proxied = $true
        ttl     = 1
    } | Out-Null
    Write-Host "   updated existing record -> $cnameTarget" -ForegroundColor Yellow
} else {
    Invoke-Cf -Method POST -Path "/zones/$zoneId/dns_records" -Body @{
        type    = "CNAME"
        name    = $Subdomain
        content = $cnameTarget
        proxied = $true
        ttl     = 1
    } | Out-Null
    Write-Host "   created CNAME -> $cnameTarget" -ForegroundColor Green
}

Write-Host ""
Write-Host "============================================================" -ForegroundColor Green
Write-Host "  TUNNEL READY" -ForegroundColor Green
Write-Host "============================================================" -ForegroundColor Green
Write-Host "  hostname  $fqdn"
Write-Host "  tunnel id $tunnelId"
Write-Host "  origin    $Service"
Write-Host ""

if ($tunnel.token) {
    $tokenPath = Join-Path $env:USERPROFILE ".cloudflared\$TunnelName.token"
    $dir = Split-Path $tokenPath -Parent
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
    Set-Content -Path $tokenPath -Value $tunnel.token -NoNewline -Encoding ascii
    Write-Host "  connector token written to: $tokenPath" -ForegroundColor Cyan
    Write-Host "  start the connector with:" -ForegroundColor Cyan
    Write-Host "    cloudflared tunnel run --token-file `"$tokenPath`"" -ForegroundColor Yellow
} else {
    Write-Host "  [!] the API did not return a connector token (tunnel already existed)." -ForegroundColor Yellow
    Write-Host "      Dashboard -> Networks -> Tunnels -> $TunnelName -> Configure -> copy the token." -ForegroundColor Yellow
}
