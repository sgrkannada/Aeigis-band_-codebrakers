# 🏥 Seizure Detection System - Quick Overview

This is a complete AI-powered seizure detection system, including a Python backend (for Raspberry Pi) and a Flutter mobile application. It's designed for real-time monitoring and comprehensive emergency response.

---

## ✨ Key Features

-   **Real-time Monitoring**: Live ECG and accelerometer data on the mobile app.
-   **AI-Powered Detection**: Machine learning model for seizure prediction.
-   **Full Emergency Response**:
    -   **Loud Audio Alarm** 🔊
    -   **Maximum Volume Control** (auto-set to 100%)
    -   **Flashlight Flashing** (SOS pattern) 🔦
    -   **Phone Vibration** 📱
    -   **20-Second Auto-Call Timer** ⏱️
    -   **Realistic Emergency Call UI** with doctor's name, number, duration timer, and AI conversation.
    -   **STOP** and **CALL NOW** buttons.
-   **Demo Mode**: Easily simulate seizures with a simple button click in the app or 'S' key in the backend.
-   **Online/Offline Status**: Real-time connection monitoring between app and backend.
-   **User Settings**: Customizable emergency contacts and alert preferences.

---

## 🚀 Quick Start Guide

Follow these steps to get the system up and running for a demo:

### Step 1: Start the Backend (Demo Mode)

Open a terminal or command prompt, navigate to the `raspberry_pi` directory, and run:

```bash
cd EC_hackthon/seizure_detection/raspberry_pi
python demo_detection.py
```

**Important:** Note the IP address displayed in the terminal (e.g., `192.168.1.100:5000`). You will need this for the Flutter app.

---

### Step 2: Start the Flutter Mobile App

Open another terminal or command prompt, navigate to the `flutter_app` directory, and run:

```bash
cd EC_hackthon/seizure_detection/flutter_app
flutter pub get
flutter run
```

---

### Step 3: Connect the App & Trigger a Seizure

1.  **In the Flutter app**:
    *   Navigate to the "Connect" screen.
    *   Enter the IP address (e.g., `192.168.1.100:5000`) noted from Step 1.
    *   Tap the **"Connect to Device"** button. The status should turn green "LIVE".

2.  **Trigger a Seizure (Two easy ways!):**
    *   **Recommended: In the Flutter app**: Go to the "Dashboard" screen. In the top right corner, tap the orange **"DEMO"** button.
    *   **Alternative: In the Python backend terminal**: Ensure the terminal running `demo_detection.py` is active, and press the **'S' key**.

3.  **Observe the Emergency Response**:
    *   The phone's volume will go to **MAXIMUM**.
    *   A **loud alarm** will play (or system beep if custom sound is not set).
    *   The **flashlight** will flash in an SOS pattern.
    *   The phone will **vibrate continuously**.
    *   An **emergency dialog** will appear with a **20-second countdown timer**.

4.  **Experience the Auto-Call**:
    *   If no action is taken, after 20 seconds, the app will automatically transition to a **realistic emergency call screen**.
    *   This screen simulates a call to a doctor, showing:
        *   A "Connected" status.
        *   A **running call duration timer** (e.g., `00:05`, `00:06`).
        *   A simulated **AI conversation** with the doctor.
    *   You can manually **"End Call"** or let the conversation complete.

---

## 🚦 Troubleshooting

-   **Backend won't start**: Ensure Python 3 is installed and you are in the `raspberry_pi` directory. Run `python create_demo_model.py` first if `model.pkl` or `scaler.pkl` are missing.
-   **App won't connect**: Verify the IP address is correct and the backend is running. Ensure both devices are on the same Wi-Fi network and firewalls allow traffic on port `5000`.
-   **'S' key doesn't trigger**: Make sure the backend terminal is focused.
-   **No alarm/flashlight**: Check app permissions (audio, camera) and ensure phone is not in silent/do-not-disturb mode.

---

## 📚 Further Documentation

For more detailed information, advanced usage, and development guides, please refer to:
-   `IMPLEMENTATION_COMPLETE.md`
-   `QUICK_START_GUIDE.md`
-   `FEATURES_SUMMARY.txt`
-   `TROUBLESHOOTING_SOS.md`

---

**Version:** 2.0.0  
**Status:** ✅ PRODUCTION READY