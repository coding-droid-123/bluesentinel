@echo off
echo ====================================
echo   BlueSentinel - Starting Services
echo ====================================

echo [1/3] Starting Backend (port 8000)...
cd /d "%~dp0backend"
start "BlueSentinel Backend" cmd /k "venv\Scripts\python.exe -m uvicorn main:app --host 127.0.0.1 --port 8000"

echo [2/3] Starting Ocean Depth Service (port 8001)...
cd /d "%~dp0ocean_depth_service"
start "Ocean Depth Service" cmd /k ".venv\Scripts\python.exe -m uvicorn main:app --host 127.0.0.1 --port 8001"

echo [3/3] Starting Frontend (port 5173)...
cd /d "%~dp0frontend"
start "BlueSentinel Frontend" cmd /k "npm run dev"

echo.
echo ====================================
echo   All services started!
echo   Backend:       http://localhost:8000
echo   Backend Docs:  http://localhost:8000/docs
echo   Ocean Depth:   http://localhost:8001
echo   Frontend:      http://localhost:5173
echo ====================================
pause
