@echo off
echo Stopping all .NET and Flutter processes...

REM Tắt toàn bộ tiến trình dotnet đang chạy
taskkill /f /im dotnet.exe

REM Tắt toàn bộ tiến trình dart/flutter đang chạy
taskkill /f /im dart.exe

echo Done! All processes have been killed.
pause