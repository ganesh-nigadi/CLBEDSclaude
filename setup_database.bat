@echo off
setlocal EnableDelayedExpansion
set "ROOTDIR=%~dp0"

echo ============================================
echo  CL-BEDS  Database Setup
echo  Run this ONCE on first install
echo ============================================
echo.

if exist "%ROOTDIR%.db_setup_done" (
    echo [OK] Database already set up. Skipping.
    echo      Delete .db_setup_done to re-run.
    echo.
    pause
    exit /b 0
)

REM -- Find psql -----------------------------------------------
set "PSQL=psql"
where psql >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    set "PSQL="
    if exist "C:\Program Files\PostgreSQL\17\bin\psql.exe" set "PSQL=C:\Program Files\PostgreSQL\17\bin\psql.exe"
    if exist "C:\Program Files\PostgreSQL\16\bin\psql.exe" set "PSQL=C:\Program Files\PostgreSQL\16\bin\psql.exe"
    if exist "C:\Program Files\PostgreSQL\15\bin\psql.exe" set "PSQL=C:\Program Files\PostgreSQL\15\bin\psql.exe"
    if "!PSQL!"=="" (
        echo [ERROR] psql not found.
        echo         Install PostgreSQL: https://www.postgresql.org/download/windows/
        pause
        exit /b 1
    )
    echo [OK] psql found at: !PSQL!
)

REM -- PostgreSQL service running? -----------------------------
set PG_RUNNING=0
sc query postgresql-x64-17 2>nul | find "RUNNING" >nul 2>&1
if not errorlevel 1 set PG_RUNNING=1
sc query postgresql-x64-16 2>nul | find "RUNNING" >nul 2>&1
if not errorlevel 1 set PG_RUNNING=1
sc query postgresql-x64-15 2>nul | find "RUNNING" >nul 2>&1
if not errorlevel 1 set PG_RUNNING=1
sc query postgresql 2>nul | find "RUNNING" >nul 2>&1
if not errorlevel 1 set PG_RUNNING=1
if "%PG_RUNNING%"=="0" (
    echo [ERROR] PostgreSQL is NOT running.
    echo         Open services.msc, find PostgreSQL, click Start.
    echo         Then run this file again.
    pause
    exit /b 1
)
echo [OK] PostgreSQL service: RUNNING

echo.
echo This will create:
echo   Database : clbeds_db
echo   User     : clbeds  /  Password: clbeds_pass
echo.
echo You will be asked for your postgres admin password.
echo.
pause

echo.
echo [1/4] Creating user clbeds...
"%PSQL%" -U postgres -c "DO $body$ BEGIN IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname='clbeds') THEN CREATE USER clbeds WITH PASSWORD 'clbeds_pass'; END IF; END $body$;"
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Could not create user. Check your postgres password.
    pause
    exit /b 1
)
echo [OK] User clbeds ready.

echo.
echo [2/4] Creating database clbeds_db...
"%PSQL%" -U postgres -tc "SELECT 1 FROM pg_database WHERE datname='clbeds_db'" | find "1" >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    "%PSQL%" -U postgres -c "CREATE DATABASE clbeds_db OWNER clbeds;"
    if %ERRORLEVEL% NEQ 0 (
        echo [ERROR] Could not create database.
        pause
        exit /b 1
    )
    echo [OK] Database clbeds_db created.
) else (
    echo [OK] Database clbeds_db already exists.
)

echo.
echo [3/4] Setting permissions...
"%PSQL%" -U postgres -c "GRANT ALL PRIVILEGES ON DATABASE clbeds_db TO clbeds;"
"%PSQL%" -U postgres -d clbeds_db -c "GRANT ALL ON SCHEMA public TO clbeds;"
"%PSQL%" -U postgres -d clbeds_db -c "ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO clbeds;"
"%PSQL%" -U postgres -d clbeds_db -c "ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON SEQUENCES TO clbeds;"
echo [OK] Permissions granted.

echo.
echo [4/4] Table creation info:
echo       All Python tables (users, chat_messages, burnout_predictions,
echo       journal_entries, keystroke_data, mouse_data, hrv_data) are
echo       created AUTOMATICALLY when start_backend.bat runs.
echo       No manual SQL needed.

echo. > "%ROOTDIR%.db_setup_done"

echo.
echo ============================================
echo  DONE. Database shell ready.
echo  clbeds_db   user: clbeds   port: 5432
echo.
echo  Next: run start_all.bat
echo ============================================
echo.
pause

