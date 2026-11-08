@echo off
TITLE Run Flutter, .NET Backend and Ngrok

REM Get the directory containing this .bat file
cd /d "%~dp0"

REM Build Flutter Web into the backend's static file directory
echo.
echo Building Flutter Web for Ngrok access...
call flutter build web --release
if errorlevel 1 (
    echo [ERROR] Flutter Web build failed.
    pause
    exit /b 1
)

if not exist "backend\Api\wwwroot" mkdir "backend\Api\wwwroot"
robocopy "build\web" "backend\Api\wwwroot" /E /NFL /NDL /NJH /NJS /NC /NS
if errorlevel 8 (
    echo [ERROR] Could not copy Flutter Web files to the backend.
    pause
    exit /b 1
)

echo ==========================================
echo       MENTIMETER - DEVELOPMENT
echo ==========================================

REM ==========================================
REM 1. Check and start Ngrok
REM ==========================================

echo.
echo Checking Ngrok...

REM Check if Ngrok process is already running
tasklist /FI "IMAGENAME eq ngrok.exe" 2>NUL | find /I "ngrok.exe" >NUL

if %ERRORLEVEL% EQU 0 (
    echo Ngrok is already running.
) else (
    echo Starting Ngrok tunnel...
    start "Ngrok Tunnel" cmd /k "ngrok http --domain archoplasmic-dentiled-toshiko.ngrok-free.dev 5180"
)

REM ==========================================
REM 2. Start .NET Backend
REM ==========================================

echo.
echo Starting .NET Backend API...

start "Backend API" cmd /k "cd /d "%~dp0backend" && dotnet run --project API"

REM ==========================================
REM 3. Start Flutter Web
REM ==========================================

echo.
echo Starting Flutter Chrome App on port 5678...

start "Flutter Web" cmd /k "cd /d "%~dp0" && flutter run -d chrome --web-port=5678 --no-web-resources-cdn"

REM ==========================================
REM 4. Check and Start Flutter Android
REM ==========================================

echo.
echo Checking Android device 23090RA98G...

flutter devices | findstr /C:"23090RA98G" >nul

if %ERRORLEVEL% EQU 0 (
    echo Android device found. Starting Flutter Mobile...
    start "Flutter Mobile App" cmd /k "cd /d "%~dp0" && flutter run -d 23090RA98G"
) else (
    echo [WARNING] Device 23090RA98G not connected.
    echo Skipping Flutter Mobile App.
)

echo.
echo ==========================================
echo All startup commands have been launched.
echo ==========================================

pause