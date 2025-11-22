# 🚀 QUICK START GUIDE - Seizure Detection System

## ⚡ Get Started in 3 Steps

### Step 1: Start the Backend (Demo Mode)

```bash
cd raspberry_pi
python demo_detection.py
```

**You should see:**
```
================================================================================
PROFESSIONAL SEIZURE DETECTION SYSTEM - DEMO MODE
================================================================================

[MODE] SIMULATION (No hardware required)
[AI] Machine Learning Detection
[PRO] Enterprise-grade logging & monitoring
[API] REST API for Flutter app integration

Configuration:
  * Analysis Window: 15 seconds
  * Samples per Window: 150

================================================================================
MOBILE APP CONNECTION
================================================================================

[IP] Enter this IP in your Flutter app:
  +----------------------------+
  |     192.168.1.100:5000     |
  +----------------------------+

Keyboard listener started - Press 'S' key to trigger manual seizure alert
```

**Note the IP address shown!** You'll need it for the app.

---

### Step 2: Start the Flutter App

```bash
cd flutter_app
flutter pub get
flutter run
```

Or for release build:
```bash
flutter build apk --release
```

---

### Step 3: Connect & Test

1. **In the Flutter app:**
   - Enter the IP address from Step 1 (e.g., `192.168.1.100:5000`)
   - Tap "Connect"
   - Wait for connection success

2. **Trigger a seizure (Demo):**
   - Go back to the Python terminal
   - Press the **'S' key**
   - Watch the emergency response activate!

3. **What happens next:**
   - ✅ Phone volume goes to MAXIMUM
   - ✅ Loud alarm starts playing
   - ✅ Flashlight starts flashing
   - ✅ Phone vibrates continuously
   - ✅ Emergency dialog appears
   - ✅ **20-second countdown timer starts**
   - ✅ After 20 seconds → Auto-calls emergency contact
   - ✅ Realistic phone call UI shows

---

## 🎯 Testing the Emergency Features

### Test 1: Full Auto-Call Flow
1. Press 'S' in backend terminal
2. Watch countdown: 20... 19... 18...
3. Wait 20 seconds
4. ✅ App automatically navigates to emergency call screen
5. ✅ Shows realistic calling UI with timer

### Test 2: Manual Call
1. Press 'S' in backend terminal
2. In the app dialog, tap **"CALL NOW"**
3. ✅ Immediately goes to emergency call screen

### Test 3: Cancel Alert
1. Press 'S' in backend terminal
2. In the app dialog, tap **"STOP"**
3. ✅ All alarms stop
4. ✅ Volume restored
5. ✅ Dialog dismissed

---

## 📱 App Features to Explore

### Dashboard Screen
- Real-time ECG chart
- Accelerometer data
- Current heart rate
- Alert status
- Emergency button

### Emergency Dialog (When Seizure Detected)
```
┌─────────────────────────────────────┐
│  🚨 SEIZURE DETECTED!               │
│                                     │
│  Emergency response activated:      │
│  🔊 Emergency alarm at max volume   │
│  📱 Phone vibrating continuously    │
│  🔦 Flashlight flashing SOS         │
│                                     │
│  ┌─────────────────────────────┐   │
│  │      ⏱️                      │   │
│  │  AUTO-CALLING IN:            │   │
│  │        15                    │   │
│  │     seconds                  │   │
│  │  ⚠️ Press STOP to cancel     │   │
│  └─────────────────────────────┘   │
│                                     │
│  [STOP]          [CALL NOW] 📞      │
└─────────────────────────────────────┘
```

### Emergency Call Screen
- Doctor's name and number
- Call connecting animation
- Duration timer (counts up)
- AI conversation simulation
- Hang up button
- Professional phone UI

### History Screen
- Past detection events
- Timeline view
- Charts and graphs
- Alert history

### Settings Screen
- Emergency contact setup
- Custom ringtone selection
- Enable/disable features:
  - Vibration
  - Flashlight
  - Sound
- Alert timeout settings

---

## 🔑 Key Controls

### Backend Terminal
- **Press 'S'** → Trigger manual seizure (for demo)
- **Ctrl+C** → Stop the server

### Flutter App
- **STOP button** → Cancel emergency alert
- **CALL NOW button** → Immediately call emergency
- **Refresh button** → Reconnect to backend
- **Settings icon** → Open settings

---

## 📊 API Endpoints

Test the API directly:

```bash
# Test connection
curl http://192.168.1.100:5000/test

# Get live data
curl http://192.168.1.100:5000/live-data

# Check alert status
curl http://192.168.1.100:5000/alert

# System status
curl http://192.168.1.100:5000/status

# Recent history
curl http://192.168.1.100:5000/history
```

---

## 🐛 Troubleshooting

### Backend won't start
```bash
# Make sure you're in the right directory
cd raspberry_pi

# Check if model exists
ls model.pkl scaler.pkl

# If missing, create demo model
python create_demo_model.py
```

### Flutter app won't connect
1. Check IP address is correct
2. Make sure backend is running
3. Verify port 5000 is open
4. Try pinging the IP: `ping 192.168.1.100`

### 'S' key doesn't work
- Make sure the terminal window is active/focused
- Press lowercase 's' (not Shift+S)
- Check if keyboard listener started (see log message)

### No sound during emergency
1. Check phone is not in silent mode
2. Verify volume_controller package installed
3. Check app permissions (audio)

### Flashlight not flashing
1. Check device has flashlight
2. Verify torch_light package installed
3. Check app permissions (camera)

---

## 📦 Requirements

### Backend (Python)
- Python 3.7+
- Flask
- NumPy
- scikit-learn
- Flask-CORS

Install all:
```bash
pip install flask flask-cors numpy scikit-learn
```

### Flutter App
- Flutter SDK 3.0+
- Dart 3.0+
- All packages in pubspec.yaml

Install all:
```bash
flutter pub get
```

---

## 🎓 Understanding the System

### How Detection Works
1. **Data Collection**: System collects 15 seconds of sensor data (150 samples at 10 Hz)
2. **ML Analysis**: Machine learning model analyzes each sample
3. **Window Analysis**: Checks if 30%+ of window shows seizure activity
4. **Alert Decision**: If confidence > 70%, triggers emergency
5. **Response**: Activates all emergency features

### Demo Mode vs Real Mode
- **Demo Mode** (`demo_detection.py`): 
  - Simulated sensors
  - Press 'S' to trigger
  - No hardware needed
  - Perfect for testing

- **Real Mode** (`real_detection.py`):
  - Real ECG sensor
  - Real accelerometer
  - Actual ML detection
  - Requires hardware

---

## 🎬 Demo Script (For Presentations)

**1. Introduction (30 seconds)**
"This is a real-time seizure detection system with AI-powered monitoring."

**2. Show Backend (30 seconds)**
"Here's our backend running in demo mode. It's analyzing simulated sensor data."

**3. Show Mobile App (30 seconds)**
"The mobile app connects to the backend and shows real-time monitoring."

**4. Trigger Seizure (30 seconds)**
"Now I'll simulate a seizure by pressing 'S'..."
*Press 'S' key*

**5. Emergency Response (60 seconds)**
"Watch what happens:
- Volume goes to maximum
- Loud alarm plays
- Flashlight flashes
- Phone vibrates
- Emergency dialog appears with countdown
- In 20 seconds, it will auto-call emergency services"

**6. Show Auto-Call (30 seconds)**
*Wait or press "CALL NOW"*
"Here's the emergency call screen with realistic phone UI and timer."

**7. Conclusion (30 seconds)**
"This system provides comprehensive emergency response with audio, visual, and haptic alerts, plus automatic emergency calling."

---

## ✅ Success Checklist

Before your demo, verify:
- [ ] Backend starts without errors
- [ ] IP address is displayed correctly
- [ ] Flutter app builds successfully
- [ ] App connects to backend
- [ ] Live data updates in dashboard
- [ ] Press 'S' triggers emergency
- [ ] Volume goes to maximum
- [ ] Alarm plays loudly
- [ ] Flashlight flashes
- [ ] Phone vibrates
- [ ] Dialog shows with countdown
- [ ] Countdown decreases (20, 19, 18...)
- [ ] Auto-call works after 20 seconds
- [ ] Emergency call screen displays
- [ ] Call timer counts up
- [ ] STOP button cancels alert

---

## 🚀 You're Ready!

Everything is set up and ready to demo. Just:

1. **Start backend**: `python demo_detection.py`
2. **Start app**: `flutter run`
3. **Press 'S'**: Trigger seizure
4. **Show features**: All emergency responses

**Have a great demo! 🎉**

---

## 📞 Need Help?

- Check `IMPLEMENTATION_COMPLETE.md` for detailed documentation
- Review error logs in `seizure_detection_demo.log`
- Test API endpoints with curl
- Verify all packages are installed

---

**Version**: 2.0.0  
**Last Updated**: 2025-01-22  
**Status**: Ready for Demo ✅