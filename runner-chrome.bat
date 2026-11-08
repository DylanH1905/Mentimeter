
@echo off
TITLE Run Flutter and .NET Backend

REM Get the directory containing this .bat file
cd /d "%~dp0"

echo Starting .NET Backend API...
start "Backend API" cmd /k "cd /d "%~dp0backend" && dotnet run --project API"

echo Starting Flutter Chrome App on port 5678...
start "Flutter Web" cmd /k "cd /d "%~dp0" && flutter run -d chrome --dart-define=ENV=local --web-port=5678 --no-web-resources-cdn"

echo.
echo Both startup commands have been launched.
pause
