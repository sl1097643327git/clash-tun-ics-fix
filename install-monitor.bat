@echo off
setlocal EnableDelayedExpansion

:: Self-elevate
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo [INFO] Admin rights needed to install scheduled task.
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs" >nul 2>&1
    exit /b
)

set "SCRIPT_DIR=%~dp0"
set "PS_SCRIPT=%SCRIPT_DIR%NetMonitor.ps1"

if not exist "%PS_SCRIPT%" (
    echo [ERR] NetMonitor.ps1 not found at %PS_SCRIPT%
    pause
    exit /b 1
)

echo ========================================
echo   Installing ICS NetMonitor
echo ========================================
echo.
echo Script: %PS_SCRIPT%
echo Task:   ICS NetMonitor (runs at system startup)
echo.

:: Remove old task if exists
schtasks /Delete /TN "ICS NetMonitor" /F >nul 2>&1

:: Create new task
schtasks /Create /SC ONSTART /TN "ICS NetMonitor" /TR "powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File \"%PS_SCRIPT%\"" /RU SYSTEM /RL HIGHEST /F

if errorlevel 1 (
    echo [ERR] Failed to create scheduled task.
) else (
    echo [OK] Scheduled task created successfully.
    echo.
    echo The monitor will start automatically at next boot.
    echo To start it now, run: powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_SCRIPT%"
)

echo.
echo ========================================
echo  Done. Press any key to exit...
echo ========================================
pause >nul
endlocal
exit /b
