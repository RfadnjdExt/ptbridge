$mcp = Join-Path $PSScriptRoot "bin\ptmcp.exe"
$init = '{"jsonrpc":"2.0","id":0,"method":"initialize","params":{"protocolVersion":"2025-06-18"}}'

function Call($n, $a, $id) {
    (@{jsonrpc = '2.0'; id = $id; method = 'tools/call'; params = @{name = $n; arguments = $a}} |
        ConvertTo-Json -Compress -Depth 8)
}
function Run($lines) {
    ($lines -join "`n" | & $mcp) | ForEach-Object { $_ | ConvertFrom-Json }
}
function Step($id, $cmd, $mode, $label) {
    $r = Run @($init, (Call 'enter_command' @{device = $script:rt; command = $cmd; mode = $mode} $id))
    $j = ($r | Where-Object { $_.id -ne 0 })
    if ($j.result.isError) {
        "  [$id] $label -> ERR $($j.result.content[0].text)"
        return $false
    }
    $p = $j.result.content[0].text | ConvertFrom-Json
    $st = if ($p.status -eq 0) { 'ok' } else { "STATUS=$($p.status) $($p.status_text)" }
    $out = ($p.output -replace "`r", '' -replace "`n", ' | ').Trim()
    "  [$id] mode='$mode' $cmd -> $st  $out"
    return ($p.status -eq 0)
}

$cleanup = $args[0] -eq 'fresh'

$devs = (Run @($init, (Call 'list_devices' @{} 1)) | Where-Object { $_.id -eq 1 }).result.content[0].text | ConvertFrom-Json
$old = @($devs.devices | Where-Object { $_.model -eq 'Router-PT' -or $_.type -eq 45 })
foreach ($d in $old) {
    Run @($init, (Call 'remove_device' @{name = $d.name} 2))
    "removed $($d.name)"
}

$add = Run @($init, (Call 'add_device' @{type = 0; model = 'Router-PT'; x = 450; y = 150} 3)) | Where-Object { $_.id -eq 3 }
$script:rt = ($add.result.content[0].text | ConvertFrom-Json).name
"router = $script:rt"

Run @($init, (Call 'skip_boot' @{device = $script:rt} 4))

Step 10 'no' 'user' 'initial configuration dialog'
Step 11 'enable' 'user' 'enable'
Step 12 'configure terminal' 'enable' 'configure terminal'
Step 13 'hostname Router-Utama' 'global' 'hostname'
Step 14 'enable password rahasia' 'global' 'enable password'
Step 15 'enable secret rahasiasuper' 'global' 'enable secret'
Step 16 'interface fastEthernet 0/0' 'global' 'int fa0/0'
Step 17 'description Hubungan ke LAN-A' '' 'desc A'
Step 18 'ip address 192.168.1.1 255.255.255.0' '' 'ip A'
Step 19 'no shutdown' '' 'no shut A'
Step 20 'exit' '' 'exit if A'
Step 21 'interface fastEthernet 1/0' 'global' 'int fa1/0'
Step 22 'description Hubungan ke LAN-B' '' 'desc B'
Step 23 'ip address 192.168.2.1 255.255.255.0' '' 'ip B'
Step 24 'no shutdown' '' 'no shut B'
Step 25 'exit' '' 'exit if B'
Step 26 'exit' 'global' 'exit config'
Step 27 'write memory' 'enable' 'write memory'

'--- readback: show ip interface brief ---'
Step 30 'show ip interface brief' 'enable' 'show ip int br'
'--- readback: show running-config ---'
Step 31 'show running-config' 'enable' 'show run'

$rc = Run @($init,
    (Call 'port_config' @{device = $script:rt; port = 'FastEthernet0/0'} 40),
    (Call 'port_config' @{device = $script:rt; port = 'FastEthernet1/0'} 41),
    (Call 'list_devices' @{} 42))
foreach ($x in ($rc | Where-Object { $_.id -ge 40 -and $_.id -le 41 })) {
    "port_config: $($x.result.content[0].text)"
}
$dl = ($rc | Where-Object { $_.id -eq 42 }).result.content[0].text | ConvertFrom-Json
"devices($($dl.count)): " + (($dl.devices | ForEach-Object { "$($_.name)/$($_.model)" }) -join ', ')