$mcp = Join-Path $PSScriptRoot "bin\ptmcp.exe"
$init = '{"jsonrpc":"2.0","id":0,"method":"initialize","params":{"protocolVersion":"2025-06-18"}}'
$script:idx = 10

function Call($n, $a, $id) {
    (@{jsonrpc = '2.0'; id = $id; method = 'tools/call'; params = @{name = $n; arguments = $a}} |
        ConvertTo-Json -Compress -Depth 8)
}
function Run($lines) {
    ($lines -join "`n" | & $mcp) | ForEach-Object { $_ | ConvertFrom-Json }
}
function Do1($n, $a) {
    $script:idx++
    $r = Run @($init, (Call $n $a $script:idx))
    $x = $r | Where-Object { $_.id -eq $script:idx }
    if (-not $x) { return @{error = "no response id=$script:idx" } }
    $t = $x.result.content[0].text
    if ($x.result.isError) { return @{error = $t} }
    try { return ($t | ConvertFrom-Json) } catch { return @{text = $t} }
}
function Type1($dev, $cmd, $label) {
    $p = Do1 'cli_type' @{device = $dev; command = $cmd}
    if ($p.error) { Write-Host "  [ERR] $label : $($p.error)"; return $null }
    Write-Host "  [$($p.prompt_before)] '$cmd' -> [$($p.prompt_after)]"
    $lines = @($p.console_added -split "`n" | Where-Object { $_.Trim() -ne '' })
    if ($lines.Count -gt 0) {
        if ($lines.Count -gt 6) {
            $lines[0..2] | ForEach-Object { Write-Host "      $_" }
            Write-Host "      ... ($($lines.Count) lines total)"
            Write-Host "      $($lines[-1])"
        } else { $lines | ForEach-Object { Write-Host "      $_" } }
    }
    return $p
}
function DrainMore($dev) {
    for ($i = 0; $i -lt 25; $i++) {
        $p = Type1 $dev ' ' 'more'
        if (-not $p -or $p.console_added -notmatch '--More--') { break }
    }
}

"=== 1. clear_workspace ==="
$c = Do1 'clear_workspace' @{}
"clear: $(ConvertTo-Json $c -Compress)"

"=== 2. add devices ==="
$na = (Do1 'add_device' @{type = 8; model = 'PC-PT'; x = 150; y = 250}).name
$nb = (Do1 'add_device' @{type = 8; model = 'PC-PT'; x = 150; y = 440}).name
$nr = (Do1 'add_device' @{type = 0; model = 'Router-PT'; x = 470; y = 340}).name
Do1 'rename_device' @{name = $na; new_name = 'PC-A'} | Out-Null
Do1 'rename_device' @{name = $nb; new_name = 'PC-B'} | Out-Null
$rt = 'Router-Utama'
$rw = Do1 'rename_device' @{name = $nr; new_name = $rt}
if ($rw.error) { "rename router ERR: $($rw.error)" }
foreach ($d in @('PC-A', 'PC-B', $rt)) { Do1 'skip_boot' @{device = $d} | Out-Null }
"$na -> PC-A | $nb -> PC-B | $nr -> $rt | skip_boot done"

"=== 3. router console (typed, visible) ==="
$p = Type1 $rt '' 'wake'
if ($p -and ($p.prompt_before -eq '' -or $p.prompt_after -match 'yes/no' -or $p.console_added -match 'yes/no')) { Type1 $rt 'no' 'dialog' | Out-Null }
Type1 $rt 'enable' 'enable' | Out-Null
Type1 $rt 'configure terminal' 'conf t' | Out-Null
Type1 $rt 'hostname Router-Utama' 'hostname' | Out-Null
Type1 $rt 'enable password rahasia' 'enable password' | Out-Null
Type1 $rt 'enable secret rahasiasuper' 'enable secret' | Out-Null
Type1 $rt 'interface fastEthernet 0/0' 'int fa0/0' | Out-Null
Type1 $rt 'description Hubungan ke LAN-A' 'desc A' | Out-Null
Type1 $rt 'ip address 192.168.1.1 255.255.255.0' 'ip A' | Out-Null
Type1 $rt 'no shutdown' 'no shut A' | Out-Null
Type1 $rt 'exit' 'exit A' | Out-Null
Type1 $rt 'interface fastEthernet 1/0' 'int fa1/0' | Out-Null
Type1 $rt 'description Hubungan ke LAN-B' 'desc B' | Out-Null
Type1 $rt 'ip address 192.168.2.1 255.255.255.0' 'ip B' | Out-Null
Type1 $rt 'no shutdown' 'no shut B' | Out-Null
Type1 $rt 'exit' 'exit B' | Out-Null
Type1 $rt 'exit' 'exit cfg' | Out-Null
Type1 $rt 'write memory' 'write' | Out-Null

"=== 4. PC ip (api) ==="
$pca = Do1 'set_port_ip' @{device = 'PC-A'; port = 'FastEthernet0'; ip = '192.168.1.2'; subnet_mask = '255.255.255.0'; gateway = '192.168.1.1'; dhcp = $false}
"PC-A: $(ConvertTo-Json $pca -Compress)"
$pca = Do1 'set_port_power' @{device = 'PC-A'; port = 'FastEthernet0'; power = $true}
"PC-A power: $(ConvertTo-Json $pca -Compress)"
$pcb = Do1 'set_port_ip' @{device = 'PC-B'; port = 'FastEthernet0'; ip = '192.168.2.2'; subnet_mask = '255.255.255.0'; gateway = '192.168.2.1'; dhcp = $false}
"PC-B: $(ConvertTo-Json $pcb -Compress)"
$pcb = Do1 'set_port_power' @{device = 'PC-B'; port = 'FastEthernet0'; power = $true}
"PC-B power: $(ConvertTo-Json $pcb -Compress)"

"=== 5. cables (auto_connect = live link) ==="
$c1 = Do1 'auto_connect' @{device1 = $rt; device2 = 'PC-A'}
"PC-A: $(ConvertTo-Json $c1 -Compress)"
$c2 = Do1 'auto_connect' @{device1 = $rt; device2 = 'PC-B'}
"PC-B: $(ConvertTo-Json $c2 -Compress)"

"=== 6. verify ==="
foreach ($q in @(
        @{device = 'PC-A'; port = 'FastEthernet0'},
        @{device = 'PC-B'; port = 'FastEthernet0'},
        @{device = $rt; port = 'FastEthernet0/0'},
        @{device = $rt; port = 'FastEthernet1/0'})) {
    $r = Do1 'port_config' $q
    "  $(ConvertTo-Json $r -Compress)"
}
"  links: $((Do1 'get_link_count' @{} | ConvertTo-Json -Compress))"
$dl = Do1 'list_devices' @{}
"  devices($($dl.count)): " + (($dl.devices | ForEach-Object { "$($_.name)/$($_.model)" }) -join ', ')

"=== 7. show ip int brief (typed) ==="
Type1 $rt 'show ip interface brief' 'brief' | Out-Null
DrainMore $rt