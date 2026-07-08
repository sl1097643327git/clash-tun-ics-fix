# Clash TUN Network Fix

> Clash Verge Rev TUN: DNS resolve failed after startup, no internet.
> Manual fix: toggle ICS sharing in adapter settings. This automates it.

---

## How To Use

| Scenario | Command |
|---|---|
| One-time fix | Flap.bat |
| Auto fix on boot | install-monitor.bat [+ REBOOT] |
| Uninstall | uninstall-monitor.bat |

## Files

| File | Purpose |
|---|---|
| IcsShare.bat | Manual enable/disable ICS sharing |
| Flap.bat | One-click ICS reset (enable - wait - disable) |
| NetMonitor.ps1 | Daemon: check 20s, flap on failure, idle 5min |
| install-monitor.bat | Register startup task (SYSTEM, no login) |
| uninstall-monitor.bat | Remove startup task |

## Manual Test

```
Flap.bat       enable - wait 2s - disable
Flap.bat 10    enable - wait 10s - disable
```

**注意：必须重启才会开始监控！**

Log at NetMonitor.log

---

如果有用的话点个小星星吧 谢谢～
