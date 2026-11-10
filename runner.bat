
@echo off
TITLE Run Mentimeter - Flutter, .NET Backend and Cloudflare

REM Get the directory containing this .bat file
cd /d "%~dp0"

echo ==========================================
echo       MENTIMETER - DEVELOPMENT
echo ==========================================

REM ==========================================
REM 1. Start Flutter Web Server
REM ==========================================

echo.
echo Starting Flutter Web Server on port 5678...

start "Flutter Web" /D "%~dp0" cmd /k "flutter run -d web-server --web-hostname 127.0.0.1 --web-port 5678 --no-web-resources-cdn"

echo Waiting for Flutter Web Server...

:WAIT_FLUTTER
timeout /t 2 /nobreak >nul
powershell -NoProfile -Command "if (Test-NetConnection 127.0.0.1 -Port 5678 -InformationLevel Quiet) { exit 0 } else { exit 1 }"

if errorlevel 1 goto WAIT_FLUTTER

echo Flutter Web Server is ready!

REM ==========================================
REM 2. Start .NET Backend
REM ==========================================

echo.
echo Starting .NET Backend API on port 5180...

start "Backend API" /D "%~dp0backend" cmd /k "set ASPNETCORE_URLS=http://localhost:5180 && dotnet run --project API"

echo Waiting for Backend API...

:WAIT_API
timeout /t 2 /nobreak >nul
powershell -NoProfile -Command "if (Test-NetConnection 127.0.0.1 -Port 5180 -InformationLevel Quiet) { exit 0 } else { exit 1 }"

if errorlevel 1 goto WAIT_API

echo Backend API is ready!

REM ==========================================
REM 3. Start Flutter Android
REM ==========================================

echo.
echo Checking Android device 23090RA98G...

flutter devices | findstr /C:"23090RA98G" >nul

if %ERRORLEVEL% EQU 0 (
    echo Android device found. Starting Flutter Mobile...
    start "Flutter Mobile App" /D "%~dp0" cmd /k "flutter run -d 23090RA98G"
) else (
    echo [WARNING] Device 23090RA98G not connected.
    echo Skipping Flutter Mobile App.
)

echo.
echo ==========================================
echo All startup commands have been launched.
echo ==========================================

pause