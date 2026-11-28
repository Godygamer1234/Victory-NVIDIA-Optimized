@echo off
setlocal
cd /d "%~dp0"
where cargo >nul 2>&1 || (
  echo Install Rust via rustup and Visual Studio Build Tools with Desktop development with C++ first.
  pause
  exit /b 1
)
cargo build --release --locked -p victory --target x86_64-pc-windows-msvc
if errorlevel 1 (
  echo Build failed. No new executable was published.
  pause
  exit /b 1
)
copy /y "target\x86_64-pc-windows-msvc\release\victory.exe" "victory.exe" >nul
if errorlevel 1 exit /b 1
if not exist "target\release" mkdir "target\release"
copy /y "victory.exe" "target\release\victory.exe" >nul
if errorlevel 1 exit /b 1
echo Built victory.exe. Back up the previous exe and copy this one beside your game executable.
pause
