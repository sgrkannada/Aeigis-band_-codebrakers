#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Professional Seizure Detection System - DEMO Mode
===============================================

A comprehensive seizure detection system with simulated sensors for demonstration.
Features real-time monitoring, machine learning prediction, and emergency response.

This demo version:
- Uses simulated ECG and accelerometer data
- No hardware required - perfect for demonstrations
- Includes professional logging and error handling
- Provides comprehensive API endpoints for mobile app integration
- Implements proper emergency response protocols

Author: Seizure Detection Team
Version: 2.0.0
License: MIT
"""

import json
import logging
import pickle
import random
import socket
import threading
import time
from datetime import datetime, timezone
from pathlib import Path
from typing import Dict, List, Optional, Tuple

import numpy as np
from flask import Flask, jsonify, request
from flask_cors import CORS

# Try to import keyboard input handling
try:
    import msvcrt  # Windows

    KEYBOARD_AVAILABLE = "msvcrt"
except ImportError:
    try:
        import select
        import sys

        KEYBOARD_AVAILABLE = "unix"
    except ImportError:
        KEYBOARD_AVAILABLE = None


# Check if model exists, if not create it
def ensure_demo_model_exists():
    """Create demo model if it doesn't exist"""
    if not Path("model.pkl").exists() or not Path("scaler.pkl").exists():
        print("Creating demo model and scaler...")
        try:
            from sklearn.ensemble import RandomForestClassifier
            from sklearn.preprocessing import StandardScaler

            # Create a simple demo model
            X_demo = np.random.rand(100, 4)  # 100 samples, 4 features (ecg, ax, ay, az)
            y_demo = np.random.randint(0, 2, 100)  # Random binary labels

            # Train model
            model = RandomForestClassifier(n_estimators=10, random_state=42)
            model.fit(X_demo, y_demo)

            # Create scaler
            scaler = StandardScaler()
            scaler.fit(X_demo)

            # Save model and scaler
            with open("model.pkl", "wb") as f:
                pickle.dump(model, f)
            with open("scaler.pkl", "wb") as f:
                pickle.dump(scaler, f)

            print("[OK] Demo model and scaler created successfully!")

        except ImportError:
            print("WARNING: scikit-learn not installed. Using dummy model.")

            # Create dummy model that always returns 0 with 0.5 confidence
            class DummyModel:
                def predict(self, X):
                    return np.zeros(len(X), dtype=int)

                def predict_proba(self, X):
                    return np.array([[0.5, 0.5] for _ in range(len(X))])

            class DummyScaler:
                def transform(self, X):
                    return X

                def fit(self, X):
                    return self

            with open("model.pkl", "wb") as f:
                pickle.dump(DummyModel(), f)
            with open("scaler.pkl", "wb") as f:
                pickle.dump(DummyScaler(), f)

            print("[OK] Dummy model created for demo purposes!")


# Ensure model exists before proceeding
ensure_demo_model_exists()

# ============================================================================
# CONFIGURATION
# ============================================================================


class Config:
    """Application configuration"""

    # Model files
    MODEL_FILE = "model.pkl"
    SCALER_FILE = "scaler.pkl"

    # Monitoring settings
    SAMPLE_INTERVAL = 0.1  # 100ms between readings
    ANALYSIS_WINDOW = 15  # Analyze 15 seconds of data
    SAMPLES_PER_WINDOW = int(ANALYSIS_WINDOW / SAMPLE_INTERVAL)

    # Detection thresholds
    SEIZURE_CONFIDENCE_THRESHOLD = 0.7  # 70% confidence required
    SEIZURE_PERCENTAGE_THRESHOLD = 0.3  # 30% of window must show seizure
    ALERT_COOLDOWN_SECONDS = 30  # Time between alerts

    # Simulation parameters
    SEIZURE_SIMULATION_CHANCE = 0.15  # 15% chance of simulated seizure data
    ECG_NORMAL_RANGE = (60, 85)  # Normal heart rate range
    ECG_SEIZURE_RANGE = (90, 130)  # Elevated heart rate during seizure
    ACCEL_NORMAL_RANGE = (-1.0, 1.0)  # Normal movement range
    ACCEL_SEIZURE_RANGE = (-4.0, 4.0)  # High movement during seizure

    # API settings
    API_HOST = "0.0.0.0"
    API_PORT = 5000
    API_DEBUG = False


# ============================================================================
# LOGGING SETUP
# ============================================================================


def setup_logging():
    """Configure professional logging"""
    logging.basicConfig(
        level=logging.INFO,
        format="%(asctime)s | %(levelname)-8s | %(name)-20s | %(message)s",
        datefmt="%Y-%m-%d %H:%M:%S",
    )

    # Create logger for this module
    logger = logging.getLogger("SeizureDetection")

    # Add file handler for persistent logging
    try:
        file_handler = logging.FileHandler("seizure_detection_demo.log")
        file_handler.setLevel(logging.INFO)
        file_formatter = logging.Formatter(
            "%(asctime)s | %(levelname)-8s | %(name)-20s | %(message)s"
        )
        file_handler.setFormatter(file_formatter)
        logger.addHandler(file_handler)
    except Exception as e:
        logger.warning(f"Could not create log file: {e}")

    return logger


logger = setup_logging()

# ============================================================================
# DATA MODELS
# ============================================================================


class SensorReading:
    """Represents a single sensor reading"""

    def __init__(
        self,
        ecg: int,
        ax: float,
        ay: float,
        az: float,
        timestamp: Optional[datetime] = None,
    ):
        self.ecg = ecg
        self.ax = ax
        self.ay = ay
        self.az = az
        self.timestamp = timestamp or datetime.now(timezone.utc)

    def to_dict(self) -> Dict:
        """Convert to dictionary for JSON serialization"""
        return {
            "ecg": self.ecg,
            "ax": round(self.ax, 3),
            "ay": round(self.ay, 3),
            "az": round(self.az, 3),
            "timestamp": self.timestamp.isoformat(),
        }


class PredictionResult:
    """Represents a seizure prediction result"""

    def __init__(self, prediction: int, confidence: float, reading: SensorReading):
        self.prediction = prediction
        self.confidence = confidence
        self.reading = reading
        self.timestamp = reading.timestamp

    @property
    def is_seizure(self) -> bool:
        """Check if this prediction indicates a seizure"""
        return self.prediction == 1

    def to_dict(self) -> Dict:
        """Convert to dictionary for JSON serialization"""
        result = self.reading.to_dict()
        result.update(
            {
                "prediction": self.prediction,
                "confidence": round(self.confidence, 4),
                "is_seizure": self.is_seizure,
            }
        )
        return result


class AnalysisWindow:
    """Represents an analysis window with multiple predictions"""

    def __init__(self, window_id: int, duration_seconds: int):
        self.window_id = window_id
        self.duration_seconds = duration_seconds
        self.predictions: List[PredictionResult] = []
        self.start_time = datetime.now(timezone.utc)

    def add_prediction(self, prediction: PredictionResult):
        """Add a prediction to this window"""
        self.predictions.append(prediction)

    @property
    def is_complete(self) -> bool:
        """Check if window has enough samples"""
        return len(self.predictions) >= Config.SAMPLES_PER_WINDOW

    @property
    def seizure_percentage(self) -> float:
        """Calculate percentage of seizure predictions in window"""
        if not self.predictions:
            return 0.0
        seizure_count = sum(1 for p in self.predictions if p.is_seizure)
        return seizure_count / len(self.predictions)

    @property
    def average_confidence(self) -> float:
        """Calculate average confidence of seizure predictions"""
        seizure_predictions = [p for p in self.predictions if p.is_seizure]
        if not seizure_predictions:
            return 0.0
        return sum(p.confidence for p in seizure_predictions) / len(seizure_predictions)

    @property
    def is_seizure_detected(self) -> bool:
        """Determine if this window indicates a seizure"""
        return (
            self.seizure_percentage >= Config.SEIZURE_PERCENTAGE_THRESHOLD
            and self.average_confidence >= Config.SEIZURE_CONFIDENCE_THRESHOLD
        )


# ============================================================================
# CORE DETECTION SYSTEM
# ============================================================================


class SeizureDetectionSystem:
    """Main seizure detection system"""

    def __init__(self):
        self.model = None
        self.scaler = None
        self.is_running = False
        self.detection_thread: Optional[threading.Thread] = None
        self.keyboard_thread: Optional[threading.Thread] = None
        self.current_window: Optional[AnalysisWindow] = None
        self.window_counter = 0
        self.last_alert_time = 0
        self.manual_seizure_trigger = False
        self.detection_thread: Optional[threading.Thread] = None

        # Current state for API
        self.latest_data = {
            "ecg": 0,
            "ax": 0.0,
            "ay": 0.0,
            "az": 0.0,
            "prediction": 0,
            "confidence": 0.0,
            "timestamp": "",
            "status": "System initializing...",
            "alert": False,
            "emergency": False,
            "samples_collected": 0,
            "window_progress": 0,
            "window_id": 0,
        }

        self.analysis_history: List[AnalysisWindow] = []

    def load_model(self) -> bool:
        """Load the trained model and scaler"""
        try:
            model_path = Path(Config.MODEL_FILE)
            scaler_path = Path(Config.SCALER_FILE)

            if not model_path.exists():
                logger.error(f"Model file not found: {Config.MODEL_FILE}")
                logger.info("Please run 'python create_demo_model.py' first")
                return False

            if not scaler_path.exists():
                logger.error(f"Scaler file not found: {Config.SCALER_FILE}")
                return False

            with open(model_path, "rb") as f:
                self.model = pickle.load(f)
            logger.info(f"Model loaded successfully from {Config.MODEL_FILE}")

            with open(scaler_path, "rb") as f:
                self.scaler = pickle.load(f)
            logger.info(f"Scaler loaded successfully from {Config.SCALER_FILE}")

            return True

        except Exception as e:
            logger.error(f"Error loading model: {e}")
            return False

    def simulate_sensor_reading(self) -> SensorReading:
        """Generate simulated sensor data"""
        # Determine if this should be a seizure-like reading
        is_seizure_simulation = random.random() < Config.SEIZURE_SIMULATION_CHANCE

        if is_seizure_simulation:
            # Simulate elevated heart rate and erratic movement
            ecg = random.randint(*Config.ECG_SEIZURE_RANGE)
            ax = random.uniform(*Config.ACCEL_SEIZURE_RANGE)
            ay = random.uniform(*Config.ACCEL_SEIZURE_RANGE)
            az = random.uniform(5, 15)  # Erratic Z-axis movement
        else:
            # Simulate normal readings
            ecg = random.randint(*Config.ECG_NORMAL_RANGE)
            ax = random.uniform(*Config.ACCEL_NORMAL_RANGE)
            ay = random.uniform(*Config.ACCEL_NORMAL_RANGE)
            az = random.uniform(9, 10.5)  # Mostly gravity

        return SensorReading(ecg, ax, ay, az)

    def predict_seizure(self, reading: SensorReading) -> PredictionResult:
        """Make seizure prediction based on sensor reading"""
        try:
            if not self.model or not self.scaler:
                raise ValueError("Model not loaded")

            # Prepare features
            features = np.array([[reading.ecg, reading.ax, reading.ay, reading.az]])
            features_scaled = self.scaler.transform(features)

            # Make prediction
            prediction = self.model.predict(features_scaled)[0]

            # Get confidence if available
            if hasattr(self.model, "predict_proba"):
                probabilities = self.model.predict_proba(features_scaled)[0]
                confidence = (
                    probabilities[1] if len(probabilities) > 1 else probabilities[0]
                )
            else:
                confidence = 1.0 if prediction == 1 else 0.0

            return PredictionResult(int(prediction), float(confidence), reading)

        except Exception as e:
            logger.error(f"Prediction error: {e}")
            return PredictionResult(0, 0.0, reading)

    def start_detection(self):
        """Start the detection system"""
        if self.is_running:
            logger.warning("Detection system already running")
            return

        if not self.model or not self.scaler:
            logger.error("Cannot start detection: Model not loaded")
            return

        self.is_running = True
        self.detection_thread = threading.Thread(
            target=self._detection_loop, daemon=True
        )
        self.detection_thread.start()

        # Start keyboard listener for manual trigger
        if KEYBOARD_AVAILABLE:
            self.keyboard_thread = threading.Thread(
                target=self._keyboard_listener, daemon=True
            )
            self.keyboard_thread.start()
            logger.info(
                "Detection system started (Press 'S' to manually trigger seizure)"
            )
        else:
            logger.info("Detection system started")

    def stop_detection(self):
        """Stop the detection system"""
        self.is_running = False
        if self.detection_thread:
            self.detection_thread.join(timeout=5)
        if self.keyboard_thread:
            self.keyboard_thread.join(timeout=1)
        logger.info("Detection system stopped")

    def _detection_loop(self):
        """Main detection loop"""
        logger.info("=" * 80)
        logger.info("SEIZURE DETECTION DEMO SYSTEM STARTED")
        logger.info("=" * 80)
        logger.info(f"Analysis Window: {Config.ANALYSIS_WINDOW} seconds")
        logger.info(f"Samples per Window: {Config.SAMPLES_PER_WINDOW}")
        logger.info(
            f"Seizure Confidence Threshold: {Config.SEIZURE_CONFIDENCE_THRESHOLD:.1%}"
        )
        logger.info(
            f"Seizure Percentage Threshold: {Config.SEIZURE_PERCENTAGE_THRESHOLD:.1%}"
        )
        logger.info("=" * 80)

        while self.is_running:
            try:
                self._process_analysis_window()
            except Exception as e:
                logger.error(f"Error in detection loop: {e}")
                time.sleep(1)

    def _process_analysis_window(self):
        """Process a single analysis window"""
        self.window_counter += 1
        window = AnalysisWindow(self.window_counter, Config.ANALYSIS_WINDOW)
        self.current_window = window

        logger.info(f"\nStarting Analysis Window #{self.window_counter}")
        logger.info("-" * 60)

        # Collect data for the analysis window
        for i in range(Config.SAMPLES_PER_WINDOW):
            if not self.is_running:
                break

            # Get sensor reading and prediction
            reading = self.simulate_sensor_reading()
            prediction = self.predict_seizure(reading)
            window.add_prediction(prediction)

            # Update API data
            progress = ((i + 1) / Config.SAMPLES_PER_WINDOW) * 100
            self.latest_data = {
                "ecg": reading.ecg,
                "ax": reading.ax,
                "ay": reading.ay,
                "az": reading.az,
                "prediction": prediction.prediction,
                "confidence": prediction.confidence,
                "timestamp": reading.timestamp.isoformat(),
                "status": f"Collecting data... {i + 1}/{Config.SAMPLES_PER_WINDOW}",
                "alert": False,
                "emergency": False,
                "samples_collected": i + 1,
                "window_progress": round(progress, 1),
                "window_id": self.window_counter,
            }

            # Log progress periodically
            if (i + 1) % 50 == 0:
                logger.info(
                    f"Progress: {i + 1}/{Config.SAMPLES_PER_WINDOW} samples collected"
                )

            time.sleep(Config.SAMPLE_INTERVAL)

        # Analyze the completed window
        self._analyze_window(window)

        # Store in history
        self.analysis_history.append(window)
        if len(self.analysis_history) > 10:  # Keep last 10 windows
            self.analysis_history.pop(0)

    def _analyze_window(self, window: AnalysisWindow):
        """Analyze a completed window for seizure activity"""
        logger.info("\nAnalyzing Window...")
        logger.info("-" * 40)
        logger.info(f"Total Samples: {len(window.predictions)}")

        seizure_count = sum(1 for p in window.predictions if p.is_seizure)
        logger.info(f"Seizure Detections: {seizure_count}")
        logger.info(f"Seizure Percentage: {window.seizure_percentage:.1%}")
        logger.info(f"Average Confidence: {window.average_confidence:.1%}")

        # Determine if emergency
        is_emergency = window.is_seizure_detected
        status = "SEIZURE DETECTED - EMERGENCY!" if is_emergency else "Normal"

        # Update API data with final analysis
        self.latest_data.update(
            {
                "status": status,
                "alert": is_emergency,
                "emergency": is_emergency,
                "window_progress": 100,
                "samples_collected": len(window.predictions),
            }
        )

        if is_emergency:
            self._handle_emergency_alert(window)
        else:
            logger.info("✓ Window Analysis: NORMAL - No significant seizure activity")

        logger.info("-" * 60)

    def _handle_emergency_alert(self, window: AnalysisWindow):
        """Handle emergency seizure alert"""
        current_time = time.time()

        # Check cooldown
        if current_time - self.last_alert_time < Config.ALERT_COOLDOWN_SECONDS:
            remaining = int(
                Config.ALERT_COOLDOWN_SECONDS - (current_time - self.last_alert_time)
            )
            logger.warning(f"Alert in cooldown (wait {remaining}s)")
            return

        self.last_alert_time = current_time

        logger.critical("=" * 80)
        logger.critical("!!! SEIZURE EMERGENCY DETECTED !!!")
        logger.critical("=" * 80)
        logger.critical(f"Window #{window.window_id} Analysis:")
        logger.critical(
            f"  * Seizure Activity: {window.seizure_percentage:.1%} of window"
        )
        logger.critical(f"  * Confidence Level: {window.average_confidence:.1%}")
        logger.critical(f"  * Duration Analyzed: {window.duration_seconds} seconds")
        logger.critical(
            f"  * Seizure Samples: {sum(1 for p in window.predictions if p.is_seizure)}/{len(window.predictions)}"
        )
        logger.critical("")
        logger.critical("EMERGENCY RESPONSE ACTIVATED:")
        logger.critical("     [X] Mobile app SOS triggered")
        logger.critical("     [X] Alert sent to emergency contacts")
        logger.critical("     [X] System alarm activated")
        logger.critical("     [X] Phone vibrating")
        logger.critical("     [X] Emergency contacts notified")
        logger.critical("=" * 80)

    def _keyboard_listener(self):
        """Listen for keyboard input to manually trigger seizure"""
        logger.info(
            "Keyboard listener started - Press 'S' key to trigger manual seizure alert"
        )

        if KEYBOARD_AVAILABLE == "msvcrt":
            # Windows
            while self.is_running:
                try:
                    if msvcrt.kbhit():
                        key = msvcrt.getch().decode("utf-8").lower()
                        if key == "s":
                            self._trigger_manual_seizure()
                    time.sleep(0.1)
                except Exception as e:
                    logger.error(f"Keyboard listener error: {e}")
                    time.sleep(1)

        elif KEYBOARD_AVAILABLE == "unix":
            # Unix/Linux
            import sys
            import termios
            import tty

            old_settings = termios.tcgetattr(sys.stdin)
            try:
                tty.setcbreak(sys.stdin.fileno())
                while self.is_running:
                    try:
                        if select.select([sys.stdin], [], [], 0.1)[0]:
                            key = sys.stdin.read(1).lower()
                            if key == "s":
                                self._trigger_manual_seizure()
                    except Exception as e:
                        logger.error(f"Keyboard listener error: {e}")
                        time.sleep(1)
            finally:
                termios.tcsetattr(sys.stdin, termios.TCSADRAIN, old_settings)

    def _trigger_manual_seizure(self):
        """Manually trigger a seizure alert for demo purposes"""
        logger.info("")
        logger.info("=" * 80)
        logger.info("MANUAL SEIZURE TRIGGER ACTIVATED (Demo Mode)")
        logger.info("=" * 80)

        # Create a demo seizure window
        demo_window = AnalysisWindow(
            window_id=self.window_counter, duration_seconds=Config.ANALYSIS_WINDOW
        )
        self.window_counter += 1

        # Generate seizure-like predictions
        for i in range(Config.SAMPLES_PER_WINDOW):
            reading = SensorReading(
                ecg=random.randint(95, 125),  # Elevated heart rate
                ax=random.uniform(-4.0, 4.0),
                ay=random.uniform(-4.0, 4.0),
                az=random.uniform(5.0, 15.0),
            )
            # High confidence seizure prediction
            prediction = PredictionResult(1, 0.95, reading)
            demo_window.add_prediction(prediction)

        # Store in history
        self.analysis_history.append(demo_window)

        # Update API data with emergency status BEFORE triggering alert
        self.latest_data.update(
            {
                "ecg": 115,  # Add ECG value
                "ax": 2.5,  # Add accelerometer values
                "ay": -2.1,
                "az": 8.5,
                "status": "SEIZURE DETECTED - EMERGENCY!",
                "alert": True,
                "emergency": True,
                "prediction": 1,
                "confidence": 0.95,
                "window_progress": 100,
                "samples_collected": len(demo_window.predictions),
                "window_id": demo_window.window_id,
                "timestamp": datetime.now(timezone.utc).isoformat(),
            }
        )

        logger.info("=" * 60)
        logger.info("API DATA UPDATED FOR EMERGENCY:")
        logger.info(f"  alert: {self.latest_data['alert']}")
        logger.info(f"  emergency: {self.latest_data['emergency']}")
        logger.info(f"  prediction: {self.latest_data['prediction']}")
        logger.info(f"  confidence: {self.latest_data['confidence']}")
        logger.info(f"  status: {self.latest_data['status']}")
        logger.info("=" * 60)
        logger.info("")
        logger.info("Flutter app should now detect seizure via /live-data endpoint")
        logger.info("Condition: alert=True AND prediction=1")
        logger.info("")

        # Trigger emergency alert
        self._handle_emergency_alert(demo_window)

        logger.info("Manual seizure alert sent to connected apps!")
        logger.info("=" * 80)
        logger.info("")


# ============================================================================
# FLASK API
# ============================================================================

# Initialize Flask app and detection system
app = Flask(__name__)
CORS(app)
detection_system = SeizureDetectionSystem()


def get_local_ip() -> str:
    """Get local IP address for connection info"""
    try:
        s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        s.connect(("8.8.8.8", 80))
        local_ip = s.getsockname()[0]
        s.close()
        return local_ip
    except Exception:
        return "127.0.0.1"


@app.route("/")
def api_home():
    """API home endpoint"""
    return jsonify(
        {
            "service": "Professional Seizure Detection API",
            "version": "2.0.0",
            "mode": "DEMO - Simulated Sensors",
            "status": "running" if detection_system.is_running else "stopped",
            "model_loaded": detection_system.model is not None,
            "analysis_window_seconds": Config.ANALYSIS_WINDOW,
            "samples_per_window": Config.SAMPLES_PER_WINDOW,
            "endpoints": {
                "/live-data": "Get live sensor data and prediction",
                "/alert": "Get seizure alert status",
                "/status": "Get detailed system status",
                "/test": "Test API connection",
                "/history": "Get recent detection history",
                "/windows": "Get analysis window history",
            },
        }
    )


@app.route("/live-data")
def get_live_data():
    """Get latest sensor data and prediction"""
    return jsonify(detection_system.latest_data)


@app.route("/alert")
def get_alert():
    """Get current alert status"""
    return jsonify(
        {
            "seizure": 1 if detection_system.latest_data["alert"] else 0,
            "emergency": detection_system.latest_data["emergency"],
            "status": detection_system.latest_data["status"],
            "confidence": detection_system.latest_data["confidence"],
            "timestamp": detection_system.latest_data["timestamp"],
            "window_id": detection_system.latest_data.get("window_id", 0),
        }
    )


@app.route("/status")
def get_status():
    """Get detailed system status"""
    return jsonify(
        {
            "system_status": "running" if detection_system.is_running else "stopped",
            "model_loaded": detection_system.model is not None,
            "scaler_loaded": detection_system.scaler is not None,
            "mode": "DEMO - Simulated Sensors",
            "config": {
                "analysis_window_seconds": Config.ANALYSIS_WINDOW,
                "samples_per_window": Config.SAMPLES_PER_WINDOW,
                "seizure_confidence_threshold": Config.SEIZURE_CONFIDENCE_THRESHOLD,
                "seizure_percentage_threshold": Config.SEIZURE_PERCENTAGE_THRESHOLD,
                "alert_cooldown_seconds": Config.ALERT_COOLDOWN_SECONDS,
            },
            "current_window": detection_system.window_counter,
            "windows_processed": len(detection_system.analysis_history),
            "last_update": detection_system.latest_data["timestamp"],
            "uptime_seconds": time.time(),
        }
    )


@app.route("/test")
def test_connection():
    """Test API connection"""
    return jsonify(
        {
            "message": "Professional Seizure Detection API - Connection successful!",
            "mode": "DEMO - Simulated Sensors",
            "timestamp": datetime.now(timezone.utc).isoformat(),
            "server_time": time.time(),
            "status": "healthy",
        }
    )


@app.route("/history")
def get_history():
    """Get recent sensor readings history"""
    if detection_system.current_window:
        recent_predictions = detection_system.current_window.predictions[-10:]
        history = [p.to_dict() for p in recent_predictions]
    else:
        history = []

    return jsonify(
        {
            "history": history,
            "count": len(history),
            "current_window": detection_system.window_counter,
        }
    )


@app.route("/windows")
def get_windows():
    """Get analysis window history"""
    windows_data = []
    for window in detection_system.analysis_history[-5:]:  # Last 5 windows
        windows_data.append(
            {
                "window_id": window.window_id,
                "start_time": window.start_time.isoformat(),
                "duration_seconds": window.duration_seconds,
                "total_samples": len(window.predictions),
                "seizure_count": sum(1 for p in window.predictions if p.is_seizure),
                "seizure_percentage": round(window.seizure_percentage * 100, 1),
                "average_confidence": round(window.average_confidence * 100, 1),
                "is_seizure_detected": window.is_seizure_detected,
            }
        )

    return jsonify(
        {
            "windows": windows_data,
            "total_windows_processed": len(detection_system.analysis_history),
        }
    )


@app.route("/debug", methods=["GET"])
def debug_state():
    """Debug endpoint to see current API state"""
    return jsonify(
        {
            "current_api_data": detection_system.latest_data,
            "is_running": detection_system.is_running,
            "window_counter": detection_system.window_counter,
            "last_alert_time": detection_system.last_alert_time,
            "windows_in_history": len(detection_system.analysis_history),
            "note": "This shows what the Flutter app receives from /live-data",
        }
    )


@app.route("/trigger-seizure", methods=["GET", "POST"])
def trigger_seizure():
    """Manually trigger a seizure alert - For testing/demo purposes"""
    try:
        logger.info("=" * 80)
        logger.info("API TRIGGER: Manual seizure alert triggered via API endpoint")
        logger.info("=" * 80)

        # Trigger the manual seizure
        detection_system._trigger_manual_seizure()

        return jsonify(
            {
                "success": True,
                "message": "Seizure alert triggered successfully!",
                "timestamp": datetime.now(timezone.utc).isoformat(),
                "alert_sent": True,
            }
        )
    except Exception as e:
        logger.error(f"Error triggering seizure via API: {e}")
        return jsonify(
            {
                "success": False,
                "message": f"Error: {str(e)}",
                "timestamp": datetime.now(timezone.utc).isoformat(),
            }
        ), 500


# ============================================================================
# MAIN APPLICATION
# ============================================================================


def print_startup_banner():
    """Print professional startup banner"""
    local_ip = get_local_ip()

    print("\n" + "=" * 80)
    print("PROFESSIONAL SEIZURE DETECTION SYSTEM - DEMO MODE".center(80))
    print("=" * 80)
    print()
    print("  [MODE] SIMULATION (No hardware required)")
    print("  [AI] Machine Learning Detection")
    print("  [PRO] Enterprise-grade logging & monitoring")
    print("  [API] REST API for Flutter app integration")
    print()
    print("  Configuration:")
    print(f"    * Analysis Window: {Config.ANALYSIS_WINDOW} seconds")
    print(f"    * Samples per Window: {Config.SAMPLES_PER_WINDOW}")
    print(
        f"    * Seizure Confidence Threshold: {Config.SEIZURE_CONFIDENCE_THRESHOLD:.1%}"
    )
    print(
        f"    * Seizure Percentage Threshold: {Config.SEIZURE_PERCENTAGE_THRESHOLD:.1%}"
    )
    print()
    print("=" * 80)
    print("MOBILE APP CONNECTION".center(80))
    print("=" * 80)
    print()
    print(f"  [IP] Enter this IP in your Flutter app:")
    print(f"     +----------------------------+")
    print(f"     |  {local_ip:^26} |")
    print(f"     +----------------------------+")
    print()
    print(f"  [URL] Full API URL: http://{local_ip}:{Config.API_PORT}")
    print()
    print(f"  [TEST] Test connection:")
    print(f"     curl http://{local_ip}:{Config.API_PORT}/test")
    print()
    print("  API Endpoints:")
    print(f"     * /live-data        - Real-time sensor data")
    print(f"     * /alert            - Current alert status")
    print(f"     * /status           - System status")
    print(f"     * /test             - Test connection")
    print(f"     * /history          - Recent readings")
    print(f"     * /windows          - Analysis window history")
    print(f"     * /trigger-seizure  - Trigger manual seizure (DEMO)")
    print(f"     * /debug            - Show current API state (DEBUG)")
    print()
    print("=" * 80)
    if KEYBOARD_AVAILABLE:
        print()
        print("MANUAL DEMO TRIGGER".center(80))
        print("=" * 80)
        print("  TWO WAYS TO TRIGGER MANUAL SEIZURE:")
        print("  1. Press 'S' key in this terminal")
        print("  2. Call API: GET http://<ip>:5000/trigger-seizure")
        print("  Both will immediately send SOS to all connected apps!")
        print("=" * 80)
    print()


def main():
    """Main application entry point"""
    print_startup_banner()

    logger.info("Starting Professional Seizure Detection System (Demo Mode)")

    # Load model
    logger.info("[1/3] Loading machine learning model...")
    if not detection_system.load_model():
        logger.error("Failed to load model. Exiting.")
        return

    # Start detection system
    logger.info("[2/3] Starting detection system...")
    detection_system.start_detection()

    # Start Flask API server
    logger.info("[3/3] Starting API server...")
    print("[LOG] Monitor the logs for real-time detection results")
    print("[STOP] Press Ctrl+C to stop the system")
    print("\n" + "=" * 80 + "\n")

    try:
        app.run(
            host=Config.API_HOST,
            port=Config.API_PORT,
            debug=Config.API_DEBUG,
            threaded=True,
        )
    except KeyboardInterrupt:
        logger.info("Shutdown signal received")
    finally:
        logger.info("Stopping detection system...")
        detection_system.stop_detection()
        logger.info("System shutdown complete")


if __name__ == "__main__":
    try:
        main()
    except Exception as e:
        logger.critical(f"Fatal error: {e}")
        import traceback

        logger.critical(traceback.format_exc())
