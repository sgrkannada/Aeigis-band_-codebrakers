@echo off
REM Seizure Detection System - Complete Setup and Run Script
REM This script installs dependencies, creates demo model, and starts the server

echo ============================================================
echo    SEIZURE DETECTION SYSTEM - AUTOMATIC SETUP
echo ============================================================
echo.

REM Check if Python is installed
python --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Python is not installed or not in PATH
    echo Please install Python 3.8+ from https://www.python.org/
    pause
    exit /b 1
)

echo [1/4] Python detected
python --version
echo.

REM Install required packages
echo [2/4] Installing required Python packages...
echo This may take a few minutes...
echo.
pip install numpy pandas scikit-learn flask flask-cors --quiet
if errorlevel 1 (
    echo WARNING: Some packages may have failed to install
    echo Trying without --quiet flag...
    pip install numpy pandas scikit-learn flask flask-cors
)
echo.
echo Done installing packages!
echo.

REM Create demo model if it doesn't exist
if not exist "model.pkl" (
    echo [3/4] Creating demo model...
    python create_demo_model.py
    if errorlevel 1 (
        echo ERROR: Failed to create demo model
        pause
        exit /b 1
    )
) else (
    echo [3/4] Model already exists, skipping creation
)
echo.

REM Start the server
echo [4/4] Starting detection server...
echo.
echo ============================================================
echo                   SERVER STARTING
echo ============================================================
echo.
echo The server will display its IP address.
echo Use this IP in your Flutter app to connect.
echo.
echo Press Ctrl+C to stop the server
echo.
echo ============================================================
echo.

python run_detection.py

REM If server exits
echo.
echo ============================================================
echo Server stopped
echo ============================================================
pause
