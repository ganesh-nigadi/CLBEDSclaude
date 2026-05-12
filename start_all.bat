@echo off
setlocal EnableDelayedExpansion
set "ROOTDIR=%~dp0"

echo ============================================
echo  CL-BEDS  Start Everything
echo ============================================
echo.

py -3.11 --version >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    python --version >nul 2>&1
    if %ERRORLEVEL% NEQ 0 (
        echo [ERROR] Python not found. Run check_prerequisites.bat first.
        pause
        exit /b 1
    )
)

node --version >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Node.js not found. Run check_prerequisites.bat first.
    pause
    exit /b 1
)

if not exist "%ROOTDIR%.db_setup_done" (
    echo [INFO] Database not set up yet. Running setup now...
    echo.
    call "%ROOTDIR%setup_database.bat"
)

echo [OK] Prerequisites verified.
echo.

echo Opening Backend window...
start "CL-BEDS Backend" cmd /k "cd /d "%ROOTDIR%" && call start_backend.bat"

echo Waiting 15 seconds for backend to start and create tables...
timeout /t 15 /nobreak >nul

echo Opening Frontend window...
start "CL-BEDS Frontend" cmd /k "cd /d "%ROOTDIR%" && call start_frontend.bat"

echo.
echo ============================================
echo  Both windows are opening.
echo.
echo  Wait for backend to show:
echo    All tables created/verified
echo    RoBERTa emotion model ready
echo    Application startup complete.
echo.
echo  Then wait for frontend to show:
echo    Local: http://localhost:5173/
echo.
echo  Steps:
echo    1. Open http://localhost:5173 in Chrome
echo    2. Register your account
echo    3. Run agent\start_agent.bat in a 3rd window
echo ============================================
echo.
pause

