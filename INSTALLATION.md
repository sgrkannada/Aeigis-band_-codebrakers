# 📦 Installation Guide - Seizure Detection System

Complete step-by-step installation instructions for both Raspberry Pi and Mobile App.

---

## 📋 Table of Contents

1. [Prerequisites](#prerequisites)
2. [Raspberry Pi Installation](#raspberry-pi-installation)
3. [Flutter App Installation](#flutter-app-installation)
4. [Hardware Setup](#hardware-setup)
5. [System Verification](#system-verification)
6. [First Run](#first-run)
7. [Troubleshooting](#troubleshooting)

---

## 🎯 Prerequisites

### Hardware Requirements

- ✅ Raspberry Pi 4 (2GB RAM minimum, 4GB recommended)
- ✅ MicroSD card (16GB minimum, 32GB recommended, Class 10)
- ✅ Power supply (5V 3A USB-C)
- ✅ AD8232 ECG Sensor Module
- ✅ MPU6050 6-Axis Accelerometer/Gyroscope
- ✅ Breadboard and jumper wires
- ✅ ECG electrodes (3 disposable adhesive pads)
- ✅ Android device (6.0+) or iOS device (12.0+)
- ✅ WiFi-capable mobile device

### Software Requirements

- Raspberry Pi OS (Bullseye or later)
- Python 3.8 or higher
- Flutter SDK 3.0 or higher (for app development)
- Git (optional, for cloning repository)

### Knowledge Requirements

- Basic command line usage
- Basic understanding of Python
- Basic understanding of electronics (for wiring)
- Mobile app installation experience

---

## 🥧 Raspberry Pi Installation

### Step 1: Prepare Raspberry Pi OS

#### Option A: Fresh Installation

1. **Download Raspberry Pi Imager**
   ```
   https://www.raspberrypi.org/software/
   ```

2. **Flash OS to MicroSD Card**
   - Insert MicroSD card into computer
   - Open Raspberry Pi Imager
   - Choose OS: Raspberry Pi OS (64-bit recommended)
   - Choose Storage: Your MicroSD card
   - Click "Write"

3. **Enable SSH (Headless Setup - Optional)**
   - After flashing, create empty file named `ssh` in boot partition
   - For WiFi: Create `wpa_supplicant.conf` with WiFi credentials

4. **Boot Raspberry Pi**
   - Insert MicroSD card into Pi
   - Connect power supply
   - Wait 2-3 minutes for first boot

#### Option B: Existing Installation

If you already have Raspberry Pi OS installed, just update it:

```bash
sudo apt-get update
sudo apt-get upgrade -y
```

---

### Step 2: System Configuration

#### Enable I2C Interface (Required for MPU6050)

```bash
sudo raspi-config
```

Navigate:
- **3 Interface Options** → **I5 I2C** → **Yes** → **OK** → **Finish**
- Reboot when prompted

#### Install I2C Tools

```bash
sudo apt-get install -y i2c-tools python3-smbus
```

#### Verify I2C is Enabled

```bash
ls /dev/i2c* /dev/spi*
# Expected output: /dev/i2c-1
```

---

### Step 3: Install Python Dependencies

#### Update Python and Pip

```bash
sudo apt-get install -y python3-pip python3-dev
python3 --version  # Should be 3.8 or higher
```

#### Navigate to Project Directory

```bash
cd /path/to/seizure_detection/raspberry_pi
```

#### Install Required Packages

```bash
pip3 install -r requirements.txt
```

This will install:
- numpy
- pandas
- scikit-learn
- flask
- flask-cors
- adafruit-circuitpython-mpu6050
- RPi.GPIO

#### Install Optional Packages (for LSTM model)

```bash
pip3 install tensorflow
```

**Note:** TensorFlow installation on Raspberry Pi may take 10-30 minutes.

---

### Step 4: Verify Installation

Run the verification script:

```bash
python3 verify_setup.py
```

Expected output:
```
============================================================
           Seizure Detection System
           Setup Verification Script
============================================================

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

... [more checks] ...

✓ All checks passed! System is ready.
```

---

## 📱 Flutter App Installation

### Step 1: Install Flutter SDK

#### For Windows:

1. **Download Flutter SDK**
   ```
   https://docs.flutter.dev/get-started/install/windows
   ```

2. **Extract to C:\src\flutter**

3. **Add to PATH**
   - Search "Environment Variables"
   - Edit PATH
   - Add `C:\src\flutter\bin`

4. **Verify Installation**
   ```cmd
   flutter doctor
   ```

#### For macOS:

1. **Download Flutter SDK**
   ```bash
   cd ~/development
   unzip ~/Downloads/flutter_macos_3.x.x-stable.zip
   ```

2. **Add to PATH**
   ```bash
   export PATH="$PATH:`pwd`/flutter/bin"
   echo 'export PATH="$PATH:$HOME/development/flutter/bin"' >> ~/.zshrc
   ```

3. **Verify Installation**
   ```bash
   flutter doctor
   ```

#### For Linux:

1. **Download and Extract**
   ```bash
   cd ~/development
   tar xf ~/Downloads/flutter_linux_3.x.x-stable.tar.xz
   ```

2. **Add to PATH**
   ```bash
   export PATH="$PATH:`pwd`/flutter/bin"
   echo 'export PATH="$PATH:$HOME/development/flutter/bin"' >> ~/.bashrc
   ```

3. **Verify Installation**
   ```bash
   flutter doctor
   ```

---

### Step 2: Setup Android Development (Android Only)

1. **Install Android Studio**
   ```
   https://developer.android.com/studio
   ```

2. **Install Android SDK**
   - Open Android Studio
   - SDK Manager → Install Android SDK
   - Install Android 10+ (API 29+)

3. **Accept Licenses**
   ```bash
   flutter doctor --android-licenses
   ```

4. **Enable Developer Mode on Phone**
   - Settings → About Phone
   - Tap "Build Number" 7 times
   - Settings → Developer Options
   - Enable "USB Debugging"

---

### Step 3: Setup iOS Development (macOS Only)

1. **Install Xcode**
   ```bash
   xcode-select --install
   ```

2. **Install CocoaPods**
   ```bash
   sudo gem install cocoapods
   ```

3. **Setup iOS Simulator**
   ```bash
   open -a Simulator
   ```

---

### Step 4: Install Flutter App Dependencies

```bash
cd flutter_app
flutter pub get
```

This will download all required packages from `pubspec.yaml`.

---

### Step 5: Add Custom Alarm Sound (Optional)

1. **Create sounds directory** (if not exists)
   ```bash
   mkdir -p assets/sounds
   ```

2. **Add your alarm sound**
   - Copy your MP3 file to `assets/sounds/default_alarm.mp3`
   - Or use any royalty-free alarm sound

**Note:** If you skip this, the app will still work but may have no sound alert.

---

### Step 6: Build and Install App

#### For Android:

**Option A: Run on Connected Device**
```bash
flutter run
```

**Option B: Build APK**
```bash
flutter build apk --release
```

APK location: `build/app/outputs/flutter-apk/app-release.apk`

**Install APK:**
- Transfer APK to phone
- Enable "Install from Unknown Sources"
- Open APK and install

#### For iOS:

```bash
flutter build ios --release
```

Then open `ios/Runner.xcworkspace` in Xcode and deploy.

---

## 🔌 Hardware Setup

### Step 1: MPU6050 Wiring

```
MPU6050 Pin    →    Raspberry Pi Pin
-----------          ----------------
VCC            →    Pin 1  (3.3V Power)
GND            →    Pin 9  (Ground)
SCL            →    Pin 5  (GPIO 3 / I2C SCL)
SDA            →    Pin 3  (GPIO 2 / I2C SDA)
```

**Visual Guide:**
```
         MPU6050
    ┌───────────────┐
    │ VCC  GND      │
    │ SCL  SDA      │
    └───┬───┬───────┘
        │   │
        │   └──────────┐
        │              │
        ▼              ▼
    Raspberry Pi GPIO
    Pin 1  Pin 3  Pin 5
    (3.3V) (SDA)  (SCL)
```

---

### Step 2: ECG Sensor Wiring

```
AD8232 Pin     →    Raspberry Pi Pin
-----------          ----------------
VCC            →    Pin 1  (3.3V Power)
GND            →    Pin 6  (Ground)
OUTPUT         →    Pin 37 (GPIO 26)
LO+            →    Not connected (optional)
LO-            →    Not connected (optional)
```

**Visual Guide:**
```
         AD8232
    ┌───────────────┐
    │ LO+ LO-       │
    │ OUT GND VCC   │
    └───┬───┬───┬───┘
        │   │   │
        │   │   └───────┐
        │   └───────┐   │
        │           │   │
        ▼           ▼   ▼
    Raspberry Pi GPIO
    Pin 37 Pin 6  Pin 1
    (GPIO) (GND)  (3.3V)
```

---

### Step 3: ECG Electrode Placement

Attach three ECG electrodes to the body:

```
    RA (Right Arm - Red Cable)
        │
        ▼
    ┌───────┐
    │       │     ◄─── LA (Left Arm - Yellow Cable)
    │   ♥   │
    │       │
    └───┬───┘
        │
        ▼
    RL (Right Leg - Green Cable)
```

**Placement Guidelines:**
- **RA (Red)**: Below right collarbone, near shoulder
- **LA (Yellow)**: Below left collarbone, near shoulder
- **RL (Green)**: Lower left abdomen or left hip (reference electrode)

**Skin Preparation:**
- Clean skin with alcohol wipe
- Remove excess hair if necessary
- Ensure good contact with electrodes
- Replace electrodes if not sticky

---

### Step 4: Verify Hardware Connections

#### Check I2C Device Detection

```bash
sudo i2cdetect -y 1
```

**Expected Output:**
```
     0  1  2  3  4  5  6  7  8  9  a  b  c  d  e  f
00:          -- -- -- -- -- -- -- -- -- -- -- -- -- 
10: -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- 
20: -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- 
30: -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- 
40: -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- 
50: -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- 
60: -- -- -- -- -- -- -- -- 68 -- -- -- -- -- -- -- 
70: -- -- -- -- -- -- -- --
```

The **68** indicates MPU6050 is detected at address 0x68.

#### Test GPIO Access

```bash
python3 -c "import RPi.GPIO as GPIO; GPIO.setmode(GPIO.BCM); GPIO.setup(26, GPIO.IN); print('GPIO OK'); GPIO.cleanup()"
```

Expected output: `GPIO OK`

---

## ✅ System Verification

### Run Complete System Check

```bash
cd raspberry_pi
python3 verify_setup.py
```

This will verify:
- ✅ Python version
- ✅ Required packages
- ✅ I2C interface
- ✅ GPIO access
- ✅ Project files
- ✅ Network connectivity

---

## 🚀 First Run

### Step 1: Collect Training Data

```bash
cd raspberry_pi
python3 data_collection.py
```

**Instructions:**
1. Choose Mode 2 (Manual batch mode)
2. Enter label **0** for normal activity
3. Sit still or perform normal activities for 30 seconds
4. Enter label **1** for seizure-like activity
5. Shake hands, move erratically for 30 seconds
6. Repeat until you have 500+ samples of each class

**Tips:**
- Vary activities: sitting, standing, walking
- Collect data at different times of day
- More diverse data = better accuracy

---

### Step 2: Train Machine Learning Model

```bash
python3 train_model.py
```

**Expected Output:**
```
[1/5] Loading data...
✓ Loaded 1200 samples from training_data.csv

[2/5] Preparing data...
✓ Training samples: 960
✓ Testing samples: 240

[3/5] Training Random Forest model...
✓ Training completed
Testing Accuracy: 94.17%

[4/5] Saving model...
✓ Model saved to model.pkl

✓ TRAINING COMPLETE!
```

---

### Step 3: Start Detection Server

```bash
python3 run_detection.py
```

**Server Output:**
```
============================================================
✓ SERVER READY
============================================================

Flask API running on:
  • Local: http://127.0.0.1:5000
  • Network: http://0.0.0.0:5000

Press Ctrl+C to stop
```

**Get Your Raspberry Pi IP:**
```bash
hostname -I
# Example: 192.168.43.100
```

---

### Step 4: Connect Mobile App

1. **Enable Mobile Hotspot** on your phone
2. **Connect Raspberry Pi** to the hotspot
   ```bash
   # On Raspberry Pi
   sudo raspi-config
   # Network Options → Wireless LAN → Enter SSID and Password
   ```

3. **Launch Flutter App** on your phone

4. **Enter Pi IP Address** (e.g., 192.168.43.100)

5. **Tap Connect**

6. **View Dashboard** - You should see live data!

---

## 🔧 Troubleshooting

### Issue: "Module 'RPi.GPIO' not found"

**Solution:**
```bash
pip3 install RPi.GPIO
```

---

### Issue: "MPU6050 not detected"

**Solutions:**

1. **Check I2C is enabled:**
   ```bash
   sudo raspi-config
   # Interface Options → I2C → Enable
   ```

2. **Check wiring:**
   - Verify VCC to 3.3V (NOT 5V)
   - Verify GND to Ground
   - Verify SDA to GPIO 2
   - Verify SCL to GPIO 3

3. **Test I2C:**
   ```bash
   sudo i2cdetect -y 1
   ```

---

### Issue: "Cannot connect to Raspberry Pi from app"

**Solutions:**

1. **Verify both on same network:**
   ```bash
   # On Pi
   hostname -I
   ```

2. **Test API manually:**
   ```bash
   # On phone browser
   http://<pi-ip>:5000/test
   ```

3. **Check firewall:**
   ```bash
   sudo ufw allow 5000/tcp
   ```

4. **Restart detection server:**
   ```bash
   # Press Ctrl+C to stop
   python3 run_detection.py
   ```

---

### Issue: "Permission denied" errors

**Solution:**
```bash
# Add user to GPIO group
sudo usermod -a -G gpio $USER
sudo usermod -a -G i2c $USER

# Reboot
sudo reboot
```

---

### Issue: Flutter app build fails

**Solution:**
```bash
flutter clean
flutter pub get
flutter doctor  # Check for issues
flutter run
```

---

### Issue: "Model file not found"

**Solution:**
```bash
# You need to train the model first
python3 train_model.py
```

---

## 📚 Additional Resources

- **Full Documentation**: See [README.md](README.md)
- **Quick Start**: See [QUICKSTART.md](QUICKSTART.md)
- **Project Summary**: See [PROJECT_SUMMARY.md](PROJECT_SUMMARY.md)
- **Raspberry Pi Docs**: https://www.raspberrypi.org/documentation/
- **Flutter Docs**: https://docs.flutter.dev/

---

## 🆘 Getting Help

If you encounter issues not covered here:

1. Check the [Troubleshooting](#troubleshooting) section
2. Review full documentation in README.md
3. Search existing GitHub issues
4. Open a new issue with:
   - System information (Python version, OS, etc.)
   - Error messages (full output)
   - Steps to reproduce
   - What you've already tried

---

## ✅ Installation Checklist

Use this checklist to track your progress:

### Raspberry Pi
- [ ] OS installed and updated
- [ ] I2C interface enabled
- [ ] Python 3.8+ installed
- [ ] All Python packages installed
- [ ] Hardware connected (MPU6050 + ECG)
- [ ] Hardware verified (i2cdetect shows 0x68)
- [ ] Training data collected
- [ ] Model trained (model.pkl exists)
- [ ] Detection server runs without errors

### Mobile App
- [ ] Flutter SDK installed
- [ ] Android Studio installed (for Android)
- [ ] Flutter dependencies installed (flutter pub get)
- [ ] App builds successfully
- [ ] App installed on phone

### System Integration
- [ ] Phone and Pi on same WiFi network
- [ ] App connects to Pi successfully
- [ ] Live data visible in dashboard
- [ ] Charts updating in real-time
- [ ] Alert system tested and working

---

## 🎉 Success!

If you've completed all steps, your Seizure Detection System is now:

✅ Fully installed
✅ Hardware connected and working
✅ ML model trained
✅ Mobile app connected
✅ Ready for monitoring

**Next Steps:**
1. Review settings and customize alerts
2. Test the alert system
3. Configure emergency contacts
4. Start continuous monitoring

**Stay Safe! 💙**

---

<div align="center">

**Made with ❤️ for better healthcare**

**Questions? Check README.md or open an issue!**

</div>