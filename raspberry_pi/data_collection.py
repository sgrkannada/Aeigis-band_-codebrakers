"""
Seizure Detection - Data Collection Module
Reads ECG from GPIO pin 26 and MPU6050 accelerometer via I2C
Saves labeled training data to CSV file
"""

import csv
import os
import time
from datetime import datetime

# Try to import Raspberry Pi libraries
try:
    import board
    import busio
    import RPi.GPIO as GPIO
    from adafruit_mpu6050 import MPU6050

    RPI_AVAILABLE = True
except ImportError:
    print(
        "⚠ Warning: Raspberry Pi libraries not available. Running in simulation mode."
    )
    RPI_AVAILABLE = False
    GPIO = None
    board = None
    busio = None
    MPU6050 = None

# Configuration
ECG_PIN = 26  # GPIO pin for ECG sensor (analog read via ADC or digital pulse)
CSV_FILE = "training_data.csv"
SAMPLE_RATE = 0.1  # Sample every 100ms (10 Hz)

# Initialize GPIO and sensors
mpu = None
if RPI_AVAILABLE:
    try:
        GPIO.setmode(GPIO.BCM)
        GPIO.setup(ECG_PIN, GPIO.IN)

        # Initialize I2C and MPU6050
        i2c = busio.I2C(board.SCL, board.SDA)
        mpu = MPU6050(i2c)
        print("✓ MPU6050 initialized successfully")
    except Exception as e:
        print(f"✗ Error initializing MPU6050: {e}")
        exit(1)
else:
    print("✓ Running in simulation mode (no hardware)")


def read_ecg():
    """
    Read ECG value from GPIO pin
    For digital pulse: returns 0 or 1
    For ADC connection: implement ADC reading (e.g., MCP3008)
    """
    if not RPI_AVAILABLE:
        # Simulation mode: return random ECG value
        import random

        return random.randint(60, 100)

    try:
        # Simple digital read (for pulse detection)
        value = GPIO.input(ECG_PIN)
        # If using ADC, replace with: value = adc.read_adc(channel)
        return value
    except Exception as e:
        print(f"Error reading ECG: {e}")
        return 0


def read_mpu6050():
    """
    Read acceleration data from MPU6050 sensor
    Returns: (ax, ay, az) in m/s^2
    """
    if not RPI_AVAILABLE or mpu is None:
        # Simulation mode: return random acceleration values
        import random

        ax = random.uniform(-2, 2)
        ay = random.uniform(-2, 2)
        az = random.uniform(8, 11)  # Gravity component
        return ax, ay, az

    try:
        acceleration = mpu.acceleration
        return acceleration[0], acceleration[1], acceleration[2]
    except Exception as e:
        print(f"Error reading MPU6050: {e}")
        return 0.0, 0.0, 0.0


def initialize_csv():
    """
    Create CSV file with headers if it doesn't exist
    """
    if not os.path.exists(CSV_FILE):
        with open(CSV_FILE, "w", newline="") as f:
            writer = csv.writer(f)
            writer.writerow(["timestamp", "ecg", "ax", "ay", "az", "label"])
        print(f"✓ Created new CSV file: {CSV_FILE}")
    else:
        print(f"✓ Using existing CSV file: {CSV_FILE}")


def collect_data():
    """
    Main data collection loop
    Continuously reads sensors and saves labeled data
    """
    print("\n" + "=" * 60)
    print("SEIZURE DETECTION - DATA COLLECTION")
    print("=" * 60)
    print("\nInstructions:")
    print("  • Press ENTER to record NORMAL data (label=0)")
    print("  • Type '1' + ENTER to record SEIZURE data (label=1)")
    print("  • Type 'q' + ENTER to quit")
    print("\nCollecting data samples every 100ms...")
    print("-" * 60)

    initialize_csv()

    current_label = 0  # Default: normal state
    sample_count = 0

    try:
        while True:
            # Read sensors
            ecg = read_ecg()
            ax, ay, az = read_mpu6050()
            timestamp = datetime.now().strftime("%Y-%m-%d %H:%M:%S.%f")[:-3]

            # Save to CSV
            with open(CSV_FILE, "a", newline="") as f:
                writer = csv.writer(f)
                writer.writerow([timestamp, ecg, ax, ay, az, current_label])

            sample_count += 1

            # Display current reading
            label_text = "SEIZURE" if current_label == 1 else "NORMAL"
            print(
                f"[{sample_count:05d}] {timestamp} | ECG: {ecg:4} | "
                f"Accel: ({ax:6.2f}, {ay:6.2f}, {az:6.2f}) | "
                f"Label: {label_text}",
                end="\r",
            )

            time.sleep(SAMPLE_RATE)

    except KeyboardInterrupt:
        print("\n\n✓ Data collection stopped")
        print(f"✓ Total samples collected: {sample_count}")
        print(f"✓ Data saved to: {CSV_FILE}")


def manual_label_mode():
    """
    Alternative mode: Manual labeling for each batch
    """
    print("\n" + "=" * 60)
    print("SEIZURE DETECTION - MANUAL LABEL MODE")
    print("=" * 60)

    initialize_csv()

    try:
        while True:
            print("\n" + "-" * 60)
            label_input = input("Enter label (0=Normal, 1=Seizure, q=Quit): ").strip()

            if label_input.lower() == "q":
                break

            if label_input not in ["0", "1"]:
                print("Invalid input. Please enter 0, 1, or q")
                continue

            label = int(label_input)
            duration = input("Duration in seconds (default=10): ").strip()
            duration = int(duration) if duration.isdigit() else 10

            samples = int(duration / SAMPLE_RATE)
            label_text = "SEIZURE" if label == 1 else "NORMAL"

            print(f"\nCollecting {samples} samples of {label_text} data...")

            for i in range(samples):
                ecg = read_ecg()
                ax, ay, az = read_mpu6050()
                timestamp = datetime.now().strftime("%Y-%m-%d %H:%M:%S.%f")[:-3]

                with open(CSV_FILE, "a", newline="") as f:
                    writer = csv.writer(f)
                    writer.writerow([timestamp, ecg, ax, ay, az, label])

                progress = (i + 1) / samples * 100
                print(f"Progress: {progress:.1f}% [{i + 1}/{samples}]", end="\r")
                time.sleep(SAMPLE_RATE)

            print(f"\n✓ Collected {samples} samples")

    except KeyboardInterrupt:
        print("\n\n✓ Data collection stopped")


def cleanup():
    """
    Clean up GPIO resources
    """
    if RPI_AVAILABLE and GPIO is not None:
        try:
            GPIO.cleanup()
            print("✓ GPIO cleaned up")
        except:
            pass


if __name__ == "__main__":
    try:
        # Choose mode
        print("\n" + "=" * 60)
        print("DATA COLLECTION MODE")
        print("=" * 60)
        print("1. Continuous collection (label persists)")
        print("2. Manual batch mode (label per batch)")
        choice = input("\nSelect mode (1 or 2): ").strip()

        if choice == "1":
            collect_data()
        elif choice == "2":
            manual_label_mode()
        else:
            print("Invalid choice")
    except Exception as e:
        print(f"\n✗ Error: {e}")
    finally:
        cleanup()
