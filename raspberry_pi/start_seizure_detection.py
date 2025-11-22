#!/usr/bin/env python3
"""
Professional Seizure Detection System - Startup Script
=====================================================

Intelligent startup script that automatically determines the best mode
to run the seizure detection system based on available hardware and
user preferences.

Features:
- Hardware detection and initialization
- Automatic mode selection (demo vs hardware)
- Dependency checking and installation
- Professional logging and error handling
- System health monitoring
- Graceful shutdown handling

Usage:
    python start_seizure_detection.py [options]

Options:
    --mode demo      : Force demo mode (simulated sensors)
    --mode hardware  : Force hardware mode (real sensors)
    --port 5000      : Custom port (default: 5000)
    --host 0.0.0.0   : Custom host (default: 0.0.0.0)
    --debug          : Enable debug mode
    --check          : Only check system status, don't start
    --install-deps   : Install missing dependencies

Author: Seizure Detection Team
Version: 2.0.0
License: MIT
"""

import argparse
import json
import logging
import os
import platform
import subprocess
import sys
import time
from datetime import datetime
from pathlib import Path
from typing import Dict, List, Optional, Tuple

# Setup basic logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s | %(levelname)-8s | %(name)-12s | %(message)s',
    datefmt='%Y-%m-%d %H:%M:%S'
)

logger = logging.getLogger('StartupScript')

class SystemChecker:
    """System compatibility and dependency checker"""

    def __init__(self):
        self.system_info = self._get_system_info()
        self.missing_packages = []
        self.hardware_available = False
        self.model_available = False

    def _get_system_info(self) -> Dict:
        """Get comprehensive system information"""
        return {
            'platform': platform.system(),
            'machine': platform.machine(),
            'python_version': platform.python_version(),
            'is_raspberry_pi': self._is_raspberry_pi(),
            'working_directory': str(Path.cwd()),
            'timestamp': datetime.now().isoformat()
        }

    def _is_raspberry_pi(self) -> bool:
        """Detect if running on Raspberry Pi"""
        try:
            with open('/proc/cpuinfo', 'r') as f:
                cpuinfo = f.read()
                return 'BCM' in cpuinfo and 'ARM' in cpuinfo
        except:
            return platform.machine().startswith('arm')

    def check_python_version(self) -> bool:
        """Check if Python version is compatible"""
        version = sys.version_info
        if version.major >= 3 and version.minor >= 8:
            logger.info(f"✓ Python {version.major}.{version.minor}.{version.micro} - Compatible")
            return True
        else:
            logger.error(f"✗ Python {version.major}.{version.minor}.{version.micro} - Requires Python 3.8+")
            return False

    def check_dependencies(self) -> Dict[str, bool]:
        """Check all required dependencies"""
        logger.info("Checking Python dependencies...")

        # Core dependencies (required for both modes)
        core_deps = [
            'numpy', 'pandas', 'scikit-learn', 'flask', 'flask_cors', 'requests'
        ]

        # Hardware-specific dependencies (only for Raspberry Pi)
        hardware_deps = [
            'RPi.GPIO', 'board', 'busio', 'adafruit_mpu6050'
        ] if self.system_info['is_raspberry_pi'] else []

        results = {}

        # Check core dependencies
        for package in core_deps:
            results[package] = self._check_package(package)

        # Check hardware dependencies
        for package in hardware_deps:
            results[package] = self._check_package(package, optional=True)

        # Determine hardware availability
        self.hardware_available = (
            self.system_info['is_raspberry_pi'] and
            all(results.get(dep, False) for dep in hardware_deps if dep in results)
        )

        return results

    def _check_package(self, package_name: str, optional: bool = False) -> bool:
        """Check if a specific package is available"""
        try:
            # Handle special package names
            import_name = {
                'flask_cors': 'flask_cors',
                'RPi.GPIO': 'RPi.GPIO',
                'adafruit_mpu6050': 'adafruit_mpu6050'
            }.get(package_name, package_name)

            __import__(import_name)
            logger.info(f"  ✓ {package_name}")
            return True
        except ImportError:
            level = logging.WARNING if optional else logging.ERROR
            symbol = "⚠" if optional else "✗"
            logger.log(level, f"  {symbol} {package_name} {'(optional)' if optional else '(required)'}")
            if not optional:
                self.missing_packages.append(package_name)
            return False

    def check_model_files(self) -> bool:
        """Check if ML model files exist"""
        model_file = Path("model.pkl")
        scaler_file = Path("scaler.pkl")

        if model_file.exists() and scaler_file.exists():
            logger.info("✓ ML model files found")
            self.model_available = True
            return True
        else:
            logger.warning("⚠ ML model files missing - will be created automatically")
            self.model_available = False
            return False

    def get_recommended_mode(self) -> str:
        """Determine the best mode to run based on system capabilities"""
        if self.hardware_available and self.system_info['is_raspberry_pi']:
            return 'hardware'
        else:
            return 'demo'

class DependencyInstaller:
    """Automatic dependency installer"""

    def __init__(self):
        self.pip_cmd = self._get_pip_command()

    def _get_pip_command(self) -> List[str]:
        """Get the appropriate pip command"""
        for cmd in [['pip3'], ['pip'], [sys.executable, '-m', 'pip']]:
            try:
                result = subprocess.run(
                    cmd + ['--version'],
                    capture_output=True,
                    text=True,
                    timeout=10
                )
                if result.returncode == 0:
                    return cmd
            except:
                continue

        logger.error("No pip command found!")
        return ['pip3']  # Fallback

    def install_requirements(self) -> bool:
        """Install dependencies from requirements.txt"""
        requirements_file = Path("requirements.txt")

        if not requirements_file.exists():
            logger.error("requirements.txt not found!")
            return False

        try:
            logger.info("Installing dependencies from requirements.txt...")
            cmd = self.pip_cmd + ['install', '-r', str(requirements_file)]

            result = subprocess.run(
                cmd,
                capture_output=True,
                text=True,
                timeout=300  # 5 minutes timeout
            )

            if result.returncode == 0:
                logger.info("✓ Dependencies installed successfully")
                return True
            else:
                logger.error(f"✗ Failed to install dependencies: {result.stderr}")
                return False

        except subprocess.TimeoutExpired:
            logger.error("✗ Dependency installation timed out")
            return False
        except Exception as e:
            logger.error(f"✗ Error installing dependencies: {e}")
            return False

    def install_specific_packages(self, packages: List[str]) -> bool:
        """Install specific packages"""
        if not packages:
            return True

        try:
            logger.info(f"Installing missing packages: {', '.join(packages)}")
            cmd = self.pip_cmd + ['install'] + packages

            result = subprocess.run(
                cmd,
                capture_output=True,
                text=True,
                timeout=180  # 3 minutes timeout
            )

            if result.returncode == 0:
                logger.info("✓ Missing packages installed successfully")
                return True
            else:
                logger.error(f"✗ Failed to install packages: {result.stderr}")
                return False

        except Exception as e:
            logger.error(f"✗ Error installing packages: {e}")
            return False

class SeizureDetectionLauncher:
    """Main launcher for the seizure detection system"""

    def __init__(self):
        self.checker = SystemChecker()
        self.installer = DependencyInstaller()

    def print_banner(self):
        """Print professional startup banner"""
        banner = """
╔══════════════════════════════════════════════════════════════════════════════╗
║                                                                              ║
║               🫀 PROFESSIONAL SEIZURE DETECTION SYSTEM 🫀                   ║
║                                                                              ║
║                          AI-Powered Health Monitoring                       ║
║                              Version 2.0.0                                  ║
║                                                                              ║
╚══════════════════════════════════════════════════════════════════════════════╝
        """
        print(banner)

        # System information
        info = self.checker.system_info
        print(f"System: {info['platform']} ({info['machine']})")
        print(f"Python: {info['python_version']}")
        print(f"Raspberry Pi: {'Yes' if info['is_raspberry_pi'] else 'No'}")
        print(f"Working Directory: {info['working_directory']}")
        print("=" * 80)

    def check_system(self) -> bool:
        """Perform comprehensive system check"""
        logger.info("Performing system compatibility check...")

        # Check Python version
        if not self.checker.check_python_version():
            return False

        # Check dependencies
        deps_status = self.checker.check_dependencies()

        # Check model files
        self.checker.check_model_files()

        # Report status
        logger.info("\n" + "=" * 60)
        logger.info("SYSTEM STATUS SUMMARY")
        logger.info("=" * 60)
        logger.info(f"Hardware Support: {'Available' if self.checker.hardware_available else 'Not Available'}")
        logger.info(f"ML Model: {'Ready' if self.checker.model_available else 'Will be created'}")
        logger.info(f"Recommended Mode: {self.checker.get_recommended_mode().upper()}")

        if self.checker.missing_packages:
            logger.info(f"Missing Packages: {', '.join(self.checker.missing_packages)}")
        else:
            logger.info("All required packages: Available")

        logger.info("=" * 60)

        return len(self.checker.missing_packages) == 0

    def install_dependencies(self, install_missing_only: bool = True) -> bool:
        """Install missing dependencies"""
        if install_missing_only and self.checker.missing_packages:
            return self.installer.install_specific_packages(self.checker.missing_packages)
        elif not install_missing_only:
            return self.installer.install_requirements()

        return True  # Nothing to install

    def create_model_if_needed(self):
        """Create ML model if it doesn't exist"""
        if not self.checker.model_available:
            logger.info("Creating ML model for demo purposes...")
            try:
                # Import and run model creation
                from create_demo_model import main as create_model
                success = create_model()
                if success:
                    logger.info("✓ ML model created successfully")
                    self.checker.model_available = True
                else:
                    logger.error("✗ Failed to create ML model")
            except ImportError:
                logger.error("✗ Model creation script not found")
            except Exception as e:
                logger.error(f"✗ Error creating model: {e}")

    def launch_detection_system(self, mode: str, host: str = "0.0.0.0", port: int = 5000, debug: bool = False):
        """Launch the appropriate detection system"""
        logger.info(f"Launching seizure detection system in {mode.upper()} mode...")
        logger.info(f"Server will run on http://{host}:{port}")

        try:
            if mode == 'demo':
                logger.info("Starting DEMO mode with simulated sensors...")
                from demo_detection import main as demo_main
                demo_main()

            elif mode == 'hardware':
                if not self.checker.hardware_available:
                    logger.error("Hardware mode requested but hardware not available!")
                    logger.info("Falling back to DEMO mode...")
                    from demo_detection import main as demo_main
                    demo_main()
                else:
                    logger.info("Starting HARDWARE mode with real sensors...")
                    from real_detection import main as hardware_main
                    hardware_main()
            else:
                logger.error(f"Unknown mode: {mode}")
                return False

        except KeyboardInterrupt:
            logger.info("\nShutdown signal received. Stopping system...")
        except ImportError as e:
            logger.error(f"Failed to import detection module: {e}")
            return False
        except Exception as e:
            logger.error(f"Error launching detection system: {e}")
            import traceback
            logger.error(traceback.format_exc())
            return False

        return True

def main():
    """Main function with argument parsing"""
    parser = argparse.ArgumentParser(
        description="Professional Seizure Detection System Launcher",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
Examples:
  python start_seizure_detection.py                    # Auto-detect best mode
  python start_seizure_detection.py --mode demo        # Force demo mode
  python start_seizure_detection.py --mode hardware    # Force hardware mode
  python start_seizure_detection.py --check            # Only check system
  python start_seizure_detection.py --install-deps     # Install dependencies
  python start_seizure_detection.py --port 8080        # Custom port
        """
    )

    parser.add_argument(
        '--mode',
        choices=['demo', 'hardware', 'auto'],
        default='auto',
        help='Detection mode (default: auto-detect)'
    )

    parser.add_argument(
        '--host',
        default='0.0.0.0',
        help='Server host address (default: 0.0.0.0)'
    )

    parser.add_argument(
        '--port',
        type=int,
        default=5000,
        help='Server port (default: 5000)'
    )

    parser.add_argument(
        '--debug',
        action='store_true',
        help='Enable debug mode'
    )

    parser.add_argument(
        '--check',
        action='store_true',
        help='Only perform system check, don\'t start server'
    )

    parser.add_argument(
        '--install-deps',
        action='store_true',
        help='Install missing dependencies'
    )

    args = parser.parse_args()

    # Initialize launcher
    launcher = SeizureDetectionLauncher()

    # Print banner
    launcher.print_banner()

    # Perform system check
    system_ready = launcher.check_system()

    # Install dependencies if requested
    if args.install_deps:
        logger.info("Installing dependencies...")
        if launcher.install_dependencies(install_missing_only=False):
            logger.info("Dependencies installed successfully. Please restart.")
            return 0
        else:
            logger.error("Failed to install dependencies!")
            return 1

    # If only checking, exit here
    if args.check:
        return 0 if system_ready else 1

    # Install missing dependencies if needed
    if not system_ready:
        logger.info("Installing missing dependencies...")
        if not launcher.install_dependencies():
            logger.error("Failed to install missing dependencies!")
            return 1

    # Create model if needed
    launcher.create_model_if_needed()

    # Determine mode
    if args.mode == 'auto':
        mode = launcher.checker.get_recommended_mode()
        logger.info(f"Auto-detected mode: {mode.upper()}")
    else:
        mode = args.mode

    # Launch system
    try:
        success = launcher.launch_detection_system(
            mode=mode,
            host=args.host,
            port=args.port,
            debug=args.debug
        )
        return 0 if success else 1

    except KeyboardInterrupt:
        logger.info("\nGraceful shutdown completed.")
        return 0
    except Exception as e:
        logger.error(f"Fatal error: {e}")
        return 1

if __name__ == "__main__":
    exit(main())
