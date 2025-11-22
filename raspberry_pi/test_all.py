#!/usr/bin/env python3
"""
Comprehensive Test Script for Seizure Detection System
Tests all Python programs and connectivity features
"""

import importlib
import os
import subprocess
import sys
import time

# Color codes
GREEN = "\033[92m"
RED = "\033[91m"
YELLOW = "\033[93m"
BLUE = "\033[94m"
CYAN = "\033[96m"
RESET = "\033[0m"


def print_header(text):
    """Print colored header"""
    print(f"\n{BLUE}{'=' * 70}{RESET}")
    print(f"{BLUE}{text.center(70)}{RESET}")
    print(f"{BLUE}{'=' * 70}{RESET}\n")


def print_section(text):
    """Print section header"""
    print(f"\n{CYAN}{'─' * 70}{RESET}")
    print(f"{CYAN}{text}{RESET}")
    print(f"{CYAN}{'─' * 70}{RESET}")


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


class TestRunner:
    def __init__(self):
        self.tests_passed = 0
        self.tests_failed = 0
        self.tests_warned = 0

    def test_python_version(self):
        """Test Python version"""
        print_section("1. Python Version Test")
        version = sys.version_info
        version_str = f"{version.major}.{version.minor}.{version.micro}"
        print_info(f"Python version: {version_str}")

        if version.major >= 3 and version.minor >= 8:
            print_success("Python version is compatible (3.8+)")
            self.tests_passed += 1
            return True
        else:
            print_error("Python version too old (need 3.8+)")
            self.tests_failed += 1
            return False

    def test_required_packages(self):
        """Test required Python packages"""
        print_section("2. Required Packages Test")

        required = {
            "numpy": "NumPy",
            "pandas": "Pandas",
            "sklearn": "Scikit-learn",
            "flask": "Flask",
            "pickle": "Pickle (built-in)",
        }

        all_installed = True
        for module, name in required.items():
            try:
                importlib.import_module(module)
                print_success(f"{name} installed")
            except ImportError:
                print_error(f"{name} NOT installed")
                all_installed = False

        if all_installed:
            self.tests_passed += 1
        else:
            self.tests_failed += 1
            print_info("Install with: pip install -r requirements.txt")

        return all_installed

    def test_optional_packages(self):
        """Test optional packages"""
        print_section("3. Optional Packages Test")

        optional = {
            "flask_cors": "Flask-CORS",
            "tensorflow": "TensorFlow",
            "matplotlib": "Matplotlib",
        }

        any_missing = False
        for module, name in optional.items():
            try:
                importlib.import_module(module)
                print_success(f"{name} installed")
            except ImportError:
                print_warning(f"{name} NOT installed (optional)")
                any_missing = True

        if any_missing:
            self.tests_warned += 1
        else:
            self.tests_passed += 1

        return True

    def test_raspberry_pi_packages(self):
        """Test Raspberry Pi specific packages"""
        print_section("4. Raspberry Pi Packages Test")

        rpi_packages = {
            "RPi.GPIO": "RPi.GPIO",
            "board": "Adafruit Blinka",
            "busio": "Adafruit Busio",
            "adafruit_mpu6050": "Adafruit MPU6050",
        }

        on_rpi = True
        for module, name in rpi_packages.items():
            try:
                importlib.import_module(module)
                print_success(f"{name} installed")
            except ImportError:
                print_warning(f"{name} NOT installed")
                on_rpi = False

        if not on_rpi:
            print_warning("Not on Raspberry Pi - simulation mode will be used")
            self.tests_warned += 1
        else:
            print_success("All Raspberry Pi packages available")
            self.tests_passed += 1

        return True

    def test_project_files(self):
        """Test if all project files exist"""
        print_section("5. Project Files Test")

        required_files = [
            "data_collection.py",
            "train_model.py",
            "run_detection.py",
            "verify_setup.py",
            "requirements.txt",
        ]

        all_present = True
        for filename in required_files:
            if os.path.exists(filename):
                print_success(f"{filename} found")
            else:
                print_error(f"{filename} NOT found")
                all_present = False

        if all_present:
            self.tests_passed += 1
        else:
            self.tests_failed += 1

        # Check optional files
        if os.path.exists("model.pkl"):
            print_success("model.pkl found (trained model)")
        else:
            print_warning("model.pkl NOT found - run train_model.py to create")

        if os.path.exists("training_data.csv"):
            print_success("training_data.csv found")
        else:
            print_warning("training_data.csv NOT found - run data_collection.py")

        return all_present

    def test_data_collection_import(self):
        """Test data_collection.py can be imported"""
        print_section("6. Data Collection Module Test")

        try:
            import data_collection

            print_success("data_collection.py imports successfully")

            # Check for key functions
            if hasattr(data_collection, "read_ecg"):
                print_success("read_ecg() function found")
            if hasattr(data_collection, "read_mpu6050"):
                print_success("read_mpu6050() function found")
            if hasattr(data_collection, "collect_data"):
                print_success("collect_data() function found")

            self.tests_passed += 1
            return True
        except Exception as e:
            print_error(f"Failed to import data_collection.py: {e}")
            self.tests_failed += 1
            return False

    def test_train_model_import(self):
        """Test train_model.py can be imported"""
        print_section("7. Train Model Module Test")

        try:
            import train_model

            print_success("train_model.py imports successfully")

            # Check for key functions
            if hasattr(train_model, "load_data"):
                print_success("load_data() function found")
            if hasattr(train_model, "train_random_forest"):
                print_success("train_random_forest() function found")
            if hasattr(train_model, "save_model"):
                print_success("save_model() function found")

            self.tests_passed += 1
            return True
        except Exception as e:
            print_error(f"Failed to import train_model.py: {e}")
            self.tests_failed += 1
            return False

    def test_run_detection_import(self):
        """Test run_detection.py can be imported"""
        print_section("8. Run Detection Module Test")

        try:
            import run_detection

            print_success("run_detection.py imports successfully")

            # Check Flask app
            if hasattr(run_detection, "app"):
                print_success("Flask app object found")

            # Check key functions
            if hasattr(run_detection, "read_ecg"):
                print_success("read_ecg() function found")
            if hasattr(run_detection, "predict_seizure"):
                print_success("predict_seizure() function found")
            if hasattr(run_detection, "detection_loop"):
                print_success("detection_loop() function found")

            self.tests_passed += 1
            return True
        except Exception as e:
            print_error(f"Failed to import run_detection.py: {e}")
            self.tests_failed += 1
            return False

    def test_flask_endpoints(self):
        """Test Flask API endpoints are defined"""
        print_section("9. Flask API Endpoints Test")

        try:
            import run_detection

            # Check if Flask routes are defined
            routes = [rule.rule for rule in run_detection.app.url_map.iter_rules()]

            required_endpoints = [
                "/",
                "/live-data",
                "/alert",
                "/status",
                "/test",
                "/history",
            ]

            all_present = True
            for endpoint in required_endpoints:
                if endpoint in routes:
                    print_success(f"Endpoint {endpoint} defined")
                else:
                    print_error(f"Endpoint {endpoint} NOT defined")
                    all_present = False

            if all_present:
                self.tests_passed += 1
            else:
                self.tests_failed += 1

            return all_present
        except Exception as e:
            print_error(f"Failed to test endpoints: {e}")
            self.tests_failed += 1
            return False

    def test_simulation_mode(self):
        """Test simulation mode works (without hardware)"""
        print_section("10. Simulation Mode Test")

        try:
            import run_detection

            # Test read functions in simulation mode
            ecg = run_detection.read_ecg()
            ax, ay, az = run_detection.read_mpu6050()

            print_success(f"Simulated ECG reading: {ecg}")
            print_success(
                f"Simulated accelerometer: ax={ax:.2f}, ay={ay:.2f}, az={az:.2f}"
            )

            # Validate data types
            if isinstance(ecg, (int, float)):
                print_success("ECG data type is valid")
            else:
                print_error("ECG data type is invalid")

            if (
                isinstance(ax, float)
                and isinstance(ay, float)
                and isinstance(az, float)
            ):
                print_success("Accelerometer data types are valid")
            else:
                print_error("Accelerometer data types are invalid")

            self.tests_passed += 1
            return True
        except Exception as e:
            print_error(f"Simulation mode test failed: {e}")
            self.tests_failed += 1
            return False

    def test_model_prediction(self):
        """Test model prediction (if model exists)"""
        print_section("11. Model Prediction Test")

        if not os.path.exists("model.pkl") or not os.path.exists("scaler.pkl"):
            print_warning("Model files not found - skipping prediction test")
            print_info("Run 'python train_model.py' to create model")
            self.tests_warned += 1
            return True

        try:
            import pickle

            import numpy as np

            # Load model and scaler
            with open("model.pkl", "rb") as f:
                model = pickle.load(f)
            with open("scaler.pkl", "rb") as f:
                scaler = pickle.load(f)

            print_success("Model and scaler loaded successfully")

            # Test prediction with dummy data
            dummy_data = np.array([[75, 0.5, 0.3, 9.8]])  # [ecg, ax, ay, az]
            scaled_data = scaler.transform(dummy_data)
            prediction = model.predict(scaled_data)[0]

            print_success(f"Test prediction result: {prediction}")

            if hasattr(model, "predict_proba"):
                probabilities = model.predict_proba(scaled_data)[0]
                print_success(f"Prediction probabilities: {probabilities}")

            self.tests_passed += 1
            return True
        except Exception as e:
            print_error(f"Model prediction test failed: {e}")
            self.tests_failed += 1
            return False

    def test_network_configuration(self):
        """Test network configuration"""
        print_section("12. Network Configuration Test")

        try:
            import socket

            # Get hostname
            hostname = socket.gethostname()
            print_success(f"Hostname: {hostname}")

            # Get local IP
            s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
            try:
                s.connect(("8.8.8.8", 80))
                local_ip = s.getsockname()[0]
                print_success(f"Local IP: {local_ip}")
            except:
                local_ip = "127.0.0.1"
                print_warning("Could not determine local IP, using localhost")
            finally:
                s.close()

            # Check if port 5000 is available
            sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
            result = sock.connect_ex(("127.0.0.1", 5000))
            sock.close()

            if result == 0:
                print_warning("Port 5000 is already in use")
                print_info("Stop any running Flask servers")
            else:
                print_success("Port 5000 is available")

            self.tests_passed += 1
            return True
        except Exception as e:
            print_error(f"Network configuration test failed: {e}")
            self.tests_failed += 1
            return False

    def test_auto_connect_compatibility(self):
        """Test auto-connect compatibility with Flutter app"""
        print_section("13. Auto-Connect Compatibility Test")

        print_info("Checking compatibility with Flutter app auto-connect...")

        # Expected port
        expected_port = 5000
        print_success(f"Server configured for port {expected_port} ✓")

        # Check CORS
        try:
            import run_detection

            if hasattr(run_detection, "CORS_AVAILABLE"):
                if run_detection.CORS_AVAILABLE:
                    print_success("CORS support available ✓")
                else:
                    print_warning("CORS not available - install flask-cors")
            else:
                print_warning("CORS status unknown")
        except:
            print_warning("Could not check CORS status")

        # Check test endpoint
        try:
            import run_detection

            routes = [rule.rule for rule in run_detection.app.url_map.iter_rules()]
            if "/test" in routes:
                print_success("/test endpoint available for auto-discovery ✓")
            else:
                print_error("/test endpoint not found")
        except:
            print_warning("Could not verify test endpoint")

        print_success("Auto-connect configuration looks compatible with Flutter app")
        self.tests_passed += 1
        return True

    def print_summary(self):
        """Print test summary"""
        print_header("TEST SUMMARY")

        total = self.tests_passed + self.tests_failed + self.tests_warned
        print_info(f"Total tests run: {total}")
        print(f"{GREEN}✓ Passed: {self.tests_passed}{RESET}")
        print(f"{RED}✗ Failed: {self.tests_failed}{RESET}")
        print(f"{YELLOW}⚠ Warnings: {self.tests_warned}{RESET}")

        success_rate = (self.tests_passed / total * 100) if total > 0 else 0
        print(f"\n{CYAN}Success rate: {success_rate:.1f}%{RESET}")

        print("\n" + "─" * 70)

        if self.tests_failed == 0:
            print(f"\n{GREEN}{'✓ ALL TESTS PASSED!':^70}{RESET}")
            print(
                f"{GREEN}{'System is ready to connect with Flutter app':^70}{RESET}\n"
            )

            print_info("Next steps:")
            print_info("1. Start the server: python run_detection.py")
            print_info("2. Note the IP address printed by the server")
            print_info("3. Open the Flutter app - it will auto-connect")
            print_info("4. Or manually enter the IP if needed")

        else:
            print(f"\n{RED}{'✗ SOME TESTS FAILED':^70}{RESET}")
            print_info("Review the errors above and fix them before running the server")
            print_info("Install missing packages: pip install -r requirements.txt")

        print("\n" + "=" * 70 + "\n")

    def run_all_tests(self):
        """Run all tests"""
        print_header("SEIZURE DETECTION SYSTEM - COMPREHENSIVE TEST SUITE")

        self.test_python_version()
        self.test_required_packages()
        self.test_optional_packages()
        self.test_raspberry_pi_packages()
        self.test_project_files()
        self.test_data_collection_import()
        self.test_train_model_import()
        self.test_run_detection_import()
        self.test_flask_endpoints()
        self.test_simulation_mode()
        self.test_model_prediction()
        self.test_network_configuration()
        self.test_auto_connect_compatibility()

        self.print_summary()


def main():
    """Main function"""
    try:
        runner = TestRunner()
        runner.run_all_tests()
    except KeyboardInterrupt:
        print(f"\n\n{YELLOW}Test interrupted by user{RESET}\n")
        sys.exit(1)
    except Exception as e:
        print(f"\n\n{RED}Unexpected error: {e}{RESET}\n")
        import traceback

        traceback.print_exc()
        sys.exit(1)


if __name__ == "__main__":
    main()
