@echo off
setlocal EnableDelayedExpansion

REM FIX: Capture path immediately before anything else.
REM      Parentheses in folder names break delayed expansion otherwise.
set "ROOTDIR=%~dp0"

echo ============================================
echo  CL-BEDS Backend
echo ============================================
echo.

cd /d "%ROOTDIR%backend"
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Could not find backend folder.
    pause
    exit /b 1
)

REM -- Step 1: PostgreSQL check --------------------------------
echo [1/6] Checking PostgreSQL...
set PG_RUNNING=0
sc query postgresql-x64-17 2>nul | find "RUNNING" >nul 2>&1
if not errorlevel 1 set PG_RUNNING=1
sc query postgresql-x64-16 2>nul | find "RUNNING" >nul 2>&1
if not errorlevel 1 set PG_RUNNING=1
sc query postgresql-x64-15 2>nul | find "RUNNING" >nul 2>&1
if not errorlevel 1 set PG_RUNNING=1
sc query postgresql 2>nul | find "RUNNING" >nul 2>&1
if not errorlevel 1 set PG_RUNNING=1
if "%PG_RUNNING%"=="1" (
    echo [OK] PostgreSQL running.
) else (
    echo [WARN] PostgreSQL not detected. Run setup_database.bat first.
)

REM -- Step 2: Redis check -------------------------------------
echo [2/6] Checking Redis...
set REDIS_RUNNING=0
redis-cli ping >nul 2>&1
if not errorlevel 1 set REDIS_RUNNING=1
sc query Memurai 2>nul | find "RUNNING" >nul 2>&1
if not errorlevel 1 set REDIS_RUNNING=1
sc query Redis 2>nul | find "RUNNING" >nul 2>&1
if not errorlevel 1 set REDIS_RUNNING=1
if "%REDIS_RUNNING%"=="1" (
    echo [OK] Redis running.
) else (
    echo [WARN] Redis not running. Some features may be limited.
)

REM -- Step 3: Python venv -------------------------------------
echo [3/6] Checking Python environment...
if exist "venv\Scripts\activate.bat" goto :already_installed

echo.
echo First-time setup: installing Python packages.
echo This takes 15-20 minutes and only runs ONCE.
echo.

py -3.11 -m venv venv
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Python 3.11 not found.
    echo         Download: https://www.python.org/downloads/release/python-3119/
    pause
    exit /b 1
)

call venv\Scripts\activate.bat

python -m pip install --upgrade pip --quiet

echo [3a/6] Web framework...
pip install fastapi==0.115.0 "uvicorn[standard]==0.32.0" websockets==13.1 python-multipart==0.0.12 --quiet
if %ERRORLEVEL% NEQ 0 ( echo [ERROR] Web framework failed & pause & exit /b 1 )

echo [3b/6] Database...
pip install pydantic==2.9.2 pydantic-settings==2.6.0 sqlmodel==0.0.22 "sqlalchemy[asyncio]==2.0.36" asyncpg==0.30.0 alembic==1.14.0 --quiet
if %ERRORLEVEL% NEQ 0 ( echo [ERROR] Database drivers failed & pause & exit /b 1 )

echo [3c/6] Auth and HTTP...
pip install "python-jose[cryptography]==3.3.0" passlib==1.7.4 bcrypt==4.2.1 --quiet
pip install redis==5.2.0 aiohttp==3.11.9 httpx==0.27.2 --quiet
pip install python-dotenv==1.0.1 orjson==3.10.11 --quiet
if %ERRORLEVEL% NEQ 0 ( echo [ERROR] Auth/HTTP failed & pause & exit /b 1 )

echo [3d/6] Machine learning...
pip install numpy==1.26.4 pandas==2.2.3 scipy==1.14.1 scikit-learn==1.5.2 --quiet
pip install transformers==4.46.3 tokenizers==0.20.3 accelerate==1.1.1 sentencepiece==0.2.0 --quiet
pip install shap==0.46.0 --quiet
if %ERRORLEVEL% NEQ 0 ( echo [ERROR] ML packages failed & pause & exit /b 1 )

echo [3e/6] Agent packages...
pip install pynput==1.7.7 --quiet

echo [3f/6] PyTorch CPU (large ~800MB, please wait)...
pip install torch torchvision --index-url https://download.pytorch.org/whl/cpu --quiet
if %ERRORLEVEL% NEQ 0 ( echo [ERROR] PyTorch failed & pause & exit /b 1 )

echo.
echo [OK] All packages installed.
echo.
goto :train

:already_installed
echo [OK] Python venv exists. Skipping install.
call venv\Scripts\activate.bat

REM -- Step 4: Train ML model ----------------------------------
:train
echo [4/6] Checking ML model...
if exist "%ROOTDIR%ml_models\sklearn_model.pkl" (
    echo [OK] Model already trained.
    goto :checkenv
)
echo Training burnout model (runs ONCE, ~60 seconds)...
python "%ROOTDIR%ml_models\train_fusion_model.py" --synthetic 10000 --output "%ROOTDIR%ml_models"
if %ERRORLEVEL% NEQ 0 (
    echo [WARN] Model training failed. Heuristic fallback will be used.
)

REM -- Step 5: .env check --------------------------------------
:checkenv
echo [5/6] Checking .env...
if not exist ".env" (
    if exist ".env.example" (
        copy ".env.example" ".env" >nul
        echo [OK] .env created from .env.example.
    ) else (
        echo [WARN] No .env found. Using built-in defaults.
    )
) else (
    echo [OK] .env found.
)

REM -- Step 6: Start -------------------------------------------
echo [6/6] Starting backend...
echo.
echo ============================================
echo  CL-BEDS Backend running
echo  API    : http://localhost:8000
echo  Docs   : http://localhost:8000/docs
echo  Health : http://localhost:8000/health
echo  Press Ctrl+C to stop
echo ============================================
echo.

uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload

echo.
echo Backend stopped.
pause

