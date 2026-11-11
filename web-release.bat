
@echo off
TITLE Run Mentimeter - Flutter, .NET Backend and Cloudflare

REM Get the directory containing this .bat file
cd /d "%~dp0"

echo ==========================================
echo       MENTIMETER - WEB RELEASE
echo ==========================================

REM ==========================================
REM 1. Start Flutter Web Server
REM ==========================================

echo.
echo Starting Flutter Web Release Server on port 5678...

start "Flutter Web" /D "%~dp0" cmd /k "flutter build web --release --base-href / --output backend\API\wwwroot"

echo Waiting for Flutter Web Server...

:WAIT_FLUTTER
timeout /t 2 /nobreak >nul
powershell -NoProfile -Command "if (Test-NetConnection 127.0.0.1 -Port 5678 -InformationLevel Quiet) { exit 0 } else { exit 1 }"

if errorlevel 1 goto WAIT_FLUTTER

echo Flutter Web Release Server is ready!

pause