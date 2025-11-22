# 🧪 Testing and Validation Guide

Complete guide for testing all components of the Seizure Detection System.

---

## 📋 Table of Contents

1. [Pre-Testing Checklist](#pre-testing-checklist)
2. [Python Backend Tests](#python-backend-tests)
3. [Flutter App Tests](#flutter-app-tests)
4. [Integration Tests](#integration-tests)
5. [Hardware Validation](#hardware-validation)
6. [Common Issues and Solutions](#common-issues-and-solutions)

---

## ✅ Pre-Testing Checklist

### Hardware
- [ ] Raspberry Pi powered on and accessible
- [ ] MPU6050 properly wired to I2C pins
- [ ] ECG sensor connected to GPIO 26
- [ ] ECG electrodes attached (for live testing)
- [ ] WiFi/network connectivity working

### Software - Raspberry Pi
- [ ] Python 3.8+ installed
- [ ] All packages from requirements.txt installed
- [ ] I2C interface enabled
- [ ] GPIO permissions configured

### Software - Mobile
- [ ] Flutter SDK installed
- [ ] Device/emulator ready
- [ ] USB debugging enabled (Android)
- [ ] App successfully built

---

## 🐍 Python Backend Tests

### Test 1: Verify Python Installation

```bash
cd raspberry_pi
python3 --version
# Expected: Python 3.8 or higher
```

**✅ Pass Criteria:** Version 3.8.0 or higher displayed

---

### Test 2: Check Dependencies

```bash
python3 verify_setup.py
```

**✅ Pass Criteria:**
- All required packages show ✓
- I2C interface accessible
- GPIO permissions OK
- Network connectivity confirmed

**Expected Output:**
```
============================================================
              Python Version Check
============================================================
✓ Python version 3.9.2 is compatible

============================================================
            Python Packages Check
============================================================
✓ NumPy installed
✓ Pandas installed
✓ Scikit-learn installed
✓ Flask installed
✓ Flask-CORS installed
```

---

### Test 3: Hardware Detection

```bash
# Test I2C device detection
sudo i2cdetect -y 1
```

**✅ Pass Criteria:**
- MPU6050 appears at address `0x68`

**Expected Output:**
```
     0  1  2  3  4  5  6  7  8  9  a  b  c  d  e  f
60: -- -- -- -- -- -- -- -- 68 -- -- -- -- -- -- --
```

---

### Test 4: Data Collection (Simulation Mode)

```bash
python3 data_collection.py
# Choose mode 2 (Manual batch)
# Enter: 0 (for normal)
# Duration: 5 seconds
# Press Ctrl+C after test
```

**✅ Pass Criteria:**
- Script runs without errors
- Creates `training_data.csv`
- CSV contains timestamp, ecg, ax, ay, az, label columns
- Data appears reasonable (ECG: 60-100, accel: -15 to 15)

**Verify:**
```bash
head -10 training_data.csv
# Should show header + data rows
```

---

### Test 5: Model Training

```bash
# First ensure you have training data (>100 samples)
python3 data_collection.py  # Collect at least 50 samples each class

# Then train model
python3 train_model.py
```

**✅ Pass Criteria:**
- Training completes without errors
- Accuracy > 70% (>90% is excellent)
- Creates `model.pkl` and `scaler.pkl`
- No critical warnings

**Expected Output:**
```
[3/5] Training Random Forest model...
✓ Training completed
Training Accuracy: 98.54%
Testing Accuracy: 94.17%

✓ Model saved to model.pkl
✓ Scaler saved to scaler.pkl
```

---

### Test 6: Detection Server Launch

```bash
python3 run_detection.py
```

**✅ Pass Criteria:**
- Server starts without errors
- Displays "✓ SERVER READY"
- Shows accessible IP address
- No immediate crashes

**Expected Output:**
```
============================================================
✓ SERVER READY
============================================================

Flask API running on:
  • Local: http://127.0.0.1:5000
  • Network: http://0.0.0.0:5000

Press Ctrl+C to stop
```

**Keep this running for next tests!**

---

### Test 7: API Endpoints

Open a new terminal and test each endpoint:

#### Test /test endpoint
```bash
curl http://localhost:5000/test
```

**✅ Pass:** Returns JSON with `{"message": "API is working!"}`

---

#### Test /status endpoint
```bash
curl http://localhost:5000/status
```

**✅ Pass:** Returns JSON with:
- `detection_running: true`
- `model_loaded: true`

---

#### Test /live-data endpoint
```bash
curl http://localhost:5000/live-data
```

**✅ Pass:** Returns JSON with:
- `ecg` (number)
- `ax, ay, az` (numbers)
- `prediction` (0 or 1)
- `confidence` (0.0 to 1.0)
- `status` (string)
- `alert` (boolean)

**Example Response:**
```json
{
  "ecg": 75,
  "ax": 0.12,
  "ay": -0.05,
  "az": 9.81,
  "prediction": 0,
  "confidence": 0.156,
  "timestamp": "2024-01-15T10:30:45.123456",
  "status": "Normal",
  "alert": false
}
```

---

#### Test /alert endpoint
```bash
curl http://localhost:5000/alert
```

**✅ Pass:** Returns JSON with seizure status

---

### Test 8: Continuous Monitoring

Let the detection server run for 1 minute:

```bash
# Watch the console output
# Should see detection loop messages every second
```

**✅ Pass Criteria:**
- No crashes or exceptions
- Continuous data updates
- Predictions running smoothly
- Memory usage stable

---

## 📱 Flutter App Tests

### Test 1: Build Verification

```bash
cd flutter_app
flutter doctor
```

**✅ Pass:** All checks have ✓ (or acceptable warnings)

---

### Test 2: Dependency Installation

```bash
flutter pub get
```

**✅ Pass Criteria:**
- No errors
- All packages downloaded
- "Got dependencies" message

---

### Test 3: Static Analysis

```bash
flutter analyze
```

**✅ Pass:** No errors, only warnings are acceptable

---

### Test 4: App Launch

```bash
flutter run
# Or for release mode:
flutter run --release
```

**✅ Pass Criteria:**
- App installs successfully
- Opens to Connect Screen
- No immediate crashes
- UI renders correctly

---

### Test 5: Connect Screen UI

**Manual Test:**
- [ ] App title "Seizure Detection" visible
- [ ] Subtitle "SOS Emergency System" visible
- [ ] IP input field present
- [ ] Connect button visible and enabled
- [ ] Instructions card displays correctly
- [ ] Quick connect chips work (tap fills IP field)

---

### Test 6: Connection Test

**Prerequisites:** Detection server running on Pi

**Steps:**
1. Enable mobile hotspot
2. Connect Pi to hotspot
3. Get Pi IP: `hostname -I` on Pi
4. Enter IP in app (e.g., 192.168.43.100)
5. Tap "Connect"

**✅ Pass Criteria:**
- Connection successful message
- Navigates to Dashboard screen
- No connection errors

**If fails, check:**
- Both devices on same network
- Server running on Pi
- Correct IP address
- Port 5000 not blocked

---

### Test 7: Dashboard Screen

**Manual Test:**
- [ ] Live status indicator shows "LIVE" (green)
- [ ] ECG value displays and updates
- [ ] Confidence percentage shows
- [ ] Acceleration X, Y, Z values update
- [ ] Status card shows "Normal" or "SEIZURE DETECTED"
- [ ] ECG chart renders and updates
- [ ] Acceleration chart shows 3 lines (X, Y, Z)
- [ ] Refresh works (pull down)

---

### Test 8: Real-Time Data Update

**Watch dashboard for 30 seconds:**

**✅ Pass Criteria:**
- Values update every ~1 second
- Charts animate smoothly
- No freezing or lag
- Data appears realistic

---

### Test 9: Alert System Test

**Trigger an alert:**

Option A: Simulate on Pi
```python
# On Pi, modify run_detection.py temporarily to force alert
# Or shake/move sensors vigorously if hardware connected
```

Option B: Manual test in Settings
1. Open Settings
2. Tap "Test Alert System"
3. Confirm test

**✅ Pass Criteria:**
- Alert banner appears at top
- Phone vibrates (if enabled)
- Sound plays (if enabled)
- Countdown timer shows (10, 9, 8...)
- "I'M OK - CANCEL ALERT" button works

---

### Test 10: Settings Screen

**Manual Test:**
- [ ] Vibration toggle works
- [ ] Sound alert toggle works
- [ ] Flashlight toggle works
- [ ] Custom ringtone picker opens
- [ ] Alert timeout field accepts input (5-60)
- [ ] Doctor name field works
- [ ] Phone number field works
- [ ] Save button persists settings
- [ ] Settings survive app restart

---

### Test 11: Emergency Call Screen

**Trigger emergency call:**
1. Let alert countdown reach 0
2. Or navigate manually to /emergency-call

**✅ Pass Criteria:**
- Realistic call UI displays
- Profile picture shows
- Doctor name and number visible
- Call duration timer counts up
- Conversation messages appear sequentially
- AI and Doctor messages differentiate (colors)
- Typing indicator shows between messages
- Call controls render (mute, speaker, end, etc.)
- End call button works
- Returns to dashboard after call ends

---

### Test 12: Widget Tests

```bash
flutter test
```

**✅ Pass Criteria:**
- All tests pass
- No test failures
- Coverage report shows reasonable coverage

---

## 🔗 Integration Tests

### Test 1: End-to-End Flow

**Complete User Journey:**

1. **Setup Phase**
   - [ ] Collect training data (2 minutes)
   - [ ] Train model (accuracy >80%)
   - [ ] Start detection server
   - [ ] Get Pi IP address

2. **Connection Phase**
   - [ ] Launch mobile app
   - [ ] Enter Pi IP
   - [ ] Successfully connect
   - [ ] Navigate to dashboard

3. **Monitoring Phase**
   - [ ] Dashboard shows live data
   - [ ] Charts update in real-time
   - [ ] Status shows "Normal"
   - [ ] All sensors reading correctly

4. **Alert Phase**
   - [ ] Trigger seizure detection
   - [ ] Alert activates immediately (<500ms)
   - [ ] Multi-modal alerts work (vibration/sound)
   - [ ] Countdown starts (10 seconds)
   - [ ] User can cancel alert

5. **Emergency Phase**
   - [ ] Countdown reaches 0
   - [ ] Emergency call screen appears
   - [ ] Realistic call UI renders
   - [ ] AI conversation plays out
   - [ ] Call can be ended
   - [ ] Returns to monitoring

**✅ Pass:** All steps complete without errors

---

### Test 2: Network Resilience

**Test disconnection handling:**

1. Start with working connection
2. Disconnect Pi from network
3. Observe app behavior

**✅ Pass Criteria:**
- App detects disconnection
- Shows offline indicator
- Doesn't crash
- Handles gracefully
- Reconnects when network restored

---

### Test 3: Performance Test

**Continuous operation test:**

1. Run system for 30 minutes
2. Monitor both Pi and app

**✅ Pass Criteria:**
- No crashes or freezes
- Memory usage stable (<500MB on Pi)
- CPU usage reasonable (<50% on Pi)
- App remains responsive
- No significant battery drain on phone

---

### Test 4: Stress Test

**High-frequency operations:**

1. Rapidly open/close app
2. Switch between screens quickly
3. Repeatedly connect/disconnect
4. Trigger multiple alerts in succession

**✅ Pass:** System handles gracefully, no crashes

---

## 🔌 Hardware Validation

### Test 1: MPU6050 Accelerometer

**Physical test:**
1. Run detection with hardware
2. Keep device still - note values
3. Move device gently - values should change
4. Rotate 90° - Z-axis should show gravity shift

**✅ Pass Criteria:**
- Still: Small variations (<0.5 m/s²)
- Moving: Larger changes (>1 m/s²)
- Gravity visible on Z-axis (~9.8 m/s²)

---

### Test 2: ECG Sensor

**With electrodes attached:**

1. Attach electrodes as documented
2. Sit still and breathe normally
3. Observe ECG readings

**✅ Pass Criteria:**
- Values in range 60-100 BPM (approximate)
- Relatively stable when still
- Changes with movement
- No flat-line (0 or constant)

---

### Test 3: Sensor Noise

**Assess data quality:**

1. Collect 100 samples while still
2. Calculate standard deviation

**✅ Pass Criteria:**
- ECG std dev < 10
- Accelerometer std dev < 0.5 m/s²

---

## 🐛 Common Issues and Solutions

### Issue 1: "Cannot connect to Raspberry Pi"

**Solutions:**
- Verify both on same WiFi: `hostname -I` on Pi
- Check server running: `ps aux | grep python`
- Test API manually: `curl http://<pi-ip>:5000/test`
- Check firewall: `sudo ufw allow 5000`
- Verify port not in use: `sudo lsof -i :5000`

---

### Issue 2: "Model file not found"

**Solution:**
```bash
# Train model first
python3 train_model.py

# Verify file exists
ls -lh model.pkl
```

---

### Issue 3: "MPU6050 not detected"

**Solutions:**
1. Check I2C enabled: `sudo raspi-config` → I2C → Enable
2. Check wiring (VCC to 3.3V, not 5V!)
3. Test detection: `sudo i2cdetect -y 1`
4. Check connections are secure

---

### Issue 4: Low model accuracy (<70%)

**Solutions:**
- Collect more training data (>500 samples each class)
- Ensure data quality (check for outliers)
- Verify labels correct (0=normal, 1=seizure)
- Balance dataset (equal samples per class)
- Try different random_state in training

---

### Issue 5: App crashes on alert

**Solutions:**
- Check permissions granted (vibration, audio)
- Verify Flutter packages installed
- Update pubspec.yaml if needed
- Run `flutter clean && flutter pub get`
- Check device logs: `flutter logs`

---

### Issue 6: Charts not updating

**Solutions:**
- Verify API returning data
- Check network connection
- Ensure monitoring started
- Check provider listening correctly
- Restart app

---

### Issue 7: High battery drain

**Solutions:**
- Reduce refresh rate (increase delay)
- Disable flashlight feature
- Optimize chart rendering
- Use release build, not debug
- Check for background loops

---

## 📊 Test Results Template

Use this template to document your test results:

```
==========================================================
SEIZURE DETECTION SYSTEM - TEST RESULTS
==========================================================

Date: ________________
Tester: ________________
Environment: ☐ Lab  ☐ Field  ☐ Simulation

HARDWARE TESTS
--------------
[ ] MPU6050 detected                PASS / FAIL
[ ] ECG sensor working              PASS / FAIL
[ ] I2C communication OK            PASS / FAIL
[ ] GPIO access confirmed           PASS / FAIL

BACKEND TESTS
-------------
[ ] Python dependencies installed   PASS / FAIL
[ ] Data collection works           PASS / FAIL
[ ] Model training succeeds         PASS / FAIL
[ ] Detection server runs           PASS / FAIL
[ ] API endpoints respond           PASS / FAIL
Model Accuracy: ______%

FRONTEND TESTS
--------------
[ ] App builds successfully         PASS / FAIL
[ ] Connect screen works            PASS / FAIL
[ ] Dashboard displays data         PASS / FAIL
[ ] Charts render correctly         PASS / FAIL
[ ] Alert system triggers           PASS / FAIL
[ ] Emergency call appears          PASS / FAIL
[ ] Settings persist                PASS / FAIL

INTEGRATION TESTS
-----------------
[ ] End-to-end flow complete        PASS / FAIL
[ ] Network resilience OK           PASS / FAIL
[ ] 30-min stability test           PASS / FAIL
[ ] Multi-device tested             PASS / FAIL

ISSUES FOUND
------------
1. ________________________________________________
2. ________________________________________________
3. ________________________________________________

OVERALL RESULT: ☐ PASS  ☐ FAIL  ☐ PARTIAL

Notes:
_______________________________________________________
_______________________________________________________
_______________________________________________________

==========================================================
```

---

## ✅ Final Validation Checklist

Before deploying or demonstrating:

- [ ] All Python tests passed
- [ ] All Flutter tests passed
- [ ] Integration tests successful
- [ ] Hardware validated (if applicable)
- [ ] Documentation reviewed
- [ ] Test results documented
- [ ] Known issues listed
- [ ] Emergency procedures known
- [ ] Backup plan prepared

---

## 🎯 Success Criteria

**Minimum viable system:**
- ✅ Data collection works (simulation or hardware)
- ✅ Model trains with >70% accuracy
- ✅ API server runs without crashes
- ✅ App connects to server
- ✅ Live data displays correctly
- ✅ Alert triggers (even if simplified)

**Production-ready system:**
- ✅ All above +
- ✅ Model accuracy >90%
- ✅ Hardware validation complete
- ✅ 30-minute stability test passed
- ✅ Multi-modal alerts working
- ✅ Emergency call realistic
- ✅ Settings persist correctly
- ✅ Performance optimized

---

## 📞 Support

If tests fail repeatedly:

1. Review TROUBLESHOOTING section in README.md
2. Check INSTALLATION.md for setup errors
3. Verify hardware connections (wiring diagram)
4. Test in simulation mode first
5. Check GitHub issues for similar problems
6. Open new issue with test results

---

## 🎊 Congratulations!

If all tests pass, your Seizure Detection System is:

✅ **FULLY FUNCTIONAL**
✅ **READY FOR DEMONSTRATION**
✅ **PRODUCTION-READY PROTOTYPE**

**Great work! 🎉**

---

<div align="center">

**Built with ❤️ for better healthcare**

*Thoroughly tested, ready to save lives*

</div>