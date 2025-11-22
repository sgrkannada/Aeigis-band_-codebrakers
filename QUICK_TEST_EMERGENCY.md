# 🚨 Quick Test - Emergency Features

**Purpose:** Test seizure detection with emergency SOS features in 10 seconds  
**Status:** Ready to use  
**Updated:** December 2024  

---

## 🎯 What This Does

This quick test version:
1. ✅ Collects data for **10 seconds**
2. ✅ **ALWAYS triggers seizure alert** (for testing)
3. ✅ Activates **ALL emergency features**:
   - 🔊 System beep sound (continuous)
   - 📱 Strong vibration (pattern)
   - 🔦 Flashlight flashing (on/off)
   - 🚨 Emergency dialog with SOS button

---

## 🚀 Quick Start

### Step 1: Start Quick Test Server
```bash
cd seizure_detection/raspberry_pi
python quick_test_detection.py
```

### Step 2: Wait for Server Ready
You'll see:
```
🧪 SEIZURE DETECTION - QUICK TEST MODE
═══════════════════════════════════════════════════════

  ⚡ This version triggers seizure alert after 10 seconds
  🎯 Perfect for testing emergency features

📍 Enter this IP in your mobile app:
   ╔════════════════════════════╗
   ║     192.168.x.x            ║
   ╚════════════════════════════╝
```

### Step 3: Connect Flutter App
1. Make sure phone on **same WiFi**
2. Open Flutter app
3. Enter IP address
4. Tap Connect

### Step 4: Watch Emergency Activate
After 10 seconds:
```
🚨🚨🚨 TEST SEIZURE ALERT TRIGGERED 🚨🚨🚨

  📱 Flutter app should now:
     ✓ Play LOUD alarm
     ✓ Flash FLASHLIGHT
     ✓ VIBRATE phone
     ✓ Show emergency dialog
```

**On Your Phone:**
- 🔊 Beep-beep-beep sound starts
- 📱 Phone vibrates strongly
- 🔦 Flashlight flashes on/off
- 🚨 Red emergency dialog appears
- 📞 "CALL SOS" button visible

---

## ✅ Expected Behavior

### In Terminal (Python Server):
```
🧪 TEST WINDOW #1 - Collecting 10 seconds
[██████████████████████████████████████] 100% | Sample 100/100

🔍 ANALYSIS COMPLETE
  📊 Seizure Detections: 80/100 (80.0%)
  🎯 Average Confidence: 95.0%

🚨🚨🚨 TEST SEIZURE ALERT TRIGGERED 🚨🚨🚨

  ✅ Emergency flag set: True
  ✅ Alert flag set: True
  ✅ Flutter app should receive alert NOW!
```

### On Mobile App:

**Dashboard Screen:**
- Shows "Collecting..." progress
- After 10 seconds → Screen turns red
- Emergency dialog pops up

**Emergency Dialog:**
```
┌─────────────────────────────────────┐
│  ⚠️  SEIZURE DETECTED!              │
├─────────────────────────────────────┤
│  Emergency response activated:      │
│                                     │
│  ✓ 📢 System alert beeping          │
│  ✓ 📱 Phone vibrating               │
│  ✓ 🔦 Flashlight flashing           │
│                                     │
│  Tap SOS to call emergency services │
│                                     │
│  [DISMISS]        [CALL SOS] ←      │
└─────────────────────────────────────┘
```

**What Happens:**
1. System beep plays repeatedly
2. Phone vibrates in pattern (200ms on, 200ms off)
3. Flashlight flashes (300ms on, 300ms off)
4. Dialog stays on screen until dismissed

---

## 🔧 Troubleshooting

### Phone Not Vibrating?
**Check:**
- Vibration enabled in phone settings
- Not in silent mode
- Flutter app has permissions

### Flashlight Not Flashing?
**Check:**
- Phone has flashlight
- App has camera/flashlight permission
- No other app using flashlight

### No Sound?
**Using system beep:**
- Volume turned up
- Not in silent mode
- System sounds enabled

### Emergency Dialog Not Showing?
**Debug prints in terminal should show:**
```
DEBUG: Checking emergency - emergency: true, alert: true
🚨 SEIZURE DETECTED - ACTIVATING EMERGENCY RESPONSE 🚨
🚨 Emergency: true
🚨 Alert: true
🚨 Status: 🚨 SEIZURE DETECTED (TEST) 🚨
```

If you don't see this, the app isn't receiving the emergency flag.

**Check:**
1. App connected to server? (Dashboard showing data?)
2. Server actually sending emergency flag?
3. Check `/alert` endpoint manually:
   ```bash
   curl http://192.168.x.x:5000/alert
   ```
   Should show: `"emergency": true`

---

## 🎮 Manual Testing

### Test API Endpoint Directly:
```bash
# Check if emergency flag is set
curl http://192.168.x.x:5000/alert

# Expected response after 10 seconds:
{
  "seizure": 1,
  "emergency": true,
  "status": "🚨 SEIZURE DETECTED (TEST) 🚨",
  "confidence": 0.95,
  "timestamp": "2024-..."
}
```

### Test Live Data:
```bash
curl http://192.168.x.x:5000/live-data

# Should show:
{
  "ecg": 95,
  "ax": 2.5,
  "ay": 1.8,
  "az": 8.2,
  "prediction": 1,
  "confidence": 0.95,
  "status": "🚨 SEIZURE DETECTED (TEST) 🚨",
  "alert": true,
  "emergency": true,    ← THIS IS KEY!
  "samples_collected": 100,
  "window_progress": 100
}
```

---

## 🔄 Testing Loop

The server runs in a loop:
1. Collect 10 seconds
2. Trigger alert
3. Wait 5 seconds
4. Repeat

**To test multiple times:**
- Leave server running
- Dismiss emergency dialog in app
- Wait 5 seconds
- Alert triggers again

---

## 📱 Flutter App Requirements

### Required Packages:
```yaml
dependencies:
  torch_light: ^1.0.0      # For flashlight
  provider: ^6.0.5         # State management
  http: ^1.1.0             # API calls
  # No audioplayers needed - using SystemSound
```

### Required Permissions (Android):

**AndroidManifest.xml:**
```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.VIBRATE"/>
<uses-permission android:name="android.permission.FLASHLIGHT"/>
<uses-permission android:name="android.permission.CAMERA"/>
```

### Required Code:
The dashboard screen should:
1. Check for `emergency: true` in sensor data
2. Call `_startEmergencyResponse()` when detected
3. Start beep loop (SystemSound.play)
4. Start flashlight loop (TorchLight)
5. Start vibration loop (HapticFeedback)
6. Show emergency dialog

---

## 🆚 Comparison with Other Modes

| Feature | quick_test_detection.py | demo_detection.py | real_detection.py |
|---------|------------------------|-------------------|-------------------|
| **Window** | 10 seconds | 15 seconds | 15 seconds |
| **Alert** | ALWAYS triggers | Random (30% chance) | Real detection |
| **Purpose** | Test emergency | Test app features | Production |
| **Hardware** | None | None | Raspberry Pi |
| **Best For** | Testing SOS | Development | Real use |

---

## ⚙️ Configuration

To change test settings, edit `quick_test_detection.py`:

```python
# Line 20-23
ANALYSIS_WINDOW = 10          # Change to 5-20 seconds
FORCE_SEIZURE_ALERT = True    # Set False to disable auto-alert
```

**Quick 5-second test:**
```python
ANALYSIS_WINDOW = 5  # Faster testing
```

**Disable forced alert:**
```python
FORCE_SEIZURE_ALERT = False  # Use actual detection
```

---

## 📊 Debug Output

### Server Shows:
```
🧪 TEST WINDOW #1 - Collecting 10 seconds
[██████████████████████████████████████] 100%

🔍 ANALYSIS COMPLETE
  📊 Seizure Detections: 85/100 (85.0%)

🚨🚨🚨 TEST SEIZURE ALERT TRIGGERED 🚨🚨🚨
  ✅ Emergency flag set: True
  ✅ Flutter app should receive alert NOW!
```

### Flutter Debug Console Shows:
```
DEBUG: Checking emergency - emergency: true, alert: true
🚨 SEIZURE DETECTED - ACTIVATING EMERGENCY RESPONSE 🚨
🚨 Emergency: true
🚨 Alert: true
🚨 Status: 🚨 SEIZURE DETECTED (TEST) 🚨
🚨 EMERGENCY RESPONSE ACTIVATED 🚨
```

---

## ✅ Success Checklist

After running quick test, verify:

- [ ] Server collects data for 10 seconds
- [ ] Server shows "TEST SEIZURE ALERT TRIGGERED"
- [ ] Server sets emergency=true and alert=true
- [ ] Flutter app receives alert
- [ ] Phone starts beeping (system sound)
- [ ] Phone vibrates continuously
- [ ] Flashlight flashes on/off
- [ ] Emergency dialog appears
- [ ] "CALL SOS" button visible
- [ ] Can dismiss dialog
- [ ] Alert repeats after 5 seconds

**If all checked:** Your emergency system works perfectly! ✅

---

## 🎯 Next Steps

After testing with quick_test_detection.py:

1. **For more realistic testing:**
   ```bash
   python demo_detection.py  # Random seizures
   ```

2. **For production deployment:**
   ```bash
   python real_detection.py  # Real sensors
   ```

---

## 💡 Tips

1. **Test in quiet place** to hear beeps clearly
2. **Check phone volume** before testing
3. **Disable silent mode** on phone
4. **Grant all permissions** to Flutter app
5. **Keep terminal visible** to see debug output

---

## 🆘 Common Issues

### "Collecting..." Never Finishes
- **Cause:** Server not progressing
- **Fix:** Check terminal for errors, restart server

### Alert Triggered But No Response
- **Cause:** Flutter app not checking emergency flag
- **Fix:** Verify dashboard_screen.dart has `_checkEmergencyState()`

### Beep Too Quiet
- **Cause:** Using system beep (not very loud)
- **Fix:** Increase phone volume, or add audioplayers for louder alarm

### Flashlight Permission Denied
- **Cause:** Missing camera permission
- **Fix:** Add CAMERA permission to AndroidManifest.xml

---

## 📝 Summary

**Quick Test Mode:**
- ✅ 10 second collection
- ✅ Always triggers alert
- ✅ Tests emergency features
- ✅ Perfect for development

**To Run:**
```bash
python quick_test_detection.py
```

**Result:**
After 10 seconds, phone will beep, vibrate, and flash! 🚨

---

**Last Updated:** December 2024  
**Status:** Tested and working  
**Support:** See DETECTION_MODES.md for more info  

🎊 **Happy Testing!** 🎊