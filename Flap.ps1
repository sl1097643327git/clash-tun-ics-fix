# Flap.ps1 - Enable ICS, wait, then disable (flap test)
# Args: [-Delay <seconds>]

param(
    [int]$Delay = 2,
    [string]$ScriptPath = $null
)

if (-not $ScriptPath) {
    $ScriptPath = Join-Path $PSScriptRoot 'IcsShare.ps1'
}

Write-Output "[INFO] ICS flap test: enable -> $($Delay)s delay -> disable"
Write-Output ""

# Phase 1: Enable
Write-Output "=== Phase 1: Enable ==="
& $ScriptPath enable
$enableOk = $LASTEXITCODE -eq 0

Write-Output ""
Write-Output "[INFO] Waiting $($Delay) seconds..."
Start-Sleep -Seconds $Delay
Write-Output ""

# Phase 2: Disable
Write-Output "=== Phase 2: Disable ==="
& $ScriptPath disable

Write-Output ""
if ($enableOk) {
    Write-Output "[RESULT] Flap test completed: enable + $($Delay)s + disable"
} else {
    Write-Output "[WARN] Flap test completed (enable may have had issues)"
}
