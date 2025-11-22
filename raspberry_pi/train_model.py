"""
Seizure Detection - Model Training Module
Trains RandomForest classifier on collected sensor data
Includes optional LSTM model implementation (TensorFlow)
"""

import os
import pickle
import sys

import numpy as np
import pandas as pd
from sklearn.ensemble import RandomForestClassifier
from sklearn.metrics import accuracy_score, classification_report, confusion_matrix
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import StandardScaler

# Configuration
DATA_FILE = "training_data.csv"
MODEL_FILE = "model.pkl"
SCALER_FILE = "scaler.pkl"
RANDOM_STATE = 42

# Feature columns
FEATURE_COLS = ["ecg", "ax", "ay", "az"]
LABEL_COL = "label"


def load_data():
    """
    Load training data from CSV file
    Returns: DataFrame or None if file doesn't exist
    """
    if not os.path.exists(DATA_FILE):
        print(f"✗ Error: {DATA_FILE} not found!")
        print("  Please run data_collection.py first to collect training data.")
        return None

    try:
        df = pd.read_csv(DATA_FILE)
        print(f"✓ Loaded {len(df)} samples from {DATA_FILE}")
        return df
    except Exception as e:
        print(f"✗ Error loading data: {e}")
        return None


def prepare_data(df):
    """
    Prepare features and labels for training
    Returns: X_train, X_test, y_train, y_test, scaler
    """
    # Check if all required columns exist
    missing_cols = [col for col in FEATURE_COLS + [LABEL_COL] if col not in df.columns]
    if missing_cols:
        print(f"✗ Error: Missing columns: {missing_cols}")
        return None

    # Extract features and labels
    X = df[FEATURE_COLS].values
    y = df[LABEL_COL].values

    # Check for NaN or infinite values
    if np.any(np.isnan(X)) or np.any(np.isinf(X)):
        print("⚠ Warning: Found NaN or infinite values. Cleaning data...")
        df = df.replace([np.inf, -np.inf], np.nan)
        df = df.dropna()
        X = df[FEATURE_COLS].values
        y = df[LABEL_COL].values

    # Print class distribution
    unique, counts = np.unique(y, return_counts=True)
    print("\nClass Distribution:")
    for label, count in zip(unique, counts):
        label_name = "Normal" if label == 0 else "Seizure"
        percentage = (count / len(y)) * 100
        print(f"  {label_name} (label={label}): {count} samples ({percentage:.1f}%)")

    # Check if we have enough samples of each class
    if len(unique) < 2:
        print("✗ Error: Need samples from both classes (normal and seizure)")
        return None

    if min(counts) < 10:
        print(
            "⚠ Warning: Very few samples in one class. Collect more data for better results."
        )

    # Normalize features
    scaler = StandardScaler()
    X_scaled = scaler.fit_transform(X)

    # Split data
    X_train, X_test, y_train, y_test = train_test_split(
        X_scaled, y, test_size=0.2, random_state=RANDOM_STATE, stratify=y
    )

    print(f"\n✓ Training samples: {len(X_train)}")
    print(f"✓ Testing samples: {len(X_test)}")

    return X_train, X_test, y_train, y_test, scaler


def train_random_forest(X_train, y_train, X_test, y_test):
    """
    Train Random Forest Classifier
    Returns: trained model
    """
    print("\n" + "=" * 60)
    print("TRAINING RANDOM FOREST CLASSIFIER")
    print("=" * 60)

    # Create and train model
    model = RandomForestClassifier(
        n_estimators=100,
        max_depth=10,
        min_samples_split=5,
        min_samples_leaf=2,
        random_state=RANDOM_STATE,
        class_weight="balanced",  # Handle imbalanced data
    )

    print("\nTraining model...")
    model.fit(X_train, y_train)
    print("✓ Training completed")

    # Evaluate on training set
    train_pred = model.predict(X_train)
    train_accuracy = accuracy_score(y_train, train_pred)
    print(f"\nTraining Accuracy: {train_accuracy * 100:.2f}%")

    # Evaluate on test set
    test_pred = model.predict(X_test)
    test_accuracy = accuracy_score(y_test, test_pred)
    print(f"Testing Accuracy: {test_accuracy * 100:.2f}%")

    # Detailed metrics
    print("\n" + "-" * 60)
    print("CLASSIFICATION REPORT")
    print("-" * 60)
    print(
        classification_report(
            y_test, test_pred, target_names=["Normal", "Seizure"], digits=3
        )
    )

    # Confusion matrix
    cm = confusion_matrix(y_test, test_pred)
    print("Confusion Matrix:")
    print("                Predicted")
    print("                Normal  Seizure")
    print(f"Actual Normal   {cm[0][0]:6d}  {cm[0][1]:7d}")
    print(f"       Seizure  {cm[1][0]:6d}  {cm[1][1]:7d}")

    # Feature importance
    print("\n" + "-" * 60)
    print("FEATURE IMPORTANCE")
    print("-" * 60)
    for feature, importance in zip(FEATURE_COLS, model.feature_importances_):
        print(f"  {feature:6s}: {importance:.4f} {'█' * int(importance * 50)}")

    return model


def save_model(model, scaler):
    """
    Save trained model and scaler to disk
    """
    try:
        with open(MODEL_FILE, "wb") as f:
            pickle.dump(model, f)
        print(f"\n✓ Model saved to {MODEL_FILE}")

        with open(SCALER_FILE, "wb") as f:
            pickle.dump(scaler, f)
        print(f"✓ Scaler saved to {SCALER_FILE}")

        return True
    except Exception as e:
        print(f"✗ Error saving model: {e}")
        return False


# ============================================================================
# OPTIONAL: LSTM MODEL USING TENSORFLOW
# ============================================================================


def train_lstm_model(X_train, y_train, X_test, y_test):
    """
    Train LSTM neural network model (requires TensorFlow)
    This is commented out by default - uncomment to use
    """
    try:
        from tensorflow import keras
        from tensorflow.keras import layers

        print("\n" + "=" * 60)
        print("TRAINING LSTM MODEL")
        print("=" * 60)

        # Reshape data for LSTM (samples, timesteps, features)
        # For single timestep: (samples, 1, features)
        X_train_lstm = X_train.reshape((X_train.shape[0], 1, X_train.shape[1]))
        X_test_lstm = X_test.reshape((X_test.shape[0], 1, X_test.shape[1]))

        # Build LSTM model
        model = keras.Sequential(
            [
                layers.LSTM(
                    64, input_shape=(1, X_train.shape[1]), return_sequences=True
                ),
                layers.Dropout(0.3),
                layers.LSTM(32),
                layers.Dropout(0.3),
                layers.Dense(16, activation="relu"),
                layers.Dense(1, activation="sigmoid"),
            ]
        )

        # Compile model
        model.compile(
            optimizer="adam", loss="binary_crossentropy", metrics=["accuracy"]
        )

        print("\nModel Architecture:")
        model.summary()

        # Train model
        print("\nTraining LSTM model...")
        model.fit(
            X_train_lstm,
            y_train,
            epochs=50,
            batch_size=32,
            validation_data=(X_test_lstm, y_test),
            verbose=1,
        )

        # Evaluate
        test_loss, test_accuracy = model.evaluate(X_test_lstm, y_test, verbose=0)
        print(f"\n✓ LSTM Test Accuracy: {test_accuracy * 100:.2f}%")

        # Save LSTM model
        model.save("model_lstm.h5")
        print("✓ LSTM model saved to model_lstm.h5")

        return model

    except ImportError:
        print("\n⚠ TensorFlow not installed. Skipping LSTM model.")
        print("  To use LSTM: pip install tensorflow")
        return None
    except Exception as e:
        print(f"✗ Error training LSTM model: {e}")
        return None


def cross_validation_score(X, y):
    """
    Perform cross-validation to get more robust accuracy estimate
    """
    from sklearn.model_selection import cross_val_score

    print("\n" + "=" * 60)
    print("CROSS-VALIDATION (5-Fold)")
    print("=" * 60)

    model = RandomForestClassifier(
        n_estimators=100,
        max_depth=10,
        random_state=RANDOM_STATE,
        class_weight="balanced",
    )

    scores = cross_val_score(model, X, y, cv=5, scoring="accuracy")

    print(f"\nFold Accuracies: {[f'{s * 100:.2f}%' for s in scores]}")
    print(
        f"Mean Accuracy: {scores.mean() * 100:.2f}% (+/- {scores.std() * 2 * 100:.2f}%)"
    )

    return scores


def main():
    """
    Main training pipeline
    """
    print("\n" + "=" * 60)
    print("SEIZURE DETECTION - MODEL TRAINING")
    print("=" * 60)

    # Load data
    print("\n[1/5] Loading data...")
    df = load_data()
    if df is None:
        return

    # Prepare data
    print("\n[2/5] Preparing data...")
    result = prepare_data(df)
    if result is None:
        return

    X_train, X_test, y_train, y_test, scaler = result

    # Train Random Forest
    print("\n[3/5] Training Random Forest model...")
    model = train_random_forest(X_train, y_train, X_test, y_test)

    # Save model
    print("\n[4/5] Saving model...")
    if not save_model(model, scaler):
        return

    # Optional: Cross-validation
    print("\n[5/5] Running cross-validation...")
    try:
        X_all = np.vstack([X_train, X_test])
        y_all = np.hstack([y_train, y_test])
        cross_validation_score(X_all, y_all)
    except Exception as e:
        print(f"⚠ Cross-validation failed: {e}")

    # Optional: Train LSTM model (uncomment to use)
    # print("\n[OPTIONAL] Training LSTM model...")
    # lstm_model = train_lstm_model(X_train, y_train, X_test, y_test)

    print("\n" + "=" * 60)
    print("✓ TRAINING COMPLETE!")
    print("=" * 60)
    print("\nNext steps:")
    print("  1. Run 'python run_detection.py' to start detection server")
    print("  2. Use the Flutter app to monitor seizure detection")
    print("=" * 60 + "\n")


if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        print("\n\n✗ Training interrupted by user")
        sys.exit(0)
    except Exception as e:
        print(f"\n✗ Unexpected error: {e}")
        import traceback

        traceback.print_exc()
        sys.exit(1)
