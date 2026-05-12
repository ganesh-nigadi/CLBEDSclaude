@echo off
setlocal EnableDelayedExpansion
set "ROOTDIR=%~dp0"

echo ============================================
echo  CL-BEDS  Prerequisite Checker
echo ============================================
echo.

set ALL_OK=1

echo [1/6] Python 3.11...
py -3.11 --version >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo   [X] Python 3.11 NOT FOUND
    echo       https://www.python.org/downloads/release/python-3119/
    echo       Tick "Add Python to PATH" during install
    set ALL_OK=0
) else (
    for /f "tokens=*" %%V in ('py -3.11 --version 2^>^&1') do echo   [OK] %%V
)

echo.
echo [2/6] Node.js...
node --version >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo   [X] Node.js NOT FOUND
    echo       https://nodejs.org/  (choose LTS)
    set ALL_OK=0
) else (
    for /f "tokens=*" %%V in ('node --version 2^>^&1') do echo   [OK] Node.js %%V
    for /f "tokens=*" %%V in ('npm --version 2^>^&1') do echo   [OK] npm %%V
)

echo.
echo [3/6] PostgreSQL...
set PSQL_FOUND=0
where psql >nul 2>&1
if not errorlevel 1 set PSQL_FOUND=1
if exist "C:\Program Files\PostgreSQL\17\bin\psql.exe" set PSQL_FOUND=1
if exist "C:\Program Files\PostgreSQL\16\bin\psql.exe" set PSQL_FOUND=1
if exist "C:\Program Files\PostgreSQL\15\bin\psql.exe" set PSQL_FOUND=1
if "!PSQL_FOUND!"=="0" (
    echo   [X] PostgreSQL NOT FOUND
    echo       https://www.postgresql.org/download/windows/
    set ALL_OK=0
) else (
    echo   [OK] PostgreSQL found
)
set PG_RUNNING=0
sc query postgresql-x64-17 2>nul | find "RUNNING" >nul 2>&1
if not errorlevel 1 set PG_RUNNING=1
sc query postgresql-x64-16 2>nul | find "RUNNING" >nul 2>&1
if not errorlevel 1 set PG_RUNNING=1
sc query postgresql 2>nul | find "RUNNING" >nul 2>&1
if not errorlevel 1 set PG_RUNNING=1
if "%PG_RUNNING%"=="1" (
    echo   [OK] PostgreSQL service: RUNNING
) else (
    echo   [X] PostgreSQL service: NOT RUNNING
    echo       Open services.msc and start PostgreSQL
    set ALL_OK=0
)

echo.
echo [4/6] Redis / Memurai...
set REDIS_OK=0
redis-cli ping >nul 2>&1
if not errorlevel 1 set REDIS_OK=1
sc query Memurai 2>nul | find "RUNNING" >nul 2>&1
if not errorlevel 1 set REDIS_OK=1
sc query Redis 2>nul | find "RUNNING" >nul 2>&1
if not errorlevel 1 set REDIS_OK=1
if "%REDIS_OK%"=="1" (
    echo   [OK] Redis: RUNNING
) else (
    echo   [X] Redis NOT RUNNING
    echo       https://www.memurai.com/get-memurai
    set ALL_OK=0
)

echo.
echo [5/6] Ollama (AI chat)...
curl -s http://localhost:11434/api/tags >nul 2>&1
if not errorlevel 1 (
    echo   [OK] Ollama: RUNNING
    curl -s http://localhost:11434/api/tags 2>nul | find "mistral" >nul 2>&1
    if not errorlevel 1 (
        echo   [OK] Mistral model: found
    ) else (
        echo   [!] Mistral not pulled. Run: ollama pull mistral
    )
) else (
    echo   [!] Ollama not running. AI chat uses template fallback.
    echo       https://ollama.com/download  then: ollama pull mistral
)

echo.
echo [6/6] curl...
curl --version >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo   [!] curl not found
) else (
    echo   [OK] curl available
)

echo.
echo ============================================
if "%ALL_OK%"=="1" (
    echo  ALL PREREQUISITES MET
    echo.
    echo  Run in order:
    echo    1. setup_database.bat  (first time only)
    echo    2. start_all.bat
    echo    3. agent\start_agent.bat
) else (
    echo  FIX ITEMS MARKED [X] ABOVE THEN RUN AGAIN
)
echo ============================================
echo.
pause

