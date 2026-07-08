# NetMonitor.ps1 - Background network health monitor
# Monitors internet connectivity. If down, runs Flap.ps1 to reset ICS.
# Startup: 20s check intervals. After recovery: 5min intervals.

param(
    [string]$LogPath = $null,
    [string]$ScriptDir = $null
)

# --- Paths ---
if (-not $ScriptDir) {
    $ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
}
$FlapScript = Join-Path $ScriptDir "Flap.ps1"
if (-not $LogPath) {
    $LogPath = Join-Path $ScriptDir "NetMonitor.log"
}

# --- Targets for network health check ---
$PingTargets = @("8.8.8.8", "1.1.1.1", "223.5.5.5")

# --- Config ---
$FastInterval = 20     # seconds - check fast when unhealthy
$SlowInterval = 300    # seconds - 5 min check when healthy
$PingCount = 2
$MaxConsecutiveFails = 10  # after this many fails, log warning but keep trying

# --- Logging ---
function Write-Log {
    param([string]$Message)
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $line = "[$timestamp] $Message"
    Write-Host $line
    try {
        Add-Content -Path $LogPath -Value $line -Encoding UTF8 -ErrorAction SilentlyContinue
    } catch { }
}

# --- Network health check ---
function Test-NetworkHealth {
    foreach ($target in $PingTargets) {
        $ok = Test-Connection -ComputerName $target -Count $PingCount -Quiet -ErrorAction SilentlyContinue
        if ($ok) {
            return $true
        }
    }
    return $false
}

# --- Startup ---
Write-Log "=== NetMonitor started ==="
Write-Log "Flap script: $FlapScript"
Write-Log "Ping targets: $($PingTargets -join ', ')"
Write-Log "Fast interval: ${FastInterval}s | Slow interval: ${SlowInterval}s"

# --- Main loop ---
$interval = $FastInterval
$consecutiveFails = 0
$lastState = $null  # $true=healthy, $false=unhealthy

while ($true) {
    $healthy = Test-NetworkHealth
    $now = Get-Date -Format "HH:mm:ss"

    # State transition logging
    if ($lastState -ne $healthy) {
        if ($healthy) {
            Write-Log "Network status: HEALTHY (was unhealthy)"
            $interval = $SlowInterval
            $consecutiveFails = 0
        } else {
            Write-Log "Network status: UNHEALTHY - ping to all targets failed"
            $interval = $FastInterval
        }
        $lastState = $healthy
    }

    if (-not $healthy) {
        $consecutiveFails++
        Write-Log "Flap attempt #$consecutiveFails - running Flap.ps1 to reset ICS..."

        if (Test-Path $FlapScript) {
            try {
                & $FlapScript -Delay 2 -ScriptPath (Join-Path $ScriptDir "IcsShare.ps1")
                Write-Log "Flap.ps1 completed (exit code: $LASTEXITCODE)"
            } catch {
                Write-Log "Flap.ps1 ERROR: $($_.Exception.Message)"
            }
        } else {
            Write-Log "ERROR: Flap.ps1 not found at $FlapScript"
        }

        # Brief wait after flap to let network stabilize
        Write-Log "Waiting 10s for network stabilization..."
        Start-Sleep -Seconds 10

        if ($consecutiveFails -ge $MaxConsecutiveFails) {
            Write-Log "WARNING: $MaxConsecutiveFails consecutive failures. Still monitoring..."
        }

        $interval = $FastInterval
    }

    # After flap recovery, ensure we're back on fast checking
    if ($healthy -and $interval -eq $FastInterval) {
        # Already handled in state transition above
    }

    # Log periodic status in slow mode
    if ($interval -eq $SlowInterval -and ($null -eq $lastState -or $lastState)) {
        # Only log every 5th slow check to keep log clean
        $r = Get-Random -Minimum 1 -Maximum 6
        if ($r -eq 1) {
            Write-Log "Monitor heartbeart - network healthy, next check in ${SlowInterval}s"
        }
    }

    Start-Sleep -Seconds $interval
}
