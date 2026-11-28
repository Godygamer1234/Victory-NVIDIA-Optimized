@echo off
setlocal
cd /d "%~dp0"
echo 1. 4K Performance + 2x frame generation (30 rendered FPS cap)
echo 2. 4K Performance, no frame generation (benchmark)
echo 3. 4K Balanced + 2x frame generation (30 rendered FPS cap)
echo 4. Preload once, then launch mode 1
echo Q. Quit
choice /c 1234Q /n /m "Select: "
if errorlevel 5 exit /b 0
if errorlevel 4 goto preload
if errorlevel 3 (set "MODE=9") else if errorlevel 2 (set "MODE=8") else (set "MODE=7")
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\play-gta6-framegen.ps1" -Mode %MODE%
goto done
:preload
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\play-gta6-framegen.ps1" -Mode 7 -Preload
:done
pause
