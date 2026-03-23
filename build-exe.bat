$buildBat = @'
@echo off
setlocal enabledelayedexpansion
cd /d "%~dp0"

title Vynex AI Enhanced - Build EXE v3.3.0
echo.
echo  =========================================================
echo    VYNEX AI ENHANCED v3.3.0  --  Build Windows EXE
echo  =========================================================
echo.
echo  Working dir: %CD%
echo.

if not exist "package.json" (
    echo  [FAIL] package.json not found. Run from the vynex-ai-enhanced folder.
    pause & exit /b 1
)

where node >nul 2>&1
if %errorlevel% neq 0 (
    echo  [FAIL] Node.js not found. Run install-and-run.bat first.
    pause & exit /b 1
)
for /f "tokens=*" %%v in ('node -v 2^>nul') do echo  Node: %%v

echo.
echo  Installing packages...
call npm install
if %errorlevel% neq 0 ( echo  [FAIL] npm install & pause & exit /b 1 )
echo  [OK] Packages ready.

echo.
echo  Building EXE...
call npm run build
if %errorlevel% neq 0 ( echo  [FAIL] Build failed & pause & exit /b 1 )

echo.
echo  =========================================================
echo    BUILD COMPLETE
echo    dist\Vynex AI Enhanced Setup*.exe   (installer)
echo    dist\win-unpacked\        (portable)
echo  =========================================================
echo.
pause
'@

$buildBat | Out-File -FilePath "build-exe.bat" -Encoding ASCII
Write-Host "✅ build-exe.bat created" -ForegroundColor Green
