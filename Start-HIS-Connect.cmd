@echo off
setlocal
cd /d "%~dp0"
title HIS Connect 3.11.6

if not exist "%~dp0node.exe" (
  echo Missing bundled Node.js runtime: node.exe
  pause
  exit /b 1
)
if not exist "%~dp0app\app.js" (
  echo Missing application build: app\app.js
  pause
  exit /b 1
)
if not exist "%~dp0config" (
  echo Missing configuration file: config
  pause
  exit /b 1
)
if not exist "%~dp0node_modules\knex\package.json" (
  echo Missing application dependencies: node_modules
  pause
  exit /b 1
)
if not exist "%~dp0vc_redist.x64.exe" (
  echo Missing Microsoft Visual C++ x64 runtime installer.
  pause
  exit /b 1
)

reg query "HKLM\SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\x64" /v Installed 2>nul | findstr /C:"0x1" >nul
if errorlevel 1 (
  if /I "%~1"=="/check" (
    echo Microsoft Visual C++ x64 runtime is not installed yet.
    exit /b 2
  )
  echo Installing the Microsoft Visual C++ x64 runtime. Approve the Windows prompt if shown.
  start /wait "" "%~dp0vc_redist.x64.exe" /install /quiet /norestart
  set "REDIST_EXIT_CODE=%ERRORLEVEL%"
  if not "%REDIST_EXIT_CODE%"=="0" if not "%REDIST_EXIT_CODE%"=="3010" (
    echo Microsoft Visual C++ runtime installation failed with code %REDIST_EXIT_CODE%.
    pause
    exit /b %REDIST_EXIT_CODE%
  )
)

if /I "%~1"=="/check" (
  echo Package checks passed. HIS Connect was not started.
  exit /b 0
)

echo Starting HIS Connect 3.11.6...
echo Keep this window open while HIS Connect is running.
echo Press Ctrl+C to stop it.
echo.
"%~dp0node.exe" "%~dp0app\app.js"
set "APP_EXIT_CODE=%ERRORLEVEL%"

echo.
echo HIS Connect stopped with exit code %APP_EXIT_CODE%.
pause
exit /b %APP_EXIT_CODE%
