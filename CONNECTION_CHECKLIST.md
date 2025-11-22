# 📱 Flutter App Connection Checklist

**Issue:** Mobile app not connecting to Python server  
**Solution:** Follow this step-by-step checklist  

---

## ✅ PRE-CONNECTION CHECKLIST

### Step 1: Start Python Server First
```bash
cd seizure_detection/raspberry_pi
python run_detection.py
```

**WAIT until you see:**
```
✓ SERVER READY

📍 Enter this IP in your mobile app:
   ╔════════════════════════════╗
   ║     10.20.151.28           ║
   ╚════════════════════════════╝
```

**⚠️ IMPORTANT:** Keep this terminal window OPEN! Don't close it!

---

### Step 2: Note Your IP Address

From the test output, your IP is: **`10.20.151.28`**

**WiFi Network:** Sagar

Write this down! ✍️

---

### Step 3: Verify Server is Running

Open a NEW terminal (keep first one open) and run:
```bash
cd seizure_detection/raspberry_pi
python test_connection.py
```

You should see:
```
✓ Server is running on port 5000
✓ Server responds on 10.20.151.28
```

---

### Step 4: Test in Web Browser

On your **phone**, open a web browser and go to:
```
http://10.20.151.28:5000/test
```

**Expected response:**
```json
{
  "message": "API is working!",
  "timestamp": "2024-..."
}
```

**If this works:** Your server is accessible! Flutter app should work too.

**If this fails:** See troubleshooting section below.

---

## 📱 CONNECTING FLUTTER APP

### Method 1: Auto-Connect (Recommended)

1. ✅ Make sure phone is connected to WiFi: **Sagar**
2. ✅ Open Flutter app
3. ✅ Wait 5-10 seconds for auto-discovery
4. ✅ App should find server and connect automatically

### Method 2: Manual Connect

1. ✅ Open Flutter app
2. ✅ Look for "Connect" or "Settings" screen
3. ✅ Tap "Connect Manually" or enter IP field
4. ✅ Enter: **`10.20.151.28`** (no http://, no port)
5. ✅ OR enter full URL: **`http://10.20.151.28:5000`**
6. ✅ Tap "Connect"
7. ✅ Dashboard should open!

---

## 🔍 QUICK DIAGNOSTICS

### Check #1: Both on Same WiFi?
- **Computer WiFi:** Sagar ✓
- **Phone WiFi:** Should be Sagar
- **⚠️ Phone NOT on mobile data**

### Check #2: Server Running?
Look at terminal - should show:
```
[00010] ECG: 75 | Accel: (...) | Normal (...)
[00020] ECG: 82 | Accel: (...) | Normal (...)
```

If stopped, restart: `python run_detection.py`

### Check #3: Correct IP?
- Use: **`10.20.151.28`**
- NOT: `192.168.x.x` (wrong network)
- NOT: `127.0.0.1` (localhost only)

---

## 🚨 TROUBLESHOOTING

### Problem: "Connection timeout" or "Can't find server"

**Solution 1: Check Firewall**
```
Windows:
1. Press Win + R
2. Type: firewall.cpl
3. Click "Allow an app through Windows Firewall"
4. Click "Change settings"
5. Find "Python" and check both Private and Public
6. Click OK
7. Try connecting again
```

**Solution 2: Use Phone Hotspot**

This bypasses network issues:

1. **On Phone:**
   - Enable Mobile Hotspot
   - Note hotspot name and password
   - Keep hotspot screen open

2. **On Computer:**
   - Connect to phone's hotspot
   - Wait for connection

3. **Restart Server:**
   - Stop server (Ctrl+C)
   - Run: `python run_detection.py`
   - New IP will likely be: **`192.168.43.1`** or **`192.168.43.100`**

4. **Connect App:**
   - Use new IP from server output
   - Should connect immediately!

**Solution 3: Disable Firewall Temporarily**
```
⚠️ Only for testing!

1. Windows Defender Firewall
2. Turn off for Private networks
3. Test connection
4. Turn firewall back ON after testing
```

**Solution 4: Check Flutter App Code**

Make sure Flutter app is using correct port:
- Port should be: **5000** (not 8000, not 3000)
- Check in `api_service.dart`: `static const int serverPort = 5000;`

---

### Problem: "Server not responding" in test

**Solution:**

1. **Restart Server:**
   ```bash
   # Stop with Ctrl+C
   python run_detection.py
   ```

2. **Check Port Not Blocked:**
   ```bash
   # Windows
   netstat -ano | findstr :5000
   
   # Should show Python.exe using port 5000
   ```

3. **Try Different Terminal:**
   - Close current terminal
   - Open NEW Command Prompt as Administrator
   - Navigate to folder
   - Run server again

---

### Problem: "Port 5000 already in use"

**Solution:**

```bash
# Find what's using port 5000
netstat -ano | findstr :5000

# Note the PID (last column)
# Open Task Manager
# Find process with that PID
# End that process
# Restart server
```

OR just restart your computer (easiest!).

---

### Problem: Web browser test works, but Flutter app doesn't connect

**Solution:**

This means network is fine, issue is in Flutter app.

1. **Check Flutter app IP entry:**
   - Remove any `http://` prefix
   - Remove any `:5000` suffix
   - Just enter: `10.20.151.28`

2. **Check Flutter app logs:**
   - Look for error messages
   - May show timeout or connection refused

3. **Rebuild Flutter app:**
   ```bash
   cd flutter_app
   flutter clean
   flutter pub get
   flutter run
   ```

4. **Check CORS in Flutter:**
   - Should have `http` package installed
   - No special CORS handling needed (server has CORS enabled)

---

## 🎯 QUICK TEST SEQUENCE

Run these in order:

**Test 1: Server Running?**
```bash
curl http://localhost:5000/test
```
Expected: JSON response

**Test 2: Accessible on Network?**
```bash
curl http://10.20.151.28:5000/test
```
Expected: Same JSON response

**Test 3: Phone Can Reach It?**

On phone browser: `http://10.20.151.28:5000/test`

Expected: JSON in browser

**If all 3 work:** Flutter app should connect!

---

## 📋 COMPLETE CONNECTION PROCEDURE

### Terminal 1 (Server):
```bash
cd seizure_detection/raspberry_pi
python run_detection.py

# Wait for "SERVER READY"
# Note the IP address
# KEEP THIS TERMINAL OPEN
```

### Terminal 2 (Testing - Optional):
```bash
cd seizure_detection/raspberry_pi
python test_connection.py

# Verify server is accessible
```

### Phone Browser (Quick Test):
```
Open: http://10.20.151.28:5000/test
Should see: {"message": "API is working!", ...}
```

### Flutter App:
```
1. Open app
2. Wait for auto-connect (10 seconds)
   OR
   Enter IP manually: 10.20.151.28
3. Dashboard opens!
```

---

## ✅ SUCCESS INDICATORS

You'll know it's working when:

**In Python Terminal:**
```
127.0.0.1 - - [21/Nov/2025 18:15:26] "GET /live-data HTTP/1.1" 200 -
127.0.0.1 - - [21/Nov/2025 18:15:27] "GET /live-data HTTP/1.1" 200 -
```
(Phone IP instead of 127.0.0.1 if from phone)

**In Flutter App:**
- Loading spinner stops
- Dashboard appears
- ECG chart shows data
- Accelerometer values updating
- Status shows "Normal" or "Seizure"

---

## 🎓 COMMON MISTAKES

❌ **Wrong IP:** Using 192.168.x.x instead of 10.20.151.28  
✅ **Use IP shown by YOUR server**

❌ **Different WiFi:** Phone on "Guest WiFi", Computer on "Main WiFi"  
✅ **Both must be on: Sagar**

❌ **Server not running:** Closed terminal or stopped with Ctrl+C  
✅ **Keep server terminal OPEN and running**

❌ **Phone on mobile data:** WiFi icon, but using 4G/5G  
✅ **Disable mobile data, ensure WiFi active**

❌ **Firewall blocking:** Windows Firewall blocking Python  
✅ **Allow Python in firewall settings**

❌ **Wrong port:** App configured for port 8000  
✅ **Port must be 5000 (check Flutter code)**

---

## 🔧 ADVANCED: Check Flutter App Configuration

Open `flutter_app/lib/services/api_service.dart`:

Should have:
```dart
static const int serverPort = 5000;  // ✓ Correct

static const List<String> commonIPs = [
  '192.168.43.1',     // Mobile hotspot
  '192.168.43.100',   // Pi on hotspot  
  '192.168.1.100',    // Home network
  '192.168.0.100',    // Alternative
  '10.0.0.100',       // Another range
  '127.0.0.1',        // Localhost
];
```

**Add YOUR IP to this list:**
```dart
static const List<String> commonIPs = [
  '10.20.151.28',     // ← ADD THIS LINE
  '192.168.43.1',
  // ... rest of IPs
];
```

Then rebuild app:
```bash
cd flutter_app
flutter run
```

---

## 📞 EMERGENCY SOLUTION: Use Phone Hotspot

**If nothing else works:**

1. **Phone:** Enable Mobile Hotspot
2. **Computer:** Connect to phone's WiFi hotspot
3. **Server:** Restart - will get new IP (likely 192.168.43.1)
4. **App:** Should auto-connect immediately

This works 99% of the time because:
- No firewall issues (phone's network)
- No router blocking (direct connection)
- No network confusion (simple setup)

---

## 📊 YOUR CURRENT SETUP

```
Computer IP: 10.20.151.28
WiFi: Sagar
Port: 5000
Server Status: Check with test_connection.py

Full URL: http://10.20.151.28:5000
Test URL: http://10.20.151.28:5000/test
```

---

## 🎉 FINAL CHECKLIST

Before connecting app, verify:

- [ ] Server running (see "SERVER READY")
- [ ] Terminal shows scrolling data
- [ ] test_connection.py shows "Server responds"
- [ ] Web browser shows JSON response
- [ ] Phone on WiFi "Sagar"
- [ ] Phone NOT on mobile data
- [ ] Firewall allows Python
- [ ] Correct IP: 10.20.151.28

If all checked: **Flutter app WILL connect!**

---

**Last Updated:** December 2024  
**Your IP:** 10.20.151.28  
**Your WiFi:** Sagar  
**Status:** Ready to connect!  

🚀 **Good luck!** 🚀