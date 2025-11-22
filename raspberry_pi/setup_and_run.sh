#!/bin/bash
# Seizure Detection System - Complete Setup and Run Script
# This script installs dependencies, creates demo model, and starts the server

echo "============================================================"
echo "   SEIZURE DETECTION SYSTEM - AUTOMATIC SETUP"
echo "============================================================"
echo ""

# Check if Python is installed
if ! command -v python3 &> /dev/null; then
    echo "ERROR: Python 3 is not installed"
    echo "Please install Python 3.8+ from your package manager"
    echo "  Ubuntu/Debian: sudo apt-get install python3 python3-pip"
    echo "  macOS: brew install python3"
    exit 1
fi

echo "[1/4] Python detected"
python3 --version
echo ""

# Check if pip is installed
if ! command -v pip3 &> /dev/null; then
    echo "ERROR: pip3 is not installed"
    echo "  Ubuntu/Debian: sudo apt-get install python3-pip"
    echo "  macOS: python3 -m ensurepip"
    exit 1
fi

# Install required packages
echo "[2/4] Installing required Python packages..."
echo "This may take a few minutes..."
echo ""

pip3 install numpy pandas scikit-learn flask flask-cors --quiet
if [ $? -ne 0 ]; then
    echo "WARNING: Some packages may have failed to install"
    echo "Trying without --quiet flag..."
    pip3 install numpy pandas scikit-learn flask flask-cors
fi

echo ""
echo "Done installing packages!"
echo ""

# Create demo model if it doesn't exist
if [ ! -f "model.pkl" ]; then
    echo "[3/4] Creating demo model..."
    python3 create_demo_model.py
    if [ $? -ne 0 ]; then
        echo "ERROR: Failed to create demo model"
        exit 1
    fi
else
    echo "[3/4] Model already exists, skipping creation"
fi
echo ""

# Start the server
echo "[4/4] Starting detection server..."
echo ""
echo "============================================================"
echo "                   SERVER STARTING"
echo "============================================================"
echo ""
echo "The server will display its IP address."
echo "Use this IP in your Flutter app to connect."
echo ""
echo "Press Ctrl+C to stop the server"
echo ""
echo "============================================================"
echo ""

python3 run_detection.py

# If server exits
echo ""
echo "============================================================"
echo "Server stopped"
echo "============================================================"
