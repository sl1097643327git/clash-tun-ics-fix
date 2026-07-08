@echo off
setlocal EnableDelayedExpansion

:: Self-elevate
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo [INFO] Admin rights needed to remove scheduled task.
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs" >nul 2>&1
    exit /b
)

echo ========================================
echo   Uninstalling ICS NetMonitor
echo ========================================
echo.

schtasks /Delete /TN "ICS NetMonitor" /F >nul 2>&1

if errorlevel 1 (
    echo [ERR] Failed to remove scheduled task, or it doesn't exist.
) else (
    echo [OK] Scheduled task "ICS NetMonitor" removed.
    echo.
    echo The monitor will stop after the current session ends.
    echo To stop it immediately, use Task Manager to kill the PowerShell process.
)

echo.
echo ========================================
echo  Done. Press any key to exit...
echo ========================================
pause >nul
endlocal
exit /b
