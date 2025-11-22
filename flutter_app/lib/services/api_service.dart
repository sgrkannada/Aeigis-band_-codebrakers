import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/sensor_data.dart';

/// API Service for communicating with Raspberry Pi server
class ApiService {
  String? _baseUrl;
  bool _isConnected = false;
  Timer? _keepAliveTimer;
  Timer? _autoDiscoveryTimer;

  // Timeout durations
  static const Duration connectionTimeout = Duration(seconds: 5);
  static const Duration requestTimeout = Duration(seconds: 3);

  // Fixed port for consistency
  static const int serverPort = 5000;

  // Common IP ranges to scan
  static const List<String> commonIPs = [
    '192.168.43.1', // Mobile hotspot (phone)
    '192.168.43.100', // Common Pi IP on hotspot
    '192.168.1.100', // Home network
    '192.168.0.100', // Alternative home network
    '10.0.0.100', // Another common range
    '127.0.0.1', // Localhost (for testing)
  ];

  /// Get base URL
  String? get baseUrl => _baseUrl;

  /// Check if connected
  bool get isConnected => _isConnected;

  /// Set Raspberry Pi IP address and base URL
  void setRaspberryPiIp(String ip) {
    // Clean up IP address
    ip = ip.trim();

    // Add http:// if not present
    if (!ip.startsWith('http://') && !ip.startsWith('https://')) {
      ip = 'http://$ip';
    }

    // Add port if not present
    if (!ip.contains(':5000')) {
      ip = '$ip:5000';
    }

    _baseUrl = ip;
    print('API Service: Base URL set to $_baseUrl');
  }

  /// Auto-discover Raspberry Pi on the network
  Future<String?> autoDiscover() async {
    print('Starting auto-discovery...');

    // Try common IPs first
    for (String ip in commonIPs) {
      print('Trying $ip...');
      String url = _formatUrl(ip);
      if (await _tryConnect(url)) {
        print('✓ Found Raspberry Pi at $ip');
        return ip;
      }
    }

    // Try to scan local network subnet
    String? localIP = await _getLocalIP();
    if (localIP != null) {
      String subnet = _getSubnet(localIP);
      print('Scanning subnet: $subnet.x');

      // Scan last 50 IPs in subnet (faster)
      for (int i = 1; i < 255; i += 5) {
        String ip = '$subnet.$i';
        String url = _formatUrl(ip);
        if (await _tryConnect(url)) {
          print('✓ Found Raspberry Pi at $ip');
          return ip;
        }
      }
    }

    return null;
  }

  /// Format URL with fixed port
  String _formatUrl(String ip) {
    ip = ip.trim();
    if (!ip.startsWith('http://') && !ip.startsWith('https://')) {
      ip = 'http://$ip';
    }
    if (!ip.contains(':$serverPort')) {
      ip = '$ip:$serverPort';
    }
    return ip;
  }

  /// Try to connect to a specific URL
  Future<bool> _tryConnect(String url) async {
    try {
      final response =
          await http.get(Uri.parse('$url/test')).timeout(Duration(seconds: 1));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// Get local IP address
  Future<String?> _getLocalIP() async {
    try {
      final interfaces = await NetworkInterface.list();
      for (var interface in interfaces) {
        for (var addr in interface.addresses) {
          if (addr.type == InternetAddressType.IPv4 && !addr.isLoopback) {
            return addr.address;
          }
        }
      }
    } catch (e) {
      print('Error getting local IP: $e');
    }
    return null;
  }

  /// Extract subnet from IP (e.g., 192.168.1.5 -> 192.168.1)
  String _getSubnet(String ip) {
    List<String> parts = ip.split('.');
    return '${parts[0]}.${parts[1]}.${parts[2]}';
  }

  /// Start auto-discovery in background
  void startAutoDiscovery(Function(String) onFound) {
    _autoDiscoveryTimer?.cancel();
    _autoDiscoveryTimer = Timer.periodic(Duration(seconds: 10), (timer) async {
      if (!_isConnected) {
        String? ip = await autoDiscover();
        if (ip != null) {
          onFound(ip);
          timer.cancel();
        }
      }
    });
  }

  /// Stop auto-discovery
  void stopAutoDiscovery() {
    _autoDiscoveryTimer?.cancel();
    _autoDiscoveryTimer = null;
  }

  /// Test connection to Raspberry Pi
  Future<bool> testConnection(String ip) async {
    try {
      setRaspberryPiIp(ip);

      final response = await http
          .get(Uri.parse('$_baseUrl/test'))
          .timeout(connectionTimeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('Connection test successful: ${data['message']}');
        _isConnected = true;
        _startKeepAlive();
        return true;
      } else {
        print('Connection test failed: ${response.statusCode}');
        _isConnected = false;
        return false;
      }
    } catch (e) {
      print('Connection test error: $e');
      _isConnected = false;
      return false;
    }
  }

  /// Start keep-alive timer to maintain connection
  void _startKeepAlive() {
    _keepAliveTimer?.cancel();
    _keepAliveTimer = Timer.periodic(Duration(seconds: 30), (timer) async {
      try {
        await http
            .get(Uri.parse('$_baseUrl/test'))
            .timeout(Duration(seconds: 2));
      } catch (e) {
        print('Keep-alive failed: $e');
        _isConnected = false;
        timer.cancel();
      }
    });
  }

  /// Stop keep-alive timer
  void stopKeepAlive() {
    _keepAliveTimer?.cancel();
    _keepAliveTimer = null;
  }

  /// Fetch live sensor data
  Future<SensorData?> fetchLiveData() async {
    if (_baseUrl == null) {
      throw Exception('Raspberry Pi IP not set. Please connect first.');
    }

    try {
      final response = await http
          .get(Uri.parse('$_baseUrl/live-data'))
          .timeout(requestTimeout);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return SensorData.fromJson(jsonData);
      } else {
        print('Failed to fetch live data: ${response.statusCode}');
        return null;
      }
    } on TimeoutException {
      print('Request timeout while fetching live data');
      _isConnected = false;
      return null;
    } catch (e) {
      print('Error fetching live data: $e');
      _isConnected = false;
      return null;
    }
  }

  /// Fetch alert status
  Future<AlertStatus?> fetchAlert() async {
    if (_baseUrl == null) {
      throw Exception('Raspberry Pi IP not set. Please connect first.');
    }

    try {
      final response =
          await http.get(Uri.parse('$_baseUrl/alert')).timeout(requestTimeout);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return AlertStatus.fromJson(jsonData);
      } else {
        print('Failed to fetch alert: ${response.statusCode}');
        return null;
      }
    } on TimeoutException {
      print('Request timeout while fetching alert');
      return null;
    } catch (e) {
      print('Error fetching alert: $e');
      return null;
    }
  }

  /// Fetch system status
  Future<Map<String, dynamic>?> fetchStatus() async {
    if (_baseUrl == null) {
      throw Exception('Raspberry Pi IP not set. Please connect first.');
    }

    try {
      final response =
          await http.get(Uri.parse('$_baseUrl/status')).timeout(requestTimeout);

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        print('Failed to fetch status: ${response.statusCode}');
        return null;
      }
    } on TimeoutException {
      print('Request timeout while fetching status');
      return null;
    } catch (e) {
      print('Error fetching status: $e');
      return null;
    }
  }

  /// Fetch detection history
  Future<List<SensorData>?> fetchHistory() async {
    if (_baseUrl == null) {
      throw Exception('Raspberry Pi IP not set. Please connect first.');
    }

    try {
      final response = await http
          .get(Uri.parse('$_baseUrl/history'))
          .timeout(requestTimeout);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        final List<dynamic> historyList = jsonData['history'] ?? [];

        return historyList.map((item) => SensorData.fromJson(item)).toList();
      } else {
        print('Failed to fetch history: ${response.statusCode}');
        return null;
      }
    } on TimeoutException {
      print('Request timeout while fetching history');
      return null;
    } catch (e) {
      print('Error fetching history: $e');
      return null;
    }
  }

  /// Get API information
  Future<Map<String, dynamic>?> getApiInfo() async {
    if (_baseUrl == null) {
      throw Exception('Raspberry Pi IP not set. Please connect first.');
    }

    try {
      final response =
          await http.get(Uri.parse('$_baseUrl/')).timeout(requestTimeout);

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return null;
      }
    } catch (e) {
      print('Error getting API info: $e');
      return null;
    }
  }

  /// Disconnect from Raspberry Pi
  void disconnect() {
    _baseUrl = null;
    _isConnected = false;
    stopKeepAlive();
    print('API Service: Disconnected');
  }

  /// Dispose resources
  void dispose() {
    stopKeepAlive();
    stopAutoDiscovery();
  }

  /// Stream of live data (polls every second)
  Stream<SensorData> getLiveDataStream() async* {
    while (_isConnected && _baseUrl != null) {
      final data = await fetchLiveData();
      if (data != null) {
        yield data;
      }
      await Future.delayed(Duration(seconds: 1));
    }
  }

  /// Stream of alert status (polls every second)
  Stream<AlertStatus> getAlertStream() async* {
    while (_isConnected && _baseUrl != null) {
      final alert = await fetchAlert();
      if (alert != null) {
        yield alert;
      }
      await Future.delayed(Duration(seconds: 1));
    }
  }
}
