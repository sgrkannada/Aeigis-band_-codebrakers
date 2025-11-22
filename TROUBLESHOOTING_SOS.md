# 🔧 TROUBLESHOOTING - SOS Not Showing in App

## 🎯 Quick Diagnosis Steps

### Step 1: Verify Backend is Sending Alert

**Test the backend API directly:**

```bash
# 1. Start backend
cd raspberry_pi
python demo_detection.py

# 2. In a NEW terminal, trigger seizure via API:
curl http://localhost:5000/trigger-seizure

# 3. Check the API data:
curl http://localhost:5000/live-data
```

**Expected Response from `/live-data`:**
```json
{
  "ecg": 115,
  "ax": 2.5,
  "ay": -2.1,
  "az": 8.5,
  "prediction": 1,
  "confidence": 0.95,
  "status": "SEIZURE DETECTED - EMERGENCY!",
  "alert": true,
  "emergency": true,
  "timestamp": "2025-01-22T...",
  "window_id": 1
}
```

**✅ CRITICAL:** Check these values:
- `"alert": true` ← Must be true
- `"prediction": 1` ← Must be 1 (not 0)
- `"emergency": true` ← Must be true
- `"status"` contains "SEIZURE"

If ANY of these are wrong, the app won't show SOS!

---

### Step 2: Check Debug Endpoint

```bash
curl http://localhost:5000/debug
```

This shows you EXACTLY what the Flutter app is receiving.

---

### Step 3: Test from Flutter App Side

**Check the app console logs:**

When you trigger seizure, you should see in Flutter console:
```
DEBUG: Checking emergency state
DEBUG: Checking emergency - emergency: true, alert: true, prediction: 1, status: SEIZURE DETECTED...
🚨 SEIZURE DETECTED - ACTIVATING EMERGENCY RESPONSE 🚨
🚨 Emergency: true
🚨 Alert: true
🚨 Status: SEIZURE DETECTED - EMERGENCY!
```

If you DON'T see these logs, the app isn't detecting the emergency!

---

## 🐛 Common Issues & Fixes

### Issue 1: App Not Polling

**Symptom:** No data updating in dashboard

**Fix:**
1. Make sure you're on the Dashboard screen (not Connect screen)
2. Check that monitoring started (should show "Monitoring" badge)
3. Verify network connection

**Test:**
```dart
// In app_provider.dart, check if _isMonitoring is true
print('Is monitoring: $_isMonitoring');
```

---

### Issue 2: Alert Cooldown Active

**Symptom:** Backend logs show "Alert in cooldown"

**Explanation:** Backend has 30-second cooldown between alerts

**Fix:**
```python
# In demo_detection.py, temporarily change:
ALERT_COOLDOWN_SECONDS = 5  # Reduce from 30 to 5 seconds
```

Or wait 30 seconds between tests.

---

### Issue 3: Wrong API Endpoint

**Symptom:** App connects but no data

**Fix:** Verify the Flutter app is calling the right endpoint:

```dart
// In api_service.dart, check:
Future<SensorData?> fetchLiveData() async {
  final url = Uri.parse('$_baseUrl/live-data');  // ← Must be /live-data
  ...
}
```

---

### Issue 4: Data Model Mismatch

**Symptom:** App receives data but doesn't trigger emergency

**Root Cause:** Flutter checks:
```dart
bool get isSeizureDetected => alert && prediction == 1;
```

**Fix:** Backend MUST send BOTH:
- `alert: true`
- `prediction: 1`

Verify with:
```bash
curl http://localhost:5000/live-data | grep -E "(alert|prediction)"
```

---

## 🧪 Complete Test Procedure

### Test 1: Backend Only

```bash
# Terminal 1: Start backend
cd raspberry_pi
python demo_detection.py

# Terminal 2: Trigger and check
curl http://localhost:5000/trigger-seizure
sleep 1
curl http://localhost:5000/live-data

# You should see alert: true, prediction: 1
```

**✅ Pass Criteria:**
- Response has `"alert": true`
- Response has `"prediction": 1`
- Response has `"emergency": true`

---

### Test 2: Flutter App Connection

```bash
# Start Flutter app
cd flutter_app
flutter run

# Watch console for:
# "Monitoring started"
# "DEBUG: Checking emergency state"
```

**✅ Pass Criteria:**
- App shows "Connected" status
- Dashboard displays live ECG/accelerometer data
- Console logs show periodic data fetching

---

### Test 3: End-to-End Emergency

```bash
# With both backend and app running:

# Trigger via API:
curl http://localhost:5000/trigger-seizure

# Watch Flutter console for:
# "🚨 SEIZURE DETECTED - ACTIVATING EMERGENCY RESPONSE 🚨"

# Watch phone for:
# - Volume increases
# - Alarm plays
# - Flashlight flashes
# - Dialog appears with countdown
```

**✅ Pass Criteria:**
- Backend logs show "MANUAL SEIZURE TRIGGER ACTIVATED"
- Flutter logs show "SEIZURE DETECTED - ACTIVATING EMERGENCY"
- Phone shows emergency dialog
- All alarms activate (audio, light, vibration)
- 20-second countdown displays

---

## 🔍 Detailed Debugging

### Enable Verbose Logging

**Backend:**
```python
# In demo_detection.py, add after trigger:
logger.info(f"FULL API DATA: {json.dumps(self.latest_data, indent=2)}")
```

**Flutter:**
```dart
// In app_provider.dart, in _fetchLiveData():
print('RECEIVED DATA: ${data.toString()}');
print('isSeizureDetected: ${data.isSeizureDetected}');
print('alert: ${data.alert}, prediction: ${data.prediction}');
```

---

### Check Network Traffic

**Use curl with verbose mode:**
```bash
curl -v http://192.168.1.100:5000/live-data
```

Look for:
- HTTP 200 OK response
- JSON content-type
- Complete JSON body

---

### Verify Flutter is Checking Emergency

**Add logging in dashboard_screen.dart:**
```dart
void _checkEmergencyState(AppProvider provider) {
  final currentData = provider.currentData;
  print('=== EMERGENCY CHECK ===');
  print('emergency: ${currentData.emergency}');
  print('alert: ${currentData.alert}');
  print('prediction: ${currentData.prediction}');
  print('status: ${currentData.status}');
  print('isSeizureDetected: ${currentData.isSeizureDetected}');
  print('======================');
  
  // Rest of the method...
}
```

---

## 🎯 Quick Fix Checklist

- [ ] Backend is running without errors
- [ ] Backend shows "Keyboard listener started"
- [ ] Can curl `/live-data` and get JSON response
- [ ] `/live-data` shows `alert: true` and `prediction: 1`
- [ ] Flutter app shows "Connected" status
- [ ] Dashboard displays live sensor data
- [ ] Flask console logs show GET requests to `/live-data`
- [ ] Flutter console shows "DEBUG: Checking emergency state"
- [ ] No cooldown active (wait 30 seconds between tests)
- [ ] Phone is not in Do Not Disturb mode
- [ ] App has necessary permissions (audio, camera, vibration)

---

## 🚀 Working Example

**Terminal 1 (Backend):**
```bash
$ cd raspberry_pi
$ python demo_detection.py
...
Keyboard listener started - Press 'S' key to trigger manual seizure alert
Detection system started (Press 'S' to manually trigger seizure)
...
```

**Terminal 2 (Trigger):**
```bash
$ curl http://localhost:5000/trigger-seizure
{
  "success": true,
  "message": "Seizure alert triggered successfully!",
  "alert_sent": true
}

$ curl http://localhost:5000/live-data
{
  "ecg": 115,
  "ax": 2.5,
  "ay": -2.1,
  "az": 8.5,
  "prediction": 1,
  "confidence": 0.95,
  "alert": true,
  "emergency": true,
  "status": "SEIZURE DETECTED - EMERGENCY!"
}
```

**Flutter Console:**
```
DEBUG: Checking emergency state
DEBUG: Checking emergency - emergency: true, alert: true, prediction: 1
🚨 SEIZURE DETECTED - ACTIVATING EMERGENCY RESPONSE 🚨
🚨 EMERGENCY RESPONSE ACTIVATED 🚨
Starting emergency response...
Setting volume to maximum
Starting audio alarm...
Starting flashlight flashing...
Starting vibration...
```

**Phone Screen:**
- Emergency dialog appears ✅
- Countdown shows: 20, 19, 18... ✅
- Volume is at MAX ✅
- Alarm is loud ✅
- Flashlight flashing ✅
- Phone vibrating ✅

---

## 🆘 Still Not Working?

### Last Resort Debugging

**1. Test with minimal setup:**
```bash
# Start backend
python demo_detection.py

# In browser, go to:
http://localhost:5000/trigger-seizure
http://localhost:5000/live-data

# Verify you see alert: true
```

**2. Test Flutter app data reception:**
```dart
// In app_provider.dart, force emergency:
Future<void> _fetchLiveData() async {
  // Add this debug line:
  print('Fetching live data...');
  
  final data = await _apiService.fetchLiveData();
  print('Received data: $data');
  print('isSeizureDetected: ${data?.isSeizureDetected}');
  
  // Force trigger for testing:
  // if (data != null) {
  //   _startAlert(); // Force trigger
  // }
}
```

**3. Bypass polling and trigger directly:**
```dart
// In dashboard, add a test button:
ElevatedButton(
  onPressed: () {
    print('TEST: Triggering emergency manually');
    _startEmergencyResponse();
    _showEmergencyDialog();
  },
  child: Text('TEST EMERGENCY'),
)
```

If this button works, the issue is with data polling/detection logic.

---

## 📞 Contact Points

**Backend Issues:**
- Check: `raspberry_pi/seizure_detection_demo.log`
- Verify: `/debug` endpoint shows correct data

**Flutter Issues:**
- Check: Flutter console for error messages
- Verify: `lib/providers/app_provider.dart` polling logic
- Test: Add debug buttons to manually trigger

**Network Issues:**
- Verify: Same WiFi network
- Test: `ping <raspberry-pi-ip>`
- Check: Firewall settings on both devices

---

## ✅ Success Criteria

When everything works correctly:

1. **Backend:** Logs show "MANUAL SEIZURE TRIGGER ACTIVATED"
2. **API:** `/live-data` returns `alert: true, prediction: 1`
3. **Flutter:** Logs show "SEIZURE DETECTED - ACTIVATING EMERGENCY"
4. **Phone:** Shows dialog with 20-second countdown
5. **Alarms:** Audio, flashlight, and vibration all active
6. **Auto-call:** After 20 seconds, navigates to call screen

---

**Version:** 2.0.0  
**Last Updated:** 2025-01-22  
**Status:** Troubleshooting Guide