# 🚀 Quick Start Guide - Seizure Detection System

Get up and running in 15 minutes!

---

## 📋 Prerequisites Checklist

- [ ] Raspberry Pi 4 (2GB+ RAM)
- [ ] MicroSD card (16GB+) with Raspberry Pi OS
- [ ] ECG sensor (AD8232) 
- [ ] MPU6050 accelerometer
- [ ] Android/iOS device with Flutter installed
- [ ] Jumper wires and breadboard
- [ ] WiFi-capable mobile device

---

## ⚡ 5-Minute Hardware Setup

### Step 1: Connect MPU6050 (Accelerometer)

```
MPU6050          Raspberry Pi
--------         ------------
VCC      →       Pin 1  (3.3V)
GND      →       Pin 9  (GND)
SCL      →       Pin 5  (GPIO 3)
SDA      →       Pin 3  (GPIO 2)
```

### Step 2: Connect ECG Sensor

```
AD8232           Raspberry Pi
--------         ------------
VCC      →       Pin 1  (3.3V)
GND      →       Pin 6  (GND)
OUTPUT   →       Pin 37 (GPIO 26)
```

### Step 3: Attach ECG Electrodes to Body

```
Red (RA)    → Below right collarbone
Yellow (LA) → Below left collarbone  
Green (RL)  → Lower left abdomen
```

---

## 💻 Raspberry Pi Software Setup (5 minutes)

```bash
# 1. Navigate to project directory
cd raspberry_pi

# 2. Install Python dependencies
pip install -r requirements.txt

# 3. Enable I2C (if not already enabled)
sudo raspi-config
# Navigate: Interface Options → I2C → Enable → Reboot

# 4. Verify sensor connection
sudo i2cdetect -y 1
# You should see "68" in the output (MPU6050 address)
```

---

## 📱 Mobile App Setup (3 minutes)

```bash
# 1. Navigate to Flutter app directory
cd flutter_app

# 2. Install dependencies
flutter pub get

# 3. Run on connected device
flutter run

# OR build APK for Android
flutter build apk --release
```

---

## 🎯 Usage in 3 Steps

### Step 1: Collect Training Data (10-15 minutes)

```bash
cd raspberry_pi
python data_collection.py
```

**What to do:**
- Select mode 2 (Manual batch mode)
- Collect **Normal data** (label 0):
  - Sit still for 30 seconds
  - Walk normally for 30 seconds
  - Stand and move gently for 30 seconds
  
- Collect **Seizure data** (label 1):
  - Shake hands rapidly
  - Move arms erratically
  - Simulate trembling movements

**Minimum:** 300 samples of each class (600 total)
**Recommended:** 500+ samples of each class (1000+ total)

---

### Step 2: Train the Model (1 minute)

```bash
python train_model.py
```

**Expected output:**
```
✓ Loaded 1200 samples from training_data.csv
✓ Training completed
Training Accuracy: 98.54%
Testing Accuracy: 94.17%
✓ Model saved to model.pkl
```

---

### Step 3: Start Detection & Connect App (2 minutes)

#### On Raspberry Pi:

```bash
python run_detection.py
```

**Server will start on:** `http://0.0.0.0:5000`

#### Get Pi IP Address:

```bash
hostname -I
# Example output: 192.168.43.100
```

#### On Mobile App:

1. **Turn on mobile hotspot** on your phone
2. **Connect Raspberry Pi** to the hotspot WiFi
3. **Launch the app** on your phone
4. **Enter Pi IP address** (e.g., 192.168.43.100)
5. **Tap "Connect"**
6. **Start monitoring** from the dashboard!

---

## 🎉 You're Ready!

The system is now:
- ✅ Monitoring ECG and accelerometer data
- ✅ Running ML predictions every second
- ✅ Ready to detect seizures
- ✅ Will alert you if seizure is detected

---

## 🧪 Test the Alert System

1. Go to **Settings** in the app
2. Tap **"Test Alert System"**
3. Verify:
   - Phone vibrates ✓
   - Alarm sound plays ✓
   - Flashlight blinks ✓

---

## 🔧 Common Issues & Quick Fixes

### Issue: "MPU6050 not detected"

**Fix:**
```bash
sudo raspi-config
# Enable I2C interface
sudo reboot
```

### Issue: "Cannot connect to Raspberry Pi"

**Fix:**
- Verify both devices are on same WiFi network
- Check Pi IP with `hostname -I`
- Ensure detection server is running
- Try accessing in browser: `http://<pi-ip>:5000/test`

### Issue: "Model file not found"

**Fix:**
```bash
# Train the model first
python train_model.py
```

### Issue: "App won't install on phone"

**Fix:**
```bash
flutter clean
flutter pub get
flutter run
```

---

## 📊 Quick Reference

### File Structure

```
seizure_detection/
├── raspberry_pi/
│   ├── data_collection.py     # Collect training data
│   ├── train_model.py         # Train ML model
│   ├── run_detection.py       # Run detection server
│   ├── requirements.txt       # Python dependencies
│   └── model.pkl              # Trained model (generated)
│
└── flutter_app/
    ├── lib/
    │   ├── main.dart          # App entry point
    │   ├── screens/           # UI screens
    │   ├── services/          # API service
    │   ├── providers/         # State management
    │   └── widgets/           # Reusable widgets
    └── pubspec.yaml           # Flutter dependencies
```

### API Endpoints

```
GET http://<pi-ip>:5000/live-data    # Live sensor data
GET http://<pi-ip>:5000/alert        # Seizure alert status
GET http://<pi-ip>:5000/status       # System status
GET http://<pi-ip>:5000/test         # Test connection
```

---

## 🎯 Next Steps

1. **Collect More Data**: More diverse data = better accuracy
2. **Fine-tune Settings**: Adjust alert timeout and thresholds
3. **Add Emergency Contacts**: Configure doctor details
4. **Test Thoroughly**: Verify system works in real scenarios
5. **Monitor Performance**: Check model accuracy over time

---

## 📚 Full Documentation

For detailed information, see [README.md](README.md)

---

## 💡 Pro Tips

- **Better Accuracy**: Collect data in various positions and scenarios
- **Battery Life**: Use external power for 24/7 monitoring
- **Backup Model**: Keep copy of trained model in safe location
- **Regular Testing**: Test alert system weekly
- **Update Training Data**: Retrain model monthly with new data

---

## ⚠️ Important Safety Notes

- This is a prototype system - NOT medical grade
- Always have backup emergency plans
- Keep emergency services number handy
- Consult medical professionals
- Do not rely solely on this system

---

## 🆘 Need Help?

- **Documentation**: See README.md
- **Troubleshooting**: See README.md → Troubleshooting section
- **Issues**: Open GitHub issue
- **Email**: support@seizuredetection.com

---

## 🎊 Congratulations!

You've successfully set up the Seizure Detection System!

**System Status:**
- 🟢 Hardware: Connected
- 🟢 Software: Running  
- 🟢 ML Model: Trained
- 🟢 App: Monitoring

**Stay Safe! 💙**

---

<div align="center">

Made with ❤️ for better healthcare

**Star ⭐ this project if you find it useful!**

</div>