#!/usr/bin/env python3
"""
Demo Model Creator for Seizure Detection System
==============================================

Creates a machine learning model and scaler for demo purposes.
This script generates synthetic training data and trains a simple
Random Forest classifier to detect seizures based on:
- ECG (heart rate) data
- Accelerometer data (X, Y, Z axes)

The model is designed for demonstration purposes and creates
realistic seizure detection patterns for showcasing the system.

Author: Seizure Detection Team
Version: 2.0.0
License: MIT
"""

import pickle
import numpy as np
from pathlib import Path
import logging

# Setup logging
logging.basicConfig(level=logging.INFO, format='%(asctime)s - %(levelname)s - %(message)s')
logger = logging.getLogger(__name__)

def create_synthetic_data(n_samples=1000):
    """
    Create synthetic training data for seizure detection

    Returns:
        X: Feature matrix (n_samples, 4) - [ecg, ax, ay, az]
        y: Target labels (n_samples,) - 0=normal, 1=seizure
    """
    logger.info(f"Generating {n_samples} synthetic training samples...")

    X = []
    y = []

    # Create normal samples (70% of data)
    n_normal = int(n_samples * 0.7)
    for i in range(n_normal):
        # Normal ECG: 60-90 BPM
        ecg = np.random.normal(75, 8)
        ecg = max(50, min(100, ecg))  # Clamp to reasonable range

        # Normal accelerometer: low movement around gravity
        ax = np.random.normal(0, 0.5)  # Small random movement
        ay = np.random.normal(0, 0.5)
        az = np.random.normal(9.8, 0.3)  # Around gravity with small variation

        X.append([ecg, ax, ay, az])
        y.append(0)  # Normal

    # Create seizure samples (30% of data)
    n_seizure = n_samples - n_normal
    for i in range(n_seizure):
        # Seizure ECG: elevated heart rate
        ecg = np.random.normal(110, 15)
        ecg = max(90, min(160, ecg))  # Clamp to seizure range

        # Seizure accelerometer: erratic, high-amplitude movements
        ax = np.random.normal(0, 2.5)  # High movement
        ay = np.random.normal(0, 2.5)
        az = np.random.normal(9.8, 3.0)  # Erratic Z-axis movement

        X.append([ecg, ax, ay, az])
        y.append(1)  # Seizure

    # Convert to numpy arrays and shuffle
    X = np.array(X)
    y = np.array(y)

    # Shuffle the data
    indices = np.random.permutation(n_samples)
    X = X[indices]
    y = y[indices]

    logger.info(f"Generated data:")
    logger.info(f"  - Normal samples: {n_normal} ({n_normal/n_samples*100:.1f}%)")
    logger.info(f"  - Seizure samples: {n_seizure} ({n_seizure/n_samples*100:.1f}%)")
    logger.info(f"  - Features: ECG (BPM), AccelX, AccelY, AccelZ (m/s²)")

    return X, y

def create_and_train_model():
    """
    Create and train the seizure detection model
    """
    try:
        from sklearn.ensemble import RandomForestClassifier
        from sklearn.preprocessing import StandardScaler
        from sklearn.model_selection import train_test_split
        from sklearn.metrics import accuracy_score, classification_report

        logger.info("Creating and training Random Forest model...")

        # Generate synthetic data
        X, y = create_synthetic_data(n_samples=2000)

        # Split into training and testing sets
        X_train, X_test, y_train, y_test = train_test_split(
            X, y, test_size=0.2, random_state=42, stratify=y
        )

        # Create and fit the scaler
        logger.info("Creating data scaler...")
        scaler = StandardScaler()
        X_train_scaled = scaler.fit_transform(X_train)
        X_test_scaled = scaler.transform(X_test)

        # Create and train the model
        logger.info("Training Random Forest classifier...")
        model = RandomForestClassifier(
            n_estimators=100,
            max_depth=10,
            random_state=42,
            class_weight='balanced'  # Handle class imbalance
        )

        model.fit(X_train_scaled, y_train)

        # Evaluate the model
        y_pred = model.predict(X_test_scaled)
        accuracy = accuracy_score(y_test, y_pred)

        logger.info(f"Model training completed!")
        logger.info(f"Accuracy: {accuracy:.3f}")
        logger.info("Classification Report:")
        print(classification_report(y_test, y_pred, target_names=['Normal', 'Seizure']))

        # Feature importance
        feature_names = ['ECG (BPM)', 'Accel X', 'Accel Y', 'Accel Z']
        importance = model.feature_importances_
        logger.info("Feature Importance:")
        for name, imp in zip(feature_names, importance):
            logger.info(f"  {name}: {imp:.3f}")

        return model, scaler

    except ImportError:
        logger.warning("scikit-learn not available. Creating dummy model for basic demo.")
        return create_dummy_model()

def create_dummy_model():
    """
    Create a dummy model when scikit-learn is not available
    """
    logger.info("Creating dummy model for demonstration...")

    class DummyModel:
        """Simple dummy model that makes basic predictions based on thresholds"""

        def predict(self, X):
            """Predict based on simple rules"""
            predictions = []
            for sample in X:
                ecg, ax, ay, az = sample
                # Simple rule: high ECG OR high movement = seizure
                if ecg > 100 or abs(ax) > 2 or abs(ay) > 2 or abs(az - 9.8) > 2:
                    predictions.append(1)  # Seizure
                else:
                    predictions.append(0)  # Normal
            return np.array(predictions)

        def predict_proba(self, X):
            """Return prediction probabilities"""
            predictions = self.predict(X)
            probabilities = []
            for pred in predictions:
                if pred == 1:
                    probabilities.append([0.3, 0.7])  # 70% seizure confidence
                else:
                    probabilities.append([0.8, 0.2])  # 80% normal confidence
            return np.array(probabilities)

    class DummyScaler:
        """Dummy scaler that performs basic normalization"""

        def __init__(self):
            # Expected ranges for normalization
            self.ecg_mean = 80
            self.ecg_std = 20
            self.accel_mean = 0
            self.accel_std = 2
            self.az_mean = 9.8

        def fit(self, X):
            return self

        def transform(self, X):
            """Basic normalization"""
            X_scaled = []
            for sample in X:
                ecg, ax, ay, az = sample
                ecg_scaled = (ecg - self.ecg_mean) / self.ecg_std
                ax_scaled = (ax - self.accel_mean) / self.accel_std
                ay_scaled = (ay - self.accel_mean) / self.accel_std
                az_scaled = (az - self.az_mean) / self.accel_std
                X_scaled.append([ecg_scaled, ax_scaled, ay_scaled, az_scaled])
            return np.array(X_scaled)

    return DummyModel(), DummyScaler()

def save_model_and_scaler(model, scaler):
    """
    Save the trained model and scaler to files
    """
    logger.info("Saving model and scaler...")

    try:
        # Save model
        with open("model.pkl", "wb") as f:
            pickle.dump(model, f)
        logger.info("✓ Model saved as 'model.pkl'")

        # Save scaler
        with open("scaler.pkl", "wb") as f:
            pickle.dump(scaler, f)
        logger.info("✓ Scaler saved as 'scaler.pkl'")

        # Verify files were created
        model_path = Path("model.pkl")
        scaler_path = Path("scaler.pkl")

        logger.info(f"Model file size: {model_path.stat().st_size} bytes")
        logger.info(f"Scaler file size: {scaler_path.stat().st_size} bytes")

        return True

    except Exception as e:
        logger.error(f"Error saving model and scaler: {e}")
        return False

def test_model(model, scaler):
    """
    Test the model with sample data
    """
    logger.info("Testing model with sample data...")

    # Test normal sample
    normal_sample = [[75, 0.1, -0.2, 9.8]]  # Normal: 75 BPM, low movement
    normal_scaled = scaler.transform(normal_sample)
    normal_pred = model.predict(normal_scaled)[0]
    normal_prob = model.predict_proba(normal_scaled)[0]

    logger.info(f"Normal sample prediction: {normal_pred} (confidence: {normal_prob[normal_pred]:.3f})")

    # Test seizure sample
    seizure_sample = [[120, 3.5, -2.8, 12.1]]  # Seizure: 120 BPM, high movement
    seizure_scaled = scaler.transform(seizure_sample)
    seizure_pred = model.predict(seizure_scaled)[0]
    seizure_prob = model.predict_proba(seizure_scaled)[0]

    logger.info(f"Seizure sample prediction: {seizure_pred} (confidence: {seizure_prob[seizure_pred]:.3f})")

def main():
    """
    Main function to create the demo model
    """
    logger.info("=" * 60)
    logger.info("SEIZURE DETECTION DEMO MODEL CREATOR")
    logger.info("=" * 60)

    try:
        # Create and train model
        model, scaler = create_and_train_model()

        # Test the model
        test_model(model, scaler)

        # Save model and scaler
        if save_model_and_scaler(model, scaler):
            logger.info("=" * 60)
            logger.info("✓ DEMO MODEL CREATION COMPLETED SUCCESSFULLY!")
            logger.info("=" * 60)
            logger.info("Files created:")
            logger.info("  - model.pkl    : Trained seizure detection model")
            logger.info("  - scaler.pkl   : Data preprocessing scaler")
            logger.info("")
            logger.info("You can now run:")
            logger.info("  python demo_detection.py     (for demo mode)")
            logger.info("  python real_detection.py     (for hardware mode)")
            logger.info("=" * 60)
        else:
            logger.error("Failed to save model files!")
            return False

    except Exception as e:
        logger.error(f"Error creating demo model: {e}")
        import traceback
        logger.error(traceback.format_exc())
        return False

    return True

if __name__ == "__main__":
    success = main()
    exit(0 if success else 1)
