@echo off
setlocal EnableDelayedExpansion

set "SCRIPT=%~dp0Flap.ps1"
set "DELAY=%~1"
if "%DELAY%"=="" set "DELAY=2"

:: Validate delay is a positive integer
echo !DELAY!| findstr /r "^[0-9][0-9]*$" >nul
if errorlevel 1 (
    echo Usage: Flap.bat [delay_seconds]
    echo   delay_seconds is optional, default 2.
    pause
    exit /b 1
)

:: Self-elevate if not admin
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo [INFO] Requesting admin privileges...
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -ArgumentList '%DELAY%' -Verb RunAs" >nul 2>&1
    exit /b
)

echo ========================================
echo   ICS Flap Test: enable ^> %DELAY%s ^> disable
echo ========================================
echo.

for /f "delims=" %%a in ('powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%" "-Delay" "%DELAY%" 2^>^&1') do (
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
