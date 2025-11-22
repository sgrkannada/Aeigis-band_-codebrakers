# 🫀 Professional Seizure Detection System - Deployment Guide

**Version 2.0.0 | Enterprise-Grade Health Monitoring**

---

## 📋 Table of Contents

1. [Overview](#overview)
2. [System Requirements](#system-requirements)
3. [Hardware Setup](#hardware-setup)
4. [Installation Guide](#installation-guide)
5. [Configuration](#configuration)
6. [Running the System](#running-the-system)
7. [Mobile App Setup](#mobile-app-setup)
8. [Troubleshooting](#troubleshooting)
9. [Production Deployment](#production-deployment)
10. [Monitoring & Maintenance](#monitoring--maintenance)

---

## 🎯 Overview

The Professional Seizure Detection System is a comprehensive AI-powered health monitoring solution that combines:

- **Real-time sensor monitoring** (ECG + accelerometer)
- **Machine learning-based seizure detection**
- **Professional mobile app interface**
- **Automatic emergency response system**
- **Enterprise-grade logging and monitoring**

### System Modes

- **🔬 Demo Mode**: Simulated sensors for testing and demonstrations
- **🔧 Hardware Mode**: Real sensors on Raspberry Pi for actual monitoring

---

## 💻 System Requirements

### Minimum Requirements

| Component | Demo Mode | Hardware Mode |
|-----------|-----------|---------------|
| **Device** | Any computer/laptop | Raspberry Pi 4B/3B+ |
| **RAM** | 2GB+ | 4GB+ recommended |
| **Storage** | 500MB | 1GB+ |
| **Python** | 3.8+ | 3.8+ |
| **Network** | WiFi/Ethernet | WiFi/Ethernet |
| **Mobile** | Android 6.0+ / iOS 12+ | Android 6.0+ / iOS 12+ |

### Hardware Requirements (Real Mode Only)

#### Required Components
- **Raspberry Pi 4B** (4GB RAM recommended)
- **MicroSD Card** (32GB Class 10)
- **ECG Sensor Module** (e.g., AD8232)
- **MPU6050 Accelerometer/Gyroscope**
- **Breadboard & Jumper Wires**
- **5V Power Supply** (official RPi power supply)

#### Optional Components
- **ADC Module** (MCP3008 for analog ECG reading)
- **Enclosure/Case** for protection
- **LED indicators** for status display
- **Buzzer** for local alerts

---

## 🔧 Hardware Setup

### Raspberry Pi Pinout Configuration

```
GPIO Pin Assignments:
├── ECG Sensor (AD8232)
│   ├── VCC → 3.3V (Pin 1)
│   ├── GND → Ground (Pin 6)
│   ├── OUTPUT → GPIO 26 (Pin 37)
│   ├── LO- → GPIO 19 (Pin 35)
│   └── LO+ → GPIO 13 (Pin 33)
│
└── MPU6050 Accelerometer
    ├── VCC → 3.3V (Pin 1)
    ├── GND → Ground (Pin 9)
    ├── SDA → GPIO 2 (Pin 3)
    └── SCL → GPIO 3 (Pin 5)
```

### Wiring Diagram

```
Raspberry Pi 4B
     ┌─────────────────────────┐
     │  1  2  3  4  5  6  7  8 │
     │  ○  ○  ○  ○  ○  ○  ○  ○ │ 3.3V  5V   SDA  5V   SCL  GND
     │  9 10 11 12 13 14 15 16 │
     │  ○  ○  ○  ○  ○  ○  ○  ○ │ GND        GPIO13    GPIO19
     │ 17 18 19 20 21 22 23 24 │
     │  ○  ○  ○  ○  ○  ○  ○  ○ │
     │ 25 26 27 28 29 30 31 32 │
     │  ○  ○  ○  ○  ○  ○  ○  ○ │
     │ 33 34 35 36 37 38 39 40 │
     │  ○  ○  ○  ○  ○  ○  ○  ○ │ GPIO13    GPIO19    GPIO26
     └─────────────────────────┘
```

### Hardware Assembly Steps

1. **Prepare Raspberry Pi**
   ```bash
   # Enable I2C interface
   sudo raspi-config
   # Navigate to: Interfacing Options → I2C → Enable
   ```

2. **Connect ECG Sensor (AD8232)**
   ```
   AD8232 → Raspberry Pi
   ├── VCC   → 3.3V (Pin 1)
   ├── GND   → Ground (Pin 6)
   ├── OUTPUT → GPIO 26 (Pin 37)
   ├── LO-   → GPIO 19 (Pin 35)
   └── LO+   → GPIO 13 (Pin 33)
   ```

3. **Connect MPU6050 Accelerometer**
   ```
   MPU6050 → Raspberry Pi
   ├── VCC → 3.3V (Pin 1)
   ├── GND → Ground (Pin 9)
   ├── SDA → GPIO 2 (Pin 3)
   └── SCL → GPIO 3 (Pin 5)
   ```

4. **Test Hardware Connections**
   ```bash
   # Test I2C devices
   i2cdetect -y 1
   # Should show MPU6050 at address 0x68
   ```

---

## 🚀 Installation Guide

### Method 1: Automatic Installation (Recommended)

```bash
# 1. Clone the repository
git clone https://github.com/your-repo/seizure-detection.git
cd seizure-detection/raspberry_pi

# 2. Run the intelligent installer
python3 start_seizure_detection.py --install-deps

# 3. Start the system (auto-detects best mode)
python3 start_seizure_detection.py
```

### Method 2: Manual Installation

#### Step 1: System Preparation

```bash
# Update system packages
sudo apt update && sudo apt upgrade -y

# Install Python and pip
sudo apt install python3 python3-pip python3-venv git -y

# Install system dependencies
sudo apt install i2c-tools python3-dev build-essential -y

# Enable I2C (if not done during hardware setup)
sudo raspi-config
# Navigate to: Interfacing Options → I2C → Enable
sudo reboot
```

#### Step 2: Project Setup

```bash
# Clone repository
git clone https://github.com/your-repo/seizure-detection.git
cd seizure-detection/raspberry_pi

# Create virtual environment (recommended)
python3 -m venv seizure_env
source seizure_env/bin/activate  # Linux/Mac
# OR
seizure_env\Scripts\activate     # Windows

# Install Python dependencies
pip install -r requirements.txt
```

#### Step 3: Model Creation

```bash
# Create ML model for seizure detection
python3 create_demo_model.py

# Verify model files exist
ls -la model.pkl scaler.pkl
```

#### Step 4: System Testing

```bash
# Check system compatibility
python3 start_seizure_detection.py --check

# Test demo mode
python3 demo_detection.py

# Test hardware mode (Raspberry Pi only)
python3 real_detection.py
```

---

## ⚙️ Configuration

### Environment Variables

Create a `.env` file for configuration:

```bash
# .env file
SEIZURE_DETECTION_MODE=auto          # auto, demo, hardware
SEIZURE_DETECTION_PORT=5000          # API server port
SEIZURE_DETECTION_HOST=0.0.0.0       # API server host
SEIZURE_DETECTION_DEBUG=false        # Debug mode
SEIZURE_ECG_PIN=26                   # ECG sensor GPIO pin
SEIZURE_CONFIDENCE_THRESHOLD=0.7     # ML confidence threshold
SEIZURE_PERCENTAGE_THRESHOLD=0.3     # Seizure percentage threshold
SEIZURE_ALERT_COOLDOWN=30           # Seconds between alerts
```

### Advanced Configuration

Edit `raspberry_pi/config.py`:

```python
class Config:
    # Detection Parameters
    ANALYSIS_WINDOW = 15                    # Analysis window in seconds
    SAMPLE_INTERVAL = 0.1                   # Sampling rate (100ms)
    SEIZURE_CONFIDENCE_THRESHOLD = 0.7      # 70% confidence required
    SEIZURE_PERCENTAGE_THRESHOLD = 0.3      # 30% of window must show seizure
    
    # Hardware Settings
    ECG_GPIO_PIN = 26                       # ECG sensor pin
    ECG_SEIZURE_THRESHOLD = 100             # BPM threshold
    MOVEMENT_SEIZURE_THRESHOLD = 3.0        # m/s² threshold
    
    # API Settings
    API_HOST = "0.0.0.0"
    API_PORT = 5000
    API_DEBUG = False
```

---

## 🏃 Running the System

### Quick Start Commands

```bash
# Auto-detect and start best mode
python3 start_seizure_detection.py

# Force demo mode (any device)
python3 start_seizure_detection.py --mode demo

# Force hardware mode (Raspberry Pi only)
python3 start_seizure_detection.py --mode hardware

# Custom port and debug mode
python3 start_seizure_detection.py --port 8080 --debug

# System check only
python3 start_seizure_detection.py --check
```

### Service Mode (Production)

Create a systemd service for automatic startup:

```bash
# Create service file
sudo nano /etc/systemd/system/seizure-detection.service
```

```ini
[Unit]
Description=Professional Seizure Detection System
After=network.target

[Service]
Type=simple
User=pi
WorkingDirectory=/home/pi/seizure-detection/raspberry_pi
Environment=PATH=/home/pi/seizure-detection/raspberry_pi/seizure_env/bin
ExecStart=/home/pi/seizure-detection/raspberry_pi/seizure_env/bin/python start_seizure_detection.py
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
```

```bash
# Enable and start service
sudo systemctl daemon-reload
sudo systemctl enable seizure-detection
sudo systemctl start seizure-detection

# Check service status
sudo systemctl status seizure-detection

# View logs
sudo journalctl -u seizure-detection -f
```

---

## 📱 Mobile App Setup

### Flutter App Installation

#### Prerequisites
```bash
# Install Flutter SDK
https://flutter.dev/docs/get-started/install

# Verify installation
flutter doctor
```

#### Building the App

```bash
# Navigate to Flutter app directory
cd seizure-detection/flutter_app

# Get dependencies
flutter pub get

# Build for Android
flutter build apk --release

# Build for iOS (macOS only)
flutter build ios --release

# Install on connected device
flutter install
```

### App Configuration

1. **Network Setup**
   - Ensure phone and Raspberry Pi are on same WiFi network
   - Note the Raspberry Pi IP address: `hostname -I`

2. **Connection Process**
   - Open Seizure Guardian app
   - Enter Raspberry Pi IP address (e.g., 192.168.1.100)
   - Tap "Connect" or use "Auto-Scan"

3. **App Features**
   - **Dashboard**: Real-time sensor monitoring
   - **History**: Detection history and charts
   - **Settings**: Alert configuration
   - **Emergency**: Emergency contact management

---

## 🔧 Troubleshooting

### Common Issues & Solutions

#### 1. **Connection Failed**
```
Error: Failed to connect to device
```
**Solutions:**
- Check if both devices are on same network
- Verify Raspberry Pi IP address: `hostname -I`
- Test API manually: `curl http://192.168.1.100:5000/test`
- Check firewall settings
- Restart both devices

#### 2. **Hardware Not Detected**
```
Error: Hardware libraries not available
```
**Solutions:**
- Verify on Raspberry Pi: `uname -a`
- Install hardware libraries: `pip install RPi.GPIO adafruit-circuitpython-mpu6050`
- Enable I2C: `sudo raspi-config`
- Check wiring connections
- Test I2C devices: `i2cdetect -y 1`

#### 3. **Model Loading Failed**
```
Error: Model file not found
```
**Solutions:**
- Run model creation: `python3 create_demo_model.py`
- Install scikit-learn: `pip install scikit-learn`
- Check file permissions: `ls -la model.pkl scaler.pkl`

#### 4. **Permission Denied (GPIO)**
```
Error: Permission denied accessing GPIO
```
**Solutions:**
- Add user to gpio group: `sudo usermod -a -G gpio $USER`
- Run with sudo: `sudo python3 real_detection.py`
- Check GPIO permissions: `ls -la /dev/gpiomem`

#### 5. **Port Already in Use**
```
Error: Address already in use
```
**Solutions:**
- Use different port: `--port 5001`
- Kill existing process: `sudo pkill -f "python.*detection"`
- Check running processes: `ps aux | grep python`

### Diagnostic Commands

```bash
# System health check
python3 start_seizure_detection.py --check

# Test hardware connections
python3 -c "
import RPi.GPIO as GPIO
GPIO.setmode(GPIO.BCM)
GPIO.setup(26, GPIO.IN)
print('ECG Pin State:', GPIO.input(26))
GPIO.cleanup()
"

# Test I2C devices
i2cdetect -y 1

# Check system logs
sudo journalctl -u seizure-detection --no-pager

# Monitor real-time logs
tail -f seizure_detection_*.log
```

---

## 🏭 Production Deployment

### Security Hardening

1. **Change Default Passwords**
   ```bash
   # Change default pi user password
   passwd
   
   # Create dedicated service user
   sudo useradd -r -s /bin/false seizure-service
   ```

2. **Firewall Configuration**
   ```bash
   # Install UFW
   sudo apt install ufw
   
   # Configure firewall
   sudo ufw default deny incoming
   sudo ufw default allow outgoing
   sudo ufw allow ssh
   sudo ufw allow 5000/tcp  # API port
   sudo ufw enable
   ```

3. **SSL/TLS Configuration**
   ```bash
   # Generate self-signed certificate
   openssl req -x509 -newkey rsa:4096 -keyout key.pem -out cert.pem -days 365 -nodes
   
   # Configure Flask for HTTPS
   app.run(host='0.0.0.0', port=5443, ssl_context=('cert.pem', 'key.pem'))
   ```

### Monitoring Setup

1. **System Monitoring**
   ```bash
   # Install monitoring tools
   sudo apt install htop iotop nethogs
   
   # Create monitoring script
   nano monitor_system.sh
   ```

2. **Log Rotation**
   ```bash
   # Configure logrotate
   sudo nano /etc/logrotate.d/seizure-detection
   ```
   
   ```
   /home/pi/seizure-detection/raspberry_pi/*.log {
       daily
       missingok
       rotate 7
       compress
       delaycompress
       copytruncate
   }
   ```

3. **Health Checks**
   ```bash
   # Create health check script
   nano health_check.py
   ```

### Backup Strategy

```bash
# Create backup script
nano backup_system.sh
```

```bash
#!/bin/bash
BACKUP_DIR="/home/pi/backups"
DATE=$(date +%Y%m%d_%H%M%S)

# Create backup directory
mkdir -p "$BACKUP_DIR"

# Backup configuration and logs
tar -czf "$BACKUP_DIR/seizure_backup_$DATE.tar.gz" \
    /home/pi/seizure-detection \
    --exclude="*.log" \
    --exclude="__pycache__" \
    --exclude=".git"

# Keep only last 7 backups
find "$BACKUP_DIR" -name "seizure_backup_*.tar.gz" -mtime +7 -delete

echo "Backup completed: $BACKUP_DIR/seizure_backup_$DATE.tar.gz"
```

---

## 📊 Monitoring & Maintenance

### Performance Metrics

Monitor these key metrics:

- **CPU Usage**: Should be < 50% normally
- **Memory Usage**: Should be < 70% of available RAM
- **Network Latency**: API response time < 100ms
- **Detection Accuracy**: False positive rate < 5%
- **Uptime**: Target 99.9% availability

### Regular Maintenance Tasks

#### Daily
- [ ] Check system status
- [ ] Review detection logs
- [ ] Verify mobile app connectivity

#### Weekly
- [ ] Update system packages
- [ ] Check log file sizes
- [ ] Test emergency procedures

#### Monthly
- [ ] Full system backup
- [ ] Review detection accuracy
- [ ] Update ML model if needed
- [ ] Hardware inspection

### Maintenance Commands

```bash
# System update
sudo apt update && sudo apt upgrade -y

# Check disk usage
df -h

# Check memory usage
free -h

# Check system temperature (Raspberry Pi)
vcgencmd measure_temp

# Check service status
sudo systemctl status seizure-detection

# View system resources
htop

# Check network connectivity
ping -c 4 8.8.8.8
```

---

## 🆘 Emergency Procedures

### System Recovery

1. **If System Won't Start**
   ```bash
   # Check logs
   sudo journalctl -u seizure-detection --no-pager -n 50
   
   # Restart service
   sudo systemctl restart seizure-detection
   
   # Manual start with debug
   python3 start_seizure_detection.py --debug
   ```

2. **If Hardware Fails**
   ```bash
   # Switch to demo mode
   python3 start_seizure_detection.py --mode demo
   
   # Check hardware connections
   i2cdetect -y 1
   gpio readall
   ```

3. **Complete System Reset**
   ```bash
   # Stop all services
   sudo systemctl stop seizure-detection
   
   # Restore from backup
   tar -xzf /home/pi/backups/seizure_backup_YYYYMMDD_HHMMSS.tar.gz
   
   # Restart services
   sudo systemctl start seizure-detection
   ```

### Contact Information

For technical support:
- **Email**: support@seizure-detection.com
- **Phone**: +1-800-SEIZURE
- **Documentation**: https://docs.seizure-detection.com
- **GitHub Issues**: https://github.com/your-repo/seizure-detection/issues

---

## 📄 License & Legal

This software is provided under the MIT License. This system is intended for educational and research purposes. **Not approved for medical use. Consult healthcare professionals for medical advice.**

**Important**: This system should supplement, not replace, professional medical monitoring and care.

---

**© 2024 Professional Seizure Detection Team. All rights reserved.**

*Version 2.0.0 - Last Updated: 2024*