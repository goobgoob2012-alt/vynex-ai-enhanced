$installBat = @'
@echo off
setlocal enabledelayedexpansion
title Vynex AI Enhanced Installer v3.3.0
color 0B
cls

echo.
echo  =========================================================
echo    VYNEX AI ENHANCED v3.3.0  --  Smart Installer
echo  =========================================================
echo.
echo  Installs: Node.js, Ollama, AI models, enhanced packages
echo  Features: Auto-updates, Self-healing, Performance monitoring
echo  Your chats are encrypted and saved automatically
echo.
echo  Press any key to begin...
pause >nul

net session >nul 2>&1
if %errorlevel% neq 0 (
    echo  [!] Needs Administrator - right-click, Run as administrator.
    pause & exit /b 1
)

set "VYNEX_DIR=%~dp0"
if "%VYNEX_DIR:~-1%"=="\" set "VYNEX_DIR=%VYNEX_DIR:~0,-1%"
set "ELEC=%VYNEX_DIR%\node_modules\electron\dist\electron.exe"
set "TMPDIR=%TEMP%\vynex-enhanced-install"

if not exist "%TMPDIR%" mkdir "%TMPDIR%"

cd /d "%VYNEX_DIR%"
echo.
echo  Working dir: %VYNEX_DIR%
echo.

echo =========================================================
echo  STEP 1/5 -- Node.js
echo =========================================================
where node >nul 2>&1
if %errorlevel% equ 0 (
    for /f "tokens=*" %%v in ('node -v 2^>nul') do echo  [SKIP] Node.js: %%v
) else (
    echo  [ ... ] Downloading Node.js 20 LTS...
    set "NODE_URL=https://nodejs.org/dist/v20.11.0/node-v20.11.0-x64.msi"
    set "NODE_MSI=%TMPDIR%\node.msi"
    powershell -NoProfile -ExecutionPolicy Bypass -Command "(New-Object Net.WebClient).DownloadFile('!NODE_URL!','!NODE_MSI!')"
    if not exist "!NODE_MSI!" (
        echo  [FAIL] Download failed. Get Node.js from https://nodejs.org
        pause & exit /b 1
    )
    msiexec /i "!NODE_MSI!" /quiet /norestart
    echo  [OK] Node.js installed
)

echo.
echo =========================================================
echo  STEP 2/5 -- Ollama
echo =========================================================
where ollama >nul 2>&1
if %errorlevel% equ 0 (
    echo  [SKIP] Ollama already installed
) else (
    echo  [ ... ] Downloading Ollama...
    set "OLLAMA_URL=https://ollama.com/download/OllamaSetup.exe"
    set "OLLAMA_EXE=%TMPDIR%\OllamaSetup.exe"
    powershell -NoProfile -ExecutionPolicy Bypass -Command "(New-Object Net.WebClient).DownloadFile('!OLLAMA_URL!','!OLLAMA_EXE!')"
    if not exist "!OLLAMA_EXE!" (
        echo  [FAIL] Download failed. Get Ollama from https://ollama.com
        pause & exit /b 1
    )
    "!OLLAMA_EXE!" /S
    timeout /t 5 /nobreak >nul
    echo  [OK] Ollama installed
)

echo.
echo =========================================================
echo  STEP 3/5 -- AI Model
echo =========================================================
start /B "" cmd /c "ollama serve >nul 2>&1"
timeout /t 5 /nobreak >nul
if not defined USE_MODEL set "USE_MODEL=llama3.2:3b"
echo  Model: %USE_MODEL%
echo  Pulling model (instant if already downloaded)...
ollama pull %USE_MODEL%
if %errorlevel% neq 0 (
    echo  [!] Model pull failed. Get it later from Models panel.
) else (
    echo  [OK] Model ready
)

echo.
echo =========================================================
echo  STEP 4/5 -- Enhanced Packages
echo =========================================================
cd /d "%VYNEX_DIR%"

taskkill /f /im electron.exe >nul 2>&1
taskkill /f /im "Vynex AI.exe" >nul 2>&1
taskkill /f /im "Vynex AI Enhanced.exe" >nul 2>&1
timeout /t 2 /nobreak >nul

echo  [ ... ] Installing enhanced packages...
call npm install
if %errorlevel% neq 0 (
    echo  [FAIL] npm install failed
    pause & exit /b 1
)
echo  [OK] Enhanced packages installed

echo.
echo =========================================================
echo  STEP 5/5 -- Enhanced Shortcuts
echo =========================================================

if exist "%USERPROFILE%\Desktop\Vynex AI.lnk" del /f /q "%USERPROFILE%\Desktop\Vynex AI.lnk" >nul 2>&1
if exist "%USERPROFILE%\Desktop\Vynex AI Enhanced.lnk" del /f /q "%USERPROFILE%\Desktop\Vynex AI Enhanced.lnk" >nul 2>&1
if exist "%APPDATA%\Microsoft\Windows\Start Menu\Programs\Vynex AI.lnk" del /f /q "%APPDATA%\Microsoft\Windows\Start Menu\Programs\Vynex AI.lnk" >nul 2>&1
if exist "%APPDATA%\Microsoft\Windows\Start Menu\Programs\Vynex AI Enhanced.lnk" del /f /q "%APPDATA%\Microsoft\Windows\Start Menu\Programs\Vynex AI Enhanced.lnk" >nul 2>&1

set "ICON=%VYNEX_DIR%\assets\icon.ico"
set "SHORTCUT=%USERPROFILE%\Desktop\Vynex AI Enhanced.lnk"
set "STARTMENU=%APPDATA%\Microsoft\Windows\Start Menu\Programs\Vynex AI Enhanced.lnk"

powershell -NoProfile -ExecutionPolicy Bypass -Command "$ws=New-Object -ComObject WScript.Shell; $s=$ws.CreateShortcut('%SHORTCUT%'); $s.TargetPath='%VYNEX_DIR%\launch-vynex-ai.bat'; $s.WorkingDirectory='%VYNEX_DIR%'; $s.Description='Vynex AI Enhanced v3.3.0'; $s.WindowStyle=7; if(Test-Path '%ICON%'){$s.IconLocation='%ICON%'}else{$s.IconLocation='shell32.dll,13'}; $s.Save()" >nul 2>&1
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ws=New-Object -ComObject WScript.Shell; $s=$ws.CreateShortcut('%STARTMENU%'); $s.TargetPath='%VYNEX_DIR%\launch-vynex-ai.bat'; $s.WorkingDirectory='%VYNEX_DIR%'; $s.Description='Vynex AI Enhanced v3.3.0'; $s.WindowStyle=7; if(Test-Path '%ICON%'){$s.IconLocation='%ICON%'}else{$s.IconLocation='shell32.dll,13'}; $s.Save()" >nul 2>&1

if exist "%SHORTCUT%" (echo  [OK] Desktop shortcut) else (echo  [!] Shortcut failed - use launch-vynex-ai.bat)
if exist "%STARTMENU%" echo  [OK] Start Menu shortcut

echo.
echo =========================================================
echo   VYNEX AI ENHANCED v3.3.0 INSTALLED
echo =========================================================
echo.
echo  Launch:  Double-click "Vynex AI Enhanced" on Desktop
echo       or: launch-vynex-ai.bat
echo.
echo  Launching now...
timeout /t 2 /nobreak >nul

if exist "%ELEC%" (
    start "" "%ELEC%" "%VYNEX_DIR%"
) else (
    echo  [!] Use launch-vynex-ai.bat to start.
)

if exist "%TMPDIR%" rmdir /s /q "%TMPDIR%" >nul 2>&1
exit /b 0
'@

$installBat | Out-File -FilePath "install-and-run.bat" -Encoding ASCII
Write-Host "✅ install-and-run.bat created" -ForegroundColor Green
