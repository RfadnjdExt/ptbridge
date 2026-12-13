#requires -Version 5.1
<#
.SYNOPSIS
    Installs (or removes) autostart for the ptbridge MCP server.

.DESCRIPTION
    Registers a Scheduled Task that runs start-ptbridge.ps1 at logon for the
    current user. If task registration is denied, it falls back to a shortcut in
    the Startup folder.

    The task runs in the user's interactive session, so Packet Tracer and the
    Cloudflare connector can use the desktop and the user's environment
    (including CLOUDFLARE_API_TOKEN).

.PARAMETER Remove
    Remove the scheduled task and the Startup shortcut.

.PARAMETER StartNow
    Start the task immediately after installing, for a smoke test.

.PARAMETER UseStartupFolder
    Skip the scheduled task and install the Startup folder shortcut only.

.EXAMPLE
    .\install-ptbridge-autostart.ps1

.EXAMPLE
    .\install-ptbridge-autostart.ps1 -StartNow

.EXAMPLE
    .\install-ptbridge-autostart.ps1 -Remove
#>
[CmdletBinding()]
param(
    [switch]$Remove,
    [switch]$StartNow,
    [switch]$UseStartupFolder
)

$ErrorActionPreference = 'Stop'

$TaskName = 'ptbridge-mcp'
$StartScript = Join-Path $PSScriptRoot 'start-ptbridge.ps1'
$StartupFolder = [Environment]::GetFolderPath('Startup')
$StartupLnk = Join-Path $StartupFolder 'ptbridge-mcp.lnk'
$PowerShellExe = (Get-Command powershell.exe).Source
$PowerShellArgs = "-NoProfile -NonInteractive -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$StartScript`""

function Remove-Autostart {
    $removed = @()

    $task = Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue
    if ($task) {
        Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false
        $removed += "scheduled task '$TaskName'"
    }

    if (Test-Path -LiteralPath $StartupLnk) {
        Remove-Item -LiteralPath $StartupLnk -Force
        $removed += "startup shortcut '$StartupLnk'"
    }

    if ($removed.Count -eq 0) {
        Write-Host 'Nothing to remove.'
    } else {
        Write-Host ('Removed: ' + ($removed -join ', '))
    }
}

function Install-StartupShortcut {
    $shell = New-Object -ComObject WScript.Shell
    $shortcut = $shell.CreateShortcut($StartupLnk)
    $shortcut.TargetPath = $PowerShellExe
    $shortcut.Arguments = $PowerShellArgs
    $shortcut.WorkingDirectory = $PSScriptRoot
    $shortcut.WindowStyle = 7
    $shortcut.Description = 'Start the ptbridge MCP server at logon'
    $shortcut.Save()
    Write-Host "Startup shortcut installed: $StartupLnk"
}

if ($Remove) {
    Remove-Autostart
    exit 0
}

if (-not (Test-Path -LiteralPath $StartScript)) {
    throw "start script not found: $StartScript"
}

$installed = $false
if (-not $UseStartupFolder) {
    try {
        $action = New-ScheduledTaskAction -Execute $PowerShellExe -Argument $PowerShellArgs
        $trigger = New-ScheduledTaskTrigger -AtLogOn -User "$env:USERDOMAIN\$env:USERNAME"
        # -RandomDelay is accepted but not persisted for a logon trigger on this
        # build, so the delay is set on the CIM instance directly.
        $trigger.Delay = 'PT30S'
        $settings = New-ScheduledTaskSettingsSet `
            -AllowStartIfOnBatteries `
            -DontStopIfGoingOnBatteries `
            -StartWhenAvailable `
            -MultipleInstances IgnoreNew `
            -ExecutionTimeLimit ([TimeSpan]::Zero) `
            -RestartCount 3 `
            -RestartInterval (New-TimeSpan -Minutes 1)
        $principal = New-ScheduledTaskPrincipal -UserId "$env:USERDOMAIN\$env:USERNAME" -LogonType Interactive -RunLevel Limited

        Register-ScheduledTask `
            -TaskName $TaskName `
            -Action $action `
            -Trigger $trigger `
            -Settings $settings `
            -Principal $principal `
            -Description 'Start the ptbridge MCP server (ptmcp + Packet Tracer + Cloudflare tunnel) at logon.' `
            -Force | Out-Null

        Write-Host "Scheduled task installed: $TaskName"
        Write-Host "  action : $PowerShellExe $PowerShellArgs"
        $installed = $true
    } catch {
        Write-Warning "Scheduled task registration failed: $($_.Exception.Message)"
        Write-Host 'Falling back to the Startup folder shortcut.'
    }
}

if (-not $installed) {
    Install-StartupShortcut
}

if ($StartNow) {
    if (Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue) {
        Start-ScheduledTask -TaskName $TaskName
        Write-Host "Task '$TaskName' started. Check status with:"
        Write-Host "  powershell -NoProfile -ExecutionPolicy Bypass -File `"$StartScript`" -Status"
    } else {
        Write-Host 'No scheduled task to start; running the start script directly...'
        & $PowerShellExe -NoProfile -ExecutionPolicy Bypass -File $StartScript
    }
}
