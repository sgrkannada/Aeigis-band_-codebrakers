#!/usr/bin/env python3
"""
Connection Troubleshooting Script
Tests server connectivity and provides detailed diagnostics
"""

import os
import socket
import sys

# Color codes
GREEN = "\033[92m"
RED = "\033[91m"
YELLOW = "\033[93m"
BLUE = "\033[94m"
CYAN = "\033[96m"
RESET = "\033[0m"


def print_header(text):
    print(f"\n{BLUE}{'=' * 70}{RESET}")
    print(f"{BLUE}{text.center(70)}{RESET}")
    print(f"{BLUE}{'=' * 70}{RESET}\n")


def print_success(text):
    print(f"{GREEN}✓ {text}{RESET}")


def print_error(text):
    print(f"{RED}✗ {text}{RESET}")


def print_warning(text):
    print(f"{YELLOW}⚠ {text}{RESET}")


def print_info(text):
    print(f"{CYAN}→ {text}{RESET}")


def get_local_ip():
    """Get local IP address"""
    try:
        # Create a socket to determine local IP
        s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        s.connect(("8.8.8.8", 80))
        local_ip = s.getsockname()[0]
        s.close()
        return local_ip
    except Exception as e:
        return None


def get_all_ips():
    """Get all network interfaces and IPs"""
    import socket

    hostname = socket.gethostname()
    ips = []

    try:
        # Get all IPs associated with hostname
        for info in socket.getaddrinfo(hostname, None):
            ip = info[4][0]
            if ip not in ips and not ip.startswith("127."):
                ips.append(ip)
    except:
        pass

    return ips


def check_port_available(port=5000):
    """Check if port is available or in use"""
    sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    result = sock.connect_ex(("127.0.0.1", port))
    sock.close()
    return result == 0  # True if port is in use (server running)


def test_server_endpoint(ip, port=5000):
    """Test if server is responding"""
    try:
        import http.client

        conn = http.client.HTTPConnection(ip, port, timeout=3)
        conn.request("GET", "/test")
        response = conn.getresponse()
        data = response.read()
        conn.close()
        return response.status == 200
    except:
        return False


def get_wifi_ssid():
    """Get current WiFi SSID (Windows)"""
    try:
        import subprocess

        result = subprocess.run(
            ["netsh", "wlan", "show", "interfaces"], capture_output=True, text=True
        )
        for line in result.stdout.split("\n"):
            if "SSID" in line and "BSSID" not in line:
                return line.split(":")[1].strip()
    except:
        pass
    return "Unable to detect"


def main():
    print_header("CONNECTION TROUBLESHOOTING TOOL")

    print("This tool will help diagnose connection issues between")
    print("your Python server and Flutter mobile app.\n")

    # Step 1: Check local IP
    print_header("STEP 1: Network Information")

    local_ip = get_local_ip()
    if local_ip:
        print_success(f"Primary IP Address: {local_ip}")
        print_info("Use this IP in your Flutter app!")
    else:
        print_error("Could not determine local IP address")

    # Get all IPs
    all_ips = get_all_ips()
    if all_ips:
        print("\n" + CYAN + "All available IP addresses:" + RESET)
        for ip in all_ips:
            print(f"  • {ip}")

    # Get WiFi SSID
    ssid = get_wifi_ssid()
    print(f"\n{CYAN}WiFi Network: {ssid}{RESET}")
    print_warning("Make sure your phone is connected to the SAME WiFi!")

    # Step 2: Check if server is running
    print_header("STEP 2: Server Status")

    port_in_use = check_port_available(5000)
    if port_in_use:
        print_success("Server is running on port 5000")
    else:
        print_error("Server is NOT running on port 5000")
        print_info("Start the server first: python run_detection.py")
        return

    # Step 3: Test endpoints
    print_header("STEP 3: Testing Server Endpoints")

    if local_ip:
        # Test localhost
        print(f"\n{CYAN}Testing localhost (127.0.0.1)...{RESET}")
        if test_server_endpoint("127.0.0.1"):
            print_success("Server responds on localhost")
        else:
            print_error("Server NOT responding on localhost")

        # Test local IP
        print(f"\n{CYAN}Testing local IP ({local_ip})...{RESET}")
        if test_server_endpoint(local_ip):
            print_success(f"Server responds on {local_ip}")
            print_success("This IP should work in your Flutter app!")
        else:
            print_error(f"Server NOT responding on {local_ip}")
            print_warning("Firewall may be blocking connections")

    # Step 4: Flutter app instructions
    print_header("STEP 4: Flutter App Connection")

    print("To connect your Flutter app:\n")
    print(f"{GREEN}1. Make sure phone is on WiFi: {ssid}{RESET}")
    print(f"{GREEN}2. Open Flutter app{RESET}")
    print(f"{GREEN}3. Enter this IP address:{RESET}")
    print(f"\n{CYAN}   ╔══════════════════════════════╗{RESET}")
    print(f"{CYAN}   ║  {local_ip:^28} ║{RESET}")
    print(f"{CYAN}   ╚══════════════════════════════╝{RESET}\n")
    print(f"{GREEN}4. Tap 'Connect'{RESET}")
    print(f"{GREEN}5. Dashboard should open!{RESET}\n")

    # Step 5: Manual test commands
    print_header("STEP 5: Manual Testing")

    print("Test the connection manually with these commands:\n")
    print(f"{CYAN}From this computer:{RESET}")
    print(f"  curl http://localhost:5000/test")
    print(f"  curl http://{local_ip}:5000/test\n")

    print(f"{CYAN}From your phone (using terminal app):{RESET}")
    print(f"  curl http://{local_ip}:5000/test\n")

    print(f"{CYAN}In web browser (on phone or computer):{RESET}")
    print(f"  http://{local_ip}:5000/test\n")

    # Step 6: Troubleshooting tips
    print_header("STEP 6: Troubleshooting Tips")

    print(f"{YELLOW}If connection still fails:{RESET}\n")
    print("1. Check firewall settings:")
    print("   • Windows: Allow Python through firewall")
    print("   • Add exception for port 5000\n")

    print("2. Verify same WiFi network:")
    print("   • Phone and computer must be on same network")
    print("   • Not on mobile data\n")

    print("3. Try disabling firewall temporarily:")
    print("   • Windows: Settings → Windows Security → Firewall")
    print("   • Test connection, then re-enable\n")

    print("4. Check if VPN is interfering:")
    print("   • Disconnect VPN on computer and phone")
    print("   • Try connection again\n")

    print("5. Restart network:")
    print("   • Restart WiFi router")
    print("   • Reconnect both devices\n")

    print("6. Use mobile hotspot:")
    print("   • Create hotspot on phone")
    print("   • Connect computer to phone's hotspot")
    print("   • Server IP will likely be 192.168.43.1\n")

    # Step 7: Quick test
    print_header("STEP 7: Quick Web Browser Test")

    print(f"Open this URL in your phone's web browser:\n")
    print(f"{CYAN}http://{local_ip}:5000/test{RESET}\n")
    print("If you see a JSON response with 'API is working!', then:")
    print(f"{GREEN}✓ Server is accessible from your phone{RESET}")
    print(f"{GREEN}✓ Flutter app should work too!{RESET}\n")

    print("If you see 'Unable to connect' or timeout:")
    print(f"{RED}✗ Network issue - check firewall/WiFi{RESET}\n")

    # Summary
    print_header("CONNECTION SUMMARY")

    print(f"{CYAN}Server IP:{RESET} {local_ip}")
    print(f"{CYAN}Port:{RESET} 5000")
    print(f"{CYAN}WiFi:{RESET} {ssid}")
    print(
        f"{CYAN}Server Status:{RESET} {'Running ✓' if port_in_use else 'Not Running ✗'}"
    )
    print(f"\n{CYAN}Full URL for Flutter app:{RESET}")
    print(f"  http://{local_ip}:5000\n")

    print(f"{GREEN}Copy this IP into your Flutter app: {local_ip}{RESET}\n")

    print_header("END OF DIAGNOSTICS")
    print(f"\n{CYAN}Need more help? Check these files:{RESET}")
    print("  • FIX_MODEL_ERROR.md")
    print("  • README_QUICK_START.md")
    print("  • SUCCESS_READY_TO_START.md\n")


if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        print(f"\n\n{YELLOW}Interrupted by user{RESET}\n")
        sys.exit(0)
    except Exception as e:
        print(f"\n{RED}Error: {e}{RESET}\n")
        import traceback

        traceback.print_exc()
        sys.exit(1)
