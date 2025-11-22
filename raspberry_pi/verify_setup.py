#!/usr/bin/env python3
"""
Seizure Detection System - Setup Verification Script
Checks hardware connections, dependencies, and system readiness
"""

import importlib
import subprocess
import sys

# Color codes for terminal output
GREEN = "\033[92m"
RED = "\033[91m"
YELLOW = "\033[93m"
BLUE = "\033[94m"
RESET = "\033[0m"


def print_header(text):
    """Print colored header"""
    print(f"\n{BLUE}{'=' * 60}{RESET}")
    print(f"{BLUE}{text.center(60)}{RESET}")
    print(f"{BLUE}{'=' * 60}{RESET}\n")


def print_success(text):
    """Print success message"""
    print(f"{GREEN}✓ {text}{RESET}")


def print_error(text):
    """Print error message"""
    print(f"{RED}✗ {text}{RESET}")


def print_warning(text):
    """Print warning message"""
    print(f"{YELLOW}⚠ {text}{RESET}")


def print_info(text):
    """Print info message"""
    print(f"  {text}")


def check_python_version():
    """Check if Python version is 3.8 or higher"""
    print_header("Python Version Check")
    version = sys.version_info
    version_str = f"{version.major}.{version.minor}.{version.micro}"

    if version.major >= 3 and version.minor >= 8:
        print_success(f"Python version {version_str} is compatible")
        return True
    else:
        print_error(f"Python version {version_str} is too old")
        print_info("Required: Python 3.8 or higher")
        return False


def check_python_packages():
    """Check if required Python packages are installed"""
    print_header("Python Packages Check")

    required_packages = {
        "numpy": "NumPy",
        "pandas": "Pandas",
        "sklearn": "Scikit-learn",
        "flask": "Flask",
        "flask_cors": "Flask-CORS",
    }

    optional_packages = {
        "tensorflow": "TensorFlow",
    }

    all_installed = True

    # Check required packages
    print_info("Required packages:")
    for module_name, display_name in required_packages.items():
        try:
            importlib.import_module(module_name)
            print_success(f"{display_name} installed")
        except ImportError:
            print_error(f"{display_name} NOT installed")
            all_installed = False

    # Check optional packages
    print_info("\nOptional packages:")
    for module_name, display_name in optional_packages.items():
        try:
            importlib.import_module(module_name)
            print_success(f"{display_name} installed")
        except ImportError:
            print_warning(f"{display_name} NOT installed (optional)")

    if not all_installed:
        print_error("\nSome required packages are missing")
        print_info("Run: pip install -r requirements.txt")
        return False

    return True


def check_raspberry_pi_packages():
    """Check Raspberry Pi specific packages"""
    print_header("Raspberry Pi Packages Check")

    rpi_packages = {
        "RPi.GPIO": "RPi.GPIO",
        "board": "Adafruit Blinka",
        "busio": "Adafruit Busio",
        "adafruit_mpu6050": "Adafruit MPU6050",
    }

    all_installed = True
    on_raspberry_pi = True

    for module_name, display_name in rpi_packages.items():
        try:
            importlib.import_module(module_name)
            print_success(f"{display_name} installed")
        except ImportError:
            print_warning(f"{display_name} NOT installed")
            all_installed = False
            on_raspberry_pi = False

    if not on_raspberry_pi:
        print_warning("\nNot running on Raspberry Pi or packages not installed")
        print_info("System will run in simulation mode")
        print_info("To install: pip install RPi.GPIO adafruit-circuitpython-mpu6050")

    return True  # Don't fail on RPi packages (allow simulation mode)


def check_i2c_interface():
    """Check if I2C interface is enabled"""
    print_header("I2C Interface Check")

    try:
        # Try to import I2C related modules
        import board
        import busio

        # Try to initialize I2C
        i2c = busio.I2C(board.SCL, board.SDA)
        print_success("I2C interface is accessible")

        # Try to detect devices
        try:
            result = subprocess.run(
                ["i2cdetect", "-y", "1"], capture_output=True, text=True, timeout=5
            )

            if result.returncode == 0:
                print_success("I2C bus scan successful")
                if "68" in result.stdout:
                    print_success("MPU6050 detected at address 0x68")
                else:
                    print_warning("MPU6050 not detected (check wiring)")
            else:
                print_warning("Could not scan I2C bus")
        except (subprocess.TimeoutExpired, FileNotFoundError):
            print_warning("i2cdetect tool not available")
            print_info("Install with: sudo apt-get install i2c-tools")

        return True

    except Exception as e:
        print_warning(f"I2C check failed: {e}")
        print_info("Enable I2C: sudo raspi-config → Interface Options → I2C")
        return False


def check_gpio_access():
    """Check GPIO access"""
    print_header("GPIO Access Check")

    try:
        import RPi.GPIO as GPIO

        GPIO.setmode(GPIO.BCM)
        GPIO.setwarnings(False)

        # Try to setup a test pin
        test_pin = 26  # ECG sensor pin
        GPIO.setup(test_pin, GPIO.IN)

        print_success("GPIO access OK")
        print_success(f"ECG pin (GPIO {test_pin}) configured")

        GPIO.cleanup()
        return True

    except Exception as e:
        print_warning(f"GPIO access check failed: {e}")
        print_info("Running without GPIO (simulation mode)")
        return False


def check_project_files():
    """Check if required project files exist"""
    print_header("Project Files Check")

    import os

    required_files = [
        "data_collection.py",
        "train_model.py",
        "run_detection.py",
        "requirements.txt",
    ]

    all_present = True

    for filename in required_files:
        if os.path.exists(filename):
            print_success(f"{filename} found")
        else:
            print_error(f"{filename} NOT found")
            all_present = False

    # Check for model file (optional)
    if os.path.exists("model.pkl"):
        print_success("model.pkl found (trained model)")
    else:
        print_warning("model.pkl NOT found")
        print_info("Run 'python train_model.py' to create model")

    # Check for training data (optional)
    if os.path.exists("training_data.csv"):
        print_success("training_data.csv found (training data)")
    else:
        print_warning("training_data.csv NOT found")
        print_info("Run 'python data_collection.py' to collect data")

    return all_present


def check_network():
    """Check network connectivity"""
    print_header("Network Check")

    try:
        import socket

        # Get hostname
        hostname = socket.gethostname()
        print_success(f"Hostname: {hostname}")

        # Get IP address
        ip_address = socket.gethostbyname(hostname)
        print_success(f"IP Address: {ip_address}")

        # Check if Flask port is available
        sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
        result = sock.connect_ex(("127.0.0.1", 5000))

        if result == 0:
            print_warning("Port 5000 is already in use")
            print_info("Stop any running Flask servers")
        else:
            print_success("Port 5000 is available")

        sock.close()
        return True

    except Exception as e:
        print_warning(f"Network check failed: {e}")
        return False


def print_summary(results):
    """Print overall summary"""
    print_header("Verification Summary")

    total_checks = len(results)
    passed_checks = sum(results.values())

    print_info(f"Total checks: {total_checks}")
    print_info(f"Passed: {passed_checks}")
    print_info(f"Failed: {total_checks - passed_checks}")

    if all(results.values()):
        print(f"\n{GREEN}✓ All checks passed! System is ready.{RESET}")
        print_info("\nNext steps:")
        print_info("1. python data_collection.py  → Collect training data")
        print_info("2. python train_model.py      → Train ML model")
        print_info("3. python run_detection.py    → Start detection server")
    else:
        print(f"\n{YELLOW}⚠ Some checks failed. Review errors above.{RESET}")
        print_info("\nRefer to README.md for troubleshooting")


def main():
    """Main verification routine"""
    print(f"\n{BLUE}{'=' * 60}{RESET}")
    print(f"{BLUE}{'Seizure Detection System'.center(60)}{RESET}")
    print(f"{BLUE}{'Setup Verification Script'.center(60)}{RESET}")
    print(f"{BLUE}{'=' * 60}{RESET}")

    results = {}

    # Run all checks
    results["Python Version"] = check_python_version()
    results["Python Packages"] = check_python_packages()
    results["Raspberry Pi Packages"] = check_raspberry_pi_packages()
    results["I2C Interface"] = check_i2c_interface()
    results["GPIO Access"] = check_gpio_access()
    results["Project Files"] = check_project_files()
    results["Network"] = check_network()

    # Print summary
    print_summary(results)

    print(f"\n{BLUE}{'=' * 60}{RESET}\n")


if __name__ == "__main__":
    main()
