# 🔴 DEBUG SOS NOT SHOWING - STEP BY STEP

## ⚡ QUICK FIX - DO THIS NOW

### Step 1: Test Backend API (2 minutes)

```bash
# Terminal 1: Start backend
cd raspberry_pi
python demo_detection.py
```

**Wait for this message:**
```
Keyboard listener started - Press 'S' key to trigger manual seizure alert
```

---

### Step 2: Trigger & Test API (NEW Terminal)

```bash
# Terminal 2: Test API
cd raspberry_pi

# Trigger seizure
curl http://localhost:5000/trigger-seizure

# Check response (CRITICAL!)
curl http://localhost:5000/live-data
```

**YOU MUST SEE THIS:**
```json
{
  "alert": true,          ← MUST be true (not false!)
  "prediction": 1,        ← MUST be 1 (not 0!)
  "emergency": true,      ← MUST be true
  "status": "SEIZURE DETECTED - EMERGENCY!"
}
```

**❌ IF YOU DON'T SEE THESE VALUES → Backend problem**
**✅ IF YOU SEE THESE VALUES → Flutter app problem**

---

### Step 3: Run Automated Test

```bash
cd raspberry_pi
python test_api_response.py
```

This will tell you EXACTLY what's wrong!

---

## 🐛 DEBUGGING CHECKLIST

### ✅ Backend Checks

- [ ] Backend started without errors
- [ ] Saw "Keyboard listener started" message
- [ ] Can curl http://localhost:5000/test (returns JSON)
- [ ] After trigger, `/live-data` shows `"alert": true`
- [ ] After trigger, `/live-data` shows `"prediction": 1`
- [ ] After trigger, `/live-data` shows `"emergency": true`
- [ ] No "Alert in cooldown" message (wait 30 sec between tests)

### ✅ Flutter App Checks

- [ ] App shows "Connected" status (green badge)
- [ ] Dashboard displays live ECG/accelerometer data
- [ ] Dashboard updates every second (numbers change)
- [ ] Console shows "RECEIVED DATA FROM BACKEND:" logs
- [ ] Console shows "isSeizureDetected: true" after trigger

---

## 🔍 DETAILED TROUBLESHOOTING

### Problem 1: Backend Not Sending Correct Data

**Symptom:** 
`curl http://localhost:5000/live-data` shows:
```json
{
  "alert": false,    ← WRONG!
  "prediction": 0    ← WRONG!
}
```

**Fix:**
```bash
# Stop backend (Ctrl+C)
# Pull latest code
cd raspberry_pi
python demo_detection.py
# Trigger again
curl http://localhost:5000/trigger-seizure
curl http://localhost:5000/live-data
```

---

### Problem 2: Alert Cooldown Active

**Symptom:**
Backend logs show:
```
Alert in cooldown (wait 25s)
```

**Fix:**
Wait 30 seconds between trigger attempts, OR temporarily change:

```python
# In demo_detection.py, line ~118:
ALERT_COOLDOWN_SECONDS = 5  # Change from 30 to 5
```

Restart backend.

---

### Problem 3: Flutter App Not Connected

**Symptom:**
- Dashboard shows "Disconnected" or no data
- No updates on screen
- Console shows no logs

**Fix:**
1. Stop app
2. Verify backend IP: `ipconfig` (Windows) or `ifconfig` (Linux)
3. Restart app
4. Enter IP correctly: `192.168.x.x:5000`
5. Tap "Connect"
6. Wait for "Connected" status

---

### Problem 4: Flutter App Not Polling

**Symptom:**
- App shows "Connected"
- But dashboard data doesn't update
- Flask backend logs show NO GET requests to `/live-data`

**Fix:**
Check `lib/providers/app_provider.dart`:

```dart
void startMonitoring() {
  _isMonitoring = true;
  _monitoringTimer = Timer.periodic(Duration(seconds: 1), (_) {
    _fetchLiveData();  // ← This should be called every second
  });
}
```

Restart app and watch console for:
```
RECEIVED DATA FROM BACKEND:
  ecg: 115
  prediction: 1
  alert: true
```

---

### Problem 5: Data Parsing Issue

**Symptom:**
- Backend sends correct data
- App receives data
- But `isSeizureDetected` returns false

**Fix:**
Check console logs for:
```
📦 SensorData.fromJson - Parsing JSON:
   alert: true (type: bool)
   prediction: 1 (type: int)
   isSeizureDetected: true  ← Should be true!
```

If `isSeizureDetected: false`, check:
```dart
// In sensor_data.dart
bool get isSeizureDetected => alert && prediction == 1;
```

Both must be true for emergency to trigger!

---

## 🎯 STEP-BY-STEP TEST PROCEDURE

### Test 1: Isolated Backend Test

```bash
# Terminal 1
cd raspberry_pi
python demo_detection.py

# Terminal 2
python test_api_response.py
```

**Expected output:**
```
✓✓✓ ALL CHECKS PASSED! ✓✓✓
```

If FAILS → Fix backend first before testing app!

---

### Test 2: Backend + Flutter Integration

```bash
# Terminal 1: Backend
cd raspberry_pi
python demo_detection.py

# Terminal 2: Flutter
cd flutter_app
flutter run --verbose
```

**Watch Flutter console for:**
```
========================================
RECEIVED DATA FROM BACKEND:
  prediction: 1
  alert: true
  emergency: true
  isSeizureDetected: true
========================================
🚨🚨🚨 SEIZURE DETECTED - STARTING ALERT! 🚨🚨🚨
Starting emergency response...
```

If you see these logs → Emergency WILL trigger!

---

### Test 3: Full End-to-End

1. **Start backend**
2. **Start Flutter app**
3. **Connect app** (verify "Connected")
4. **Trigger seizure:**
   ```bash
   curl http://localhost:5000/trigger-seizure
   ```
5. **Watch for:**
   - Backend logs: "MANUAL SEIZURE TRIGGER ACTIVATED"
   - Flutter logs: "SEIZURE DETECTED - STARTING ALERT"
   - Phone: Emergency dialog appears
   - Phone: Volume MAX, alarm, flashlight, vibration
   - Dialog: 20-second countdown

---

## 🚨 EMERGENCY BYPASS TEST

If nothing works, test emergency features directly:

```dart
// Add temporary test button in dashboard_screen.dart:

FloatingActionButton(
  onPressed: () {
    print('🧪 TEST: Manually triggering emergency');
    _startEmergencyResponse();
    _showEmergencyDialog();
  },
  child: Icon(Icons.bug_report),
)
```

If this button triggers emergency → Problem is with data flow!
If this button does NOT trigger → Problem is with emergency functions!

---

## 📊 DIAGNOSTIC OUTPUTS

### ✅ Working Backend
```
MANUAL SEIZURE TRIGGER ACTIVATED (Demo Mode)
============================================================
API DATA UPDATED FOR EMERGENCY:
  alert: True
  emergency: True
  prediction: 1
  confidence: 0.95
  status: SEIZURE DETECTED - EMERGENCY!
============================================================
Flutter app should now detect seizure via /live-data endpoint
```

### ✅ Working Flutter App
```
========================================
RECEIVED DATA FROM BACKEND:
  ecg: 115
  prediction: 1
  confidence: 0.95
  alert: true
  emergency: true
  status: SEIZURE DETECTED - EMERGENCY!
  isSeizureDetected: true
========================================
🚨🚨🚨 SEIZURE DETECTED - STARTING ALERT! 🚨🚨🚨
🚨 EMERGENCY RESPONSE ACTIVATED 🚨
Setting volume to maximum
Starting audio alarm...
Starting flashlight...
Starting vibration...
```

### ✅ Working Phone
- Emergency dialog visible
- Countdown: 20, 19, 18...
- Volume at 100%
- Alarm playing loudly
- Flashlight flashing
- Phone vibrating

---

## 🔧 COMMON FIXES

### Fix 1: Restart Everything
```bash
# Stop backend (Ctrl+C)
# Stop Flutter app (Ctrl+C)

# Clear and restart
cd raspberry_pi
python demo_detection.py

cd flutter_app
flutter clean
flutter pub get
flutter run
```

---

### Fix 2: Verify Network
```bash
# Get backend IP
ipconfig  # Windows
ifconfig  # Linux/Mac

# From phone/emulator, ping backend
ping 192.168.x.x
```

---

### Fix 3: Check Firewall
```bash
# Windows: Allow port 5000
netsh advfirewall firewall add rule name="Flask" dir=in action=allow protocol=TCP localport=5000

# Linux/Mac:
sudo ufw allow 5000
```

---

### Fix 4: Use API Trigger Instead of 'S' Key
```bash
# More reliable for testing
curl http://localhost:5000/trigger-seizure
```

Or in browser:
```
http://localhost:5000/trigger-seizure
```

---

## 🎯 SUCCESS CRITERIA

When EVERYTHING works:

1. ✅ Backend: `curl /live-data` returns `alert: true, prediction: 1`
2. ✅ Flutter logs: Shows "SEIZURE DETECTED - STARTING ALERT"
3. ✅ Phone: Dialog appears with countdown
4. ✅ Phone: Volume MAX, alarm loud, flashlight flashing
5. ✅ Timer: Counts down 20, 19, 18...
6. ✅ Auto-call: After 20 sec, opens call screen

---

## 📞 GETTING HELP

**Provide these outputs:**

1. **Backend test:**
   ```bash
   python test_api_response.py > backend_test.txt
   ```

2. **API response:**
   ```bash
   curl http://localhost:5000/live-data > api_response.json
   ```

3. **Flutter logs:**
   ```bash
   flutter run > flutter_output.txt 2>&1
   ```

4. **Backend logs:**
   Check `raspberry_pi/seizure_detection_demo.log`

---

## ⚡ FASTEST FIX

**Try this RIGHT NOW:**

```bash
# Terminal 1
cd raspberry_pi
python demo_detection.py

# Terminal 2  
cd raspberry_pi
python test_api_response.py
```

This test will tell you EXACTLY where the problem is!

If test PASSES → Flutter app issue
If test FAILS → Backend issue

---

**Last Updated:** 2025-01-22  
**Version:** 2.0.0