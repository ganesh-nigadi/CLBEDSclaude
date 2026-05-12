@echo off
setlocal EnableDelayedExpansion

set "ROOTDIR=%~dp0"

echo ============================================
echo  CL-BEDS Frontend (React Dashboard)
echo ============================================
echo.

cd /d "%ROOTDIR%frontend"
if %ERRORLEVEL% NEQ 0 goto :no_frontend

node --version >nul 2>&1
if %ERRORLEVEL% NEQ 0 goto :no_node

for /f "tokens=1" %%V in ('node --version') do set NODE_VER=%%V
echo [OK] Node.js: %NODE_VER%

if not exist "node_modules" goto :npm_install
echo [OK] npm packages: already installed.
goto :check_backend

:npm_install
echo.
echo First-time setup: npm install (30-60 seconds)...
npm install
REM npm install exits non-zero on audit warnings — check node_modules instead of ERRORLEVEL
if not exist "node_modules" goto :npm_fail
echo [OK] npm packages installed.
echo.

:check_backend
echo.
curl -s http://localhost:8000/health >nul 2>&1
if %ERRORLEVEL% NEQ 0 goto :warn_backend
echo [OK] Backend: reachable.
goto :start_dev

:warn_backend
echo [WARN] Backend not reachable at http://localhost:8000
echo        Make sure start_backend.bat is running in another window.

:start_dev
echo.
echo ============================================
echo  Starting React dashboard
echo  URL: http://localhost:5173
echo  Press Ctrl+C to stop
echo ============================================
echo.

npm run dev

echo.
echo Frontend stopped.
pause
exit /b 0

REM ── Error handlers ───────────────────────────────────────────

:no_frontend
echo [ERROR] Could not find frontend folder.
echo         Make sure you are running from inside the CL-BEDS folder.
pause
exit /b 1

:no_node
echo [ERROR] Node.js not found.
echo         Download Node.js 18+ LTS from: https://nodejs.org/
pause
exit /b 1

:npm_fail
echo [ERROR] npm install failed (node_modules folder not created).
pause
exit /b 1
