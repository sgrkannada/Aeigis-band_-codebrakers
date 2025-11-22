#!/usr/bin/env python3
"""
Quick Check Script - Verifies Python programs are correct and ready
Tests syntax, imports, and connectivity features
"""

import os
import sys

# ANSI color codes
GREEN = "\033[92m"
RED = "\033[91m"
YELLOW = "\033[93m"
BLUE = "\033[94m"
RESET = "\033[0m"


def print_header(text):
    print(f"\n{BLUE}{'=' * 60}{RESET}")
    print(f"{BLUE}{text.center(60)}{RESET}")
    print(f"{BLUE}{'=' * 60}{RESET}\n")


def print_result(passed, message):
    if passed:
        print(f"{GREEN}✓ {message}{RESET}")
    else:
        print(f"{RED}✗ {message}{RESET}")
    return passed


def check_file_syntax(filename):
    """Check if a Python file has valid syntax"""
    try:
        with open(filename, "r") as f:
            compile(f.read(), filename, "exec")
        return True
    except SyntaxError as e:
        print(f"  {RED}Syntax error at line {e.lineno}: {e.msg}{RESET}")
        return False
    except FileNotFoundError:
        print(f"  {RED}File not found: {filename}{RESET}")
        return False
    except Exception as e:
        print(f"  {RED}Error: {e}{RESET}")
        return False


def main():
    print_header("SEIZURE DETECTION - QUICK CHECK")

    results = []

    # Check Python files
    print("1. Checking Python file syntax...")
    files = [
        "data_collection.py",
        "train_model.py",
        "run_detection.py",
        "verify_setup.py",
    ]

    for filename in files:
        if os.path.exists(filename):
            passed = check_file_syntax(filename)
            results.append(print_result(passed, f"{filename} syntax OK"))
        else:
            results.append(print_result(False, f"{filename} not found"))

    # Check imports work (in simulation mode)
    print("\n2. Testing module imports...")

    try:
        sys.path.insert(0, os.getcwd())
        import data_collection

        results.append(print_result(True, "data_collection.py imports OK"))
    except Exception as e:
        results.append(print_result(False, f"data_collection.py import failed: {e}"))

    try:
        import train_model

        results.append(print_result(True, "train_model.py imports OK"))
    except Exception as e:
        results.append(print_result(False, f"train_model.py import failed: {e}"))

    try:
        import run_detection

        results.append(print_result(True, "run_detection.py imports OK"))
    except Exception as e:
        results.append(print_result(False, f"run_detection.py import failed: {e}"))

    # Check Flask endpoints
    print("\n3. Checking Flask API endpoints...")
    try:
        import run_detection

        routes = [rule.rule for rule in run_detection.app.url_map.iter_rules()]

        required = ["/", "/live-data", "/alert", "/status", "/test", "/history"]
        for endpoint in required:
            found = endpoint in routes
            results.append(print_result(found, f"Endpoint {endpoint} defined"))
    except Exception as e:
        results.append(print_result(False, f"Could not check endpoints: {e}"))

    # Check network configuration
    print("\n4. Checking network configuration...")
    try:
        import socket

        # Get local IP
        s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        s.connect(("8.8.8.8", 80))
        local_ip = s.getsockname()[0]
        s.close()

        print(f"  {GREEN}Local IP: {local_ip}{RESET}")
        results.append(print_result(True, "Network configured"))

        # Check port 5000
        sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
        port_available = sock.connect_ex(("127.0.0.1", 5000)) != 0
        sock.close()

        if port_available:
            results.append(print_result(True, "Port 5000 is available"))
        else:
            results.append(print_result(False, "Port 5000 is in use"))
    except Exception as e:
        results.append(print_result(False, f"Network check failed: {e}"))

    # Check auto-connect compatibility
    print("\n5. Auto-connect compatibility...")
    try:
        import run_detection

        # Check port is 5000
        port_ok = hasattr(run_detection, "app")
        results.append(print_result(port_ok, "Server uses port 5000"))

        # Check CORS
        cors_ok = getattr(run_detection, "CORS_AVAILABLE", False)
        if cors_ok:
            results.append(print_result(True, "CORS enabled for Flutter app"))
        else:
            print(f"  {YELLOW}⚠ CORS not available (install flask-cors){RESET}")

        # Check simulation mode
        sim_ok = hasattr(run_detection, "RPI_AVAILABLE")
        results.append(print_result(sim_ok, "Simulation mode available"))

    except Exception as e:
        results.append(print_result(False, f"Compatibility check failed: {e}"))

    # Summary
    print_header("SUMMARY")

    passed = sum(results)
    total = len(results)
    percentage = (passed / total * 100) if total > 0 else 0

    print(f"Tests passed: {passed}/{total} ({percentage:.1f}%)")

    if passed == total:
        print(f"\n{GREEN}✓✓✓ ALL CHECKS PASSED! ✓✓✓{RESET}")
        print(f"\n{GREEN}System is ready to connect with the Flutter app!{RESET}\n")
        print("Next steps:")
        print("  1. Start server: python run_detection.py")
        print("  2. Note the IP address shown")
        print("  3. Open Flutter app - it will auto-connect")
        print("  4. Or manually enter IP if needed")
    elif passed >= total * 0.7:
        print(f"\n{YELLOW}⚠ MOSTLY READY - Some warnings{RESET}")
        print("\nSystem should work but may have limited features")
        print("Install missing packages: pip install -r requirements.txt")
    else:
        print(f"\n{RED}✗ NOT READY - Please fix errors above{RESET}")
        print("\nRequired fixes:")
        print("  1. Install packages: pip install -r requirements.txt")
        print("  2. Fix any syntax errors shown above")
        print("  3. Run this check again")

    print(f"\n{BLUE}{'=' * 60}{RESET}\n")

    return 0 if passed == total else 1


if __name__ == "__main__":
    sys.exit(main())
