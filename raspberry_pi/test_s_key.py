#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Simple test script to verify 'S' key trigger functionality
"""

import sys
import time

# Try to import keyboard handling
try:
    import msvcrt  # Windows

    KEYBOARD_AVAILABLE = "msvcrt"
    print("Detected: Windows (msvcrt)")
except ImportError:
    try:
        import select

        KEYBOARD_AVAILABLE = "unix"
        print("Detected: Unix/Linux (select)")
    except ImportError:
        KEYBOARD_AVAILABLE = None
        print("ERROR: No keyboard handling available!")
        sys.exit(1)

print("\n" + "=" * 60)
print("KEYBOARD 'S' KEY TEST".center(60))
print("=" * 60)
print("\nPress 'S' key to test trigger")
print("Press 'Q' key to quit")
print("=" * 60 + "\n")


def test_windows():
    """Test keyboard on Windows"""
    print("Running in Windows mode...")
    print("Waiting for keypress...\n")

    while True:
        try:
            if msvcrt.kbhit():
                key = msvcrt.getch().decode("utf-8").lower()
                print(f"Key pressed: '{key}' (ASCII: {ord(key)})")

                if key == "s":
                    print("\n" + "=" * 60)
                    print("SUCCESS! 'S' KEY DETECTED!".center(60))
                    print("=" * 60)
                    print("\nThis would trigger the seizure alert in demo mode!")
                    print("The SOS would be sent to all connected apps.\n")

                elif key == "q":
                    print("\nExiting test...")
                    break

            time.sleep(0.1)

        except KeyboardInterrupt:
            print("\n\nTest interrupted by Ctrl+C")
            break
        except Exception as e:
            print(f"Error: {e}")
            break


def test_unix():
    """Test keyboard on Unix/Linux"""
    import termios
    import tty

    print("Running in Unix/Linux mode...")
    print("Waiting for keypress...\n")

    old_settings = termios.tcgetattr(sys.stdin)
    try:
        tty.setcbreak(sys.stdin.fileno())

        while True:
            try:
                if select.select([sys.stdin], [], [], 0.1)[0]:
                    key = sys.stdin.read(1).lower()
                    print(f"Key pressed: '{key}' (ASCII: {ord(key)})")

                    if key == "s":
                        print("\n" + "=" * 60)
                        print("SUCCESS! 'S' KEY DETECTED!".center(60))
                        print("=" * 60)
                        print("\nThis would trigger the seizure alert!")
                        print("The SOS would be sent to all connected apps.\n")

                    elif key == "q":
                        print("\nExiting test...")
                        break

            except KeyboardInterrupt:
                print("\n\nTest interrupted by Ctrl+C")
                break

    finally:
        termios.tcsetattr(sys.stdin, termios.TCSADRAIN, old_settings)


# Run appropriate test
if KEYBOARD_AVAILABLE == "msvcrt":
    test_windows()
elif KEYBOARD_AVAILABLE == "unix":
    test_unix()
else:
    print("ERROR: No keyboard support available!")

print("\nTest complete!")
print("=" * 60)
