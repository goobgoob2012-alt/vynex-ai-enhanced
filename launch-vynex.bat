$launchBat = @'
@echo off
setlocal

set "VYNEX_DIR=%~dp0"
if "%VYNEX_DIR:~-1%"=="\" set "VYNEX_DIR=%VYNEX_DIR:~0,-1%"
set "ELEC=%VYNEX_DIR%\node_modules\electron\dist\electron.exe"

if not exist "%ELEC%" (
    echo.
    echo  Vynex AI Enhanced not installed.
    echo  Run install-and-run.bat as Administrator first.
    echo.
    pause
    exit /b 1
)

start /B "" cmd /c "ollama serve >nul 2>&1"
timeout /t 2 /nobreak >nul
cd /d "%VYNEX_DIR%"
start "" "%ELEC%"
exit /b 0
'@

$launchBat | Out-File -FilePath "launch-vynex-ai.bat" -Encoding ASCII
Write-Host "✅ launch-vynex-ai.bat created" -ForegroundColor Green
