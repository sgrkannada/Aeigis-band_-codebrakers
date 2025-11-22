#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Simple test script to verify backend API is returning correct data for seizure alerts
"""

import json
import time

import requests


def print_header(text):
    """Print a formatted header"""
    print("\n" + "=" * 70)
    print(f"  {text}")
    print("=" * 70)


def test_backend_response():
    """Test if backend is returning correct seizure alert data"""

    base_url = "http://localhost:5000"

    print_header("BACKEND API RESPONSE TEST")
    print("\nThis script will:")
    print("1. Trigger a manual seizure alert")
    print("2. Check the /live-data endpoint")
    print("3. Verify all required fields are correct\n")

    # Step 1: Trigger seizure
    print_header("STEP 1: Triggering Manual Seizure")
    try:
        response = requests.get(f"{base_url}/trigger-seizure", timeout=3)
        if response.status_code == 200:
            print("✓ Seizure triggered successfully!")
            print(f"Response: {response.json()}")
        else:
            print(f"✗ Failed to trigger seizure: {response.status_code}")
            return
    except Exception as e:
        print(f"✗ Error triggering seizure: {e}")
        print("\nMake sure the backend is running:")
        print("  cd raspberry_pi")
        print("  python demo_detection.py")
        return

    # Wait a moment for data to update
    time.sleep(0.5)

    # Step 2: Check live-data endpoint
    print_header("STEP 2: Checking /live-data Endpoint")
    try:
        response = requests.get(f"{base_url}/live-data", timeout=3)
        if response.status_code == 200:
            data = response.json()
            print("✓ Successfully fetched live data!")
            print("\nRAW JSON Response:")
            print(json.dumps(data, indent=2))
        else:
            print(f"✗ Failed to fetch live data: {response.status_code}")
            return
    except Exception as e:
        print(f"✗ Error fetching live data: {e}")
        return

    # Step 3: Verify critical fields
    print_header("STEP 3: Verifying Critical Fields")

    checks = {
        "alert": {
            "value": data.get("alert"),
            "expected": True,
            "type": bool,
            "description": "Alert flag must be True",
        },
        "prediction": {
            "value": data.get("prediction"),
            "expected": 1,
            "type": int,
            "description": "Prediction must be 1 (seizure detected)",
        },
        "emergency": {
            "value": data.get("emergency"),
            "expected": True,
            "type": bool,
            "description": "Emergency flag must be True",
        },
        "status": {
            "value": data.get("status"),
            "expected_contains": "SEIZURE",
            "type": str,
            "description": "Status must contain 'SEIZURE'",
        },
        "confidence": {
            "value": data.get("confidence"),
            "expected_min": 0.7,
            "type": float,
            "description": "Confidence should be >= 0.7",
        },
    }

    all_passed = True

    for field, check in checks.items():
        value = check["value"]
        passed = False

        print(f"\n[{field}]")
        print(f"  Value: {value} (type: {type(value).__name__})")

        if value is None:
            print(f"  ✗ FAIL: Field is missing!")
            all_passed = False
        elif "expected_contains" in check:
            if isinstance(value, str) and check["expected_contains"] in value:
                print(f"  ✓ PASS: Contains '{check['expected_contains']}'")
                passed = True
            else:
                print(f"  ✗ FAIL: Does not contain '{check['expected_contains']}'")
                all_passed = False
        elif "expected_min" in check:
            if isinstance(value, (int, float)) and value >= check["expected_min"]:
                print(f"  ✓ PASS: >= {check['expected_min']}")
                passed = True
            else:
                print(f"  ✗ FAIL: Should be >= {check['expected_min']}")
                all_passed = False
        else:
            expected = check["expected"]
            if value == expected:
                print(f"  ✓ PASS: Equals {expected}")
                passed = True
            else:
                print(f"  ✗ FAIL: Expected {expected}, got {value}")
                all_passed = False

        print(f"  Note: {check['description']}")

    # Step 4: Flutter app detection logic
    print_header("STEP 4: Flutter App Detection Logic")

    alert = data.get("alert")
    prediction = data.get("prediction")
    is_seizure_detected = alert and prediction == 1

    print("\nFlutter app checks:")
    print(f"  alert = {alert}")
    print(f"  prediction = {prediction}")
    print(f"  isSeizureDetected = alert && prediction == 1")
    print(f"  isSeizureDetected = {alert} && {prediction} == 1")
    print(f"  isSeizureDetected = {is_seizure_detected}")

    if is_seizure_detected:
        print("\n  ✓ Flutter app WILL detect this as a seizure!")
        print("  ✓ Emergency dialog SHOULD appear!")
    else:
        print("\n  ✗ Flutter app will NOT detect this as a seizure!")
        print("  ✗ Emergency dialog will NOT appear!")
        all_passed = False

    # Final result
    print_header("FINAL RESULT")

    if all_passed:
        print("\n✓✓✓ ALL CHECKS PASSED! ✓✓✓")
        print("\nThe backend is working correctly!")
        print("If the Flutter app is not showing SOS, the issue is:")
        print("  1. App is not connected to backend")
        print("  2. App is not polling /live-data endpoint")
        print("  3. Emergency detection logic in app has a bug")
        print("\nNext steps:")
        print("  1. Restart the Flutter app")
        print("  2. Make sure it shows 'Connected' status")
        print("  3. Check Flutter console logs for debug messages")
        print("  4. Trigger seizure again and watch logs")
    else:
        print("\n✗✗✗ SOME CHECKS FAILED! ✗✗✗")
        print("\nThe backend is NOT returning correct data!")
        print("This is why the Flutter app is not showing SOS.")
        print("\nFix needed:")
        print("  1. Stop the backend (Ctrl+C)")
        print("  2. Make sure latest code changes are saved")
        print("  3. Restart: python demo_detection.py")
        print("  4. Run this test again")

    print("\n" + "=" * 70)

    return all_passed


if __name__ == "__main__":
    print("\n" + "=" * 70)
    print("  SEIZURE DETECTION - API RESPONSE TEST")
    print("=" * 70)
    print("\nMake sure the backend is running before running this test!")
    print("  cd raspberry_pi")
    print("  python demo_detection.py")
    print("\nPress Enter to start test (or Ctrl+C to cancel)...")
    input()

    try:
        test_backend_response()
    except KeyboardInterrupt:
        print("\n\nTest cancelled by user")
    except Exception as e:
        print(f"\n\nUnexpected error: {e}")
        import traceback

        traceback.print_exc()

    print("\nTest complete!")
