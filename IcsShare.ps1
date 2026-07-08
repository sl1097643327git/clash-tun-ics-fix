# IcsShare.ps1 - ICS (Internet Connection Sharing) management
# Args: enable | disable

param([string]$Action)

$PUBLIC_NIC_NAME = 'net0'

# --- Validate args ---
if ($Action -ne 'enable' -and $Action -ne 'disable') {
    Write-Output "[ERR] Invalid argument. Usage: enable | disable"
    exit 1
}

$isEnable = ($Action -eq 'enable')

# --- Create HNetShare manager ---
try {
    $mgr = New-Object -ComObject HNetCfg.HNetShare -ErrorAction Stop
} catch {
    Write-Output "[ERR] Cannot create HNetCfg.HNetShare: $($_.Exception.Message)"
    exit 1
}

if (-not $mgr.SharingInstalled) {
    Write-Output "[ERR] Internet Connection Sharing (ICS) is not installed on this machine"
    exit 1
}

# --- Enumerate connections ---
$conns = $mgr.EnumEveryConnection
if (-not $conns -or $conns.Count -eq 0) {
    Write-Output "[ERR] No network connections found"
    exit 1
}

$publicConn = $null
$privateList = @()

$conns | ForEach-Object {
    $props = $mgr.NetConnectionProps($_)
    if ([string]::IsNullOrWhiteSpace($props.DeviceName)) { return }
    if ($props.DeviceName -match 'bluetooth') { return }

    $info = @{
        Name       = $props.Name
        DeviceName = $props.DeviceName
        Guid       = $props.Guid
        Connection = $_
    }

    if ($props.Name -eq $PUBLIC_NIC_NAME) {
        $publicConn = $info
        Write-Output "[INFO] Public NIC found: $($info.Name) (GUID=$($info.Guid))"
    } else {
        $privateList += $info
        Write-Output "[INFO] Private NIC candidate: $($info.Name) (Device=$($info.DeviceName))"
    }
}

if (-not $publicConn) {
    Write-Output "[ERR] Public NIC '$PUBLIC_NIC_NAME' not found. Check network adapter name."
    exit 1
}

if ($privateList.Count -eq 0) {
    Write-Output "[ERR] No suitable private NIC found for sharing"
    exit 1
}

# --- ENABLE ---
if ($isEnable) {
    $priv = $privateList[0]
    Write-Output "[INFO] Will share $($publicConn.Name) -> $($priv.Name)"

    # Check if already shared
    try {
        $pubCfg = $mgr.INetSharingConfigurationForINetConnection($publicConn.Connection)
        if ($pubCfg.SharingEnabled) {
            Write-Output "[WARN] ICS already active on $($publicConn.Name). Disable it first."
            exit 1
        }
    } catch { }

    # Enable private side first (1 = private)
    Write-Output "[INFO] Enabling private side sharing on $($priv.Name)..."
    try {
        $privCfg = $mgr.INetSharingConfigurationForINetConnection($priv.Connection)
        $privCfg.EnableSharing(1)
    } catch {
        Write-Output "[ERR] Failed to enable private sharing: $($_.Exception.Message)"
        exit 1
    }

    # Enable public side (0 = public)
    Write-Output "[INFO] Enabling public side sharing on $($publicConn.Name)..."
    try {
        $pubCfg = $mgr.INetSharingConfigurationForINetConnection($publicConn.Connection)
        $pubCfg.EnableSharing(0)
    } catch {
        Write-Output "[ERR] Failed to enable public sharing: $($_.Exception.Message)"
        try { $privCfg.DisableSharing() } catch { }
        exit 1
    }

    # Verify
    try {
        $verifyCfg = $mgr.INetSharingConfigurationForINetConnection($publicConn.Connection)
        if ($verifyCfg.SharingEnabled) {
            Write-Output "[OK] ICS sharing is now active: $($publicConn.Name) -> $($priv.Name)"
        } else {
            Write-Output "[WARN] ICS sharing reported as inactive after enable. Check network settings."
        }
    } catch {
        Write-Output "[WARN] Could not verify ICS state: $($_.Exception.Message)"
    }

    exit 0
}

# --- DISABLE ---
Write-Output "[INFO] Disabling ICS sharing..."
$found = $false

# Re-enumerate: COM enumerator is forward-only, consumed by first pass above
$conns = $mgr.EnumEveryConnection
$conns | ForEach-Object {
    $props = $mgr.NetConnectionProps($_)
    if ([string]::IsNullOrWhiteSpace($props.DeviceName)) { return }
    if ($props.DeviceName -match 'bluetooth') { return }

    try {
        $cfg = $mgr.INetSharingConfigurationForINetConnection($_)
        if ($cfg.SharingEnabled) {
            Write-Output "[INFO] Disabling sharing on $($props.Name)..."
            $cfg.DisableSharing()
            Write-Output "[OK] Sharing disabled on $($props.Name)"
            $found = $true
        }
    } catch {
        Write-Output "[WARN] Could not check/disable sharing on $($props.Name): $($_.Exception.Message)"
    }
}

if (-not $found) {
    Write-Output "[RESULT] No active ICS sharing found. Nothing to disable."
} else {
    Write-Output "[INFO] All ICS sharing disabled. Run 'ipconfig /renew' to restore DHCP."
}
