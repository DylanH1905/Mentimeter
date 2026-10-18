@echo off
TITLE Run Flutter and .NET Backend

echo Starting .NET Backend API...
cd ./backend
start /b dotnet run --project API

echo Starting Flutter Chrome App on fixed port 5678...
cd /d ..
start /b flutter run -d chrome --web-port=5678

echo.
echo Both projects are running! Press Ctrl+C or close this window to stop them.
pause >nul