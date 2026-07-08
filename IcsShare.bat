@echo off
setlocal EnableDelayedExpansion

set "SCRIPT=%~dp0IcsShare.ps1"

if /i "%~1"=="enable" goto :run
if /i "%~1"=="disable" goto :run
echo ========================================
echo    ICS Share Tool
echo ========================================
echo.
echo  Usage: IcsShare.bat enable   -- Enable ICS sharing
echo         IcsShare.bat disable  -- Disable ICS sharing
echo.
echo ========================================
pause
goto :eof

:run
set "ACTION=%~1"

:: Self-elevate if not admin
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo [INFO] Requesting admin privileges...
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -ArgumentList '%ACTION%' -Verb RunAs" >nul 2>&1
    exit /b
)

echo.
echo ========================================
if /i "%ACTION%"=="enable" (
    echo  Enabling ICS: net0 -^> private NIC
)
if /i "%ACTION%"=="disable" (
    echo  Disabling ICS sharing
)
echo ========================================
echo.

for /f "delims=" %%a in ('powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%" "%ACTION%" 2^>^&1') do (
    set "line=%%a"
    if not "!line:[OK]!"=="!line!" (
        powershell -NoProfile -Command "Write-Host '%%a' -ForegroundColor Green"
    ) else if not "!line:[ERR]!"=="!line!" (
        powershell -NoProfile -Command "Write-Host '%%a' -ForegroundColor Red"
    ) else if not "!line:[RESULT]!"=="!line!" (
        powershell -NoProfile -Command "Write-Host '%%a' -ForegroundColor Green"
    ) else if not "!line:[WARN]!"=="!line!" (
        powershell -NoProfile -Command "Write-Host '%%a' -ForegroundColor Yellow"
    ) else if not "!line:[INFO]!"=="!line!" (
        powershell -NoProfile -Command "Write-Host '%%a' -ForegroundColor Cyan"
    ) else (
        powershell -NoProfile -Command "Write-Host '%%a'"
    )
)

echo.
echo ========================================
echo  Done. Press any key to exit...
echo ========================================
pause >nul
endlocal
exit /b
