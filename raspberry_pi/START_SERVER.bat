@echo off
REM Seizure Detection System - Simple Start Script
REM Just double-click this file to start the server!

echo.
echo ============================================================
echo          SEIZURE DETECTION SERVER - STARTING
echo ============================================================
echo.

REM Change to the script's directory
cd /d "%~dp0"

REM Start the server
echo Starting server...
echo.
python run_detection.py

REM If server exits
echo.
echo ============================================================
echo Server stopped
echo ============================================================
echo.
pause
