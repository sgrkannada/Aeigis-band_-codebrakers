import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/sensor_data.dart';
import '../services/api_service.dart';

/// Main App State Provider
/// Manages sensor data, alerts, and emergency response
class AppProvider with ChangeNotifier {
  // Services
  final ApiService _apiService = ApiService();

  // Expose API service for auto-discovery
  ApiService get apiService => _apiService;

  // State
  SensorData _currentData = SensorData.empty();
  ConnectionStatus _connectionStatus = ConnectionStatus.disconnected();
  bool _isMonitoring = false;
  bool _isAlertActive = false;
  bool _isEmergencyCallActive = false;
  Timer? _monitoringTimer;
  Timer? _alertTimer;
  Timer? _emergencyTimer;
  DateTime? _alertStartTime;
  int _connectionFailureCount = 0;
  static const int _maxConnectionFailures = 3;

  // History
  final List<SensorData> _dataHistory = [];
  final int _maxHistorySize = 100;

  // Settings
  String _customRingtone = 'default';
  bool _vibrationEnabled = true;
  bool _flashlightEnabled = true;
  bool _soundEnabled = true;
  int _alertTimeoutSeconds = 10;
  String _emergencyDoctorNumber = '+1-555-DOCTOR';
  String _emergencyDoctorName = 'Dr. Smith';

  // Chart data
  final List<double> _ecgChartData = [];
  final List<double> _axChartData = [];
  final List<double> _ayChartData = [];
  final List<double> _azChartData = [];
  final int _maxChartPoints = 60; // 60 seconds of data

  // Getters
  SensorData get currentData => _currentData;
  ConnectionStatus get connectionStatus => _connectionStatus;
  bool get isConnected =>
      _connectionStatus.isConnected &&
      _connectionFailureCount < _maxConnectionFailures;
  bool get isMonitoring => _isMonitoring && isConnected;
  bool get isAlertActive => _isAlertActive;
  bool get isEmergencyCallActive => _isEmergencyCallActive;
  List<SensorData> get dataHistory => List.unmodifiable(_dataHistory);
  List<double> get ecgChartData => List.unmodifiable(_ecgChartData);
  List<double> get axChartData => List.unmodifiable(_axChartData);
  List<double> get ayChartData => List.unmodifiable(_ayChartData);
  List<double> get azChartData => List.unmodifiable(_azChartData);

  // Settings getters
  String get customRingtone => _customRingtone;
  bool get vibrationEnabled => _vibrationEnabled;
  bool get flashlightEnabled => _flashlightEnabled;
  bool get soundEnabled => _soundEnabled;
  int get alertTimeoutSeconds => _alertTimeoutSeconds;
  String get emergencyDoctorNumber => _emergencyDoctorNumber;
  String get emergencyDoctorName => _emergencyDoctorName;

  // Alert countdown
  int? get alertCountdown {
    if (_alertStartTime == null) return null;
    final elapsed = DateTime.now().difference(_alertStartTime!).inSeconds;
    final remaining = _alertTimeoutSeconds - elapsed;
    return remaining > 0 ? remaining : 0;
  }

  AppProvider() {
    _loadSettings();
  }

  /// Load settings from SharedPreferences
  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _customRingtone = prefs.getString('custom_ringtone') ?? 'default';
      _vibrationEnabled = prefs.getBool('vibration_enabled') ?? true;
      _flashlightEnabled = prefs.getBool('flashlight_enabled') ?? true;
      _soundEnabled = prefs.getBool('sound_enabled') ?? true;
      _alertTimeoutSeconds = prefs.getInt('alert_timeout') ?? 10;
      _emergencyDoctorNumber =
          prefs.getString('emergency_doctor_number') ?? '+1-555-DOCTOR';
      _emergencyDoctorName =
          prefs.getString('emergency_doctor_name') ?? 'Dr. Smith';
      notifyListeners();
    } catch (e) {
      print('Error loading settings: $e');
    }
  }

  /// Save settings to SharedPreferences
  Future<void> _saveSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('custom_ringtone', _customRingtone);
      await prefs.setBool('vibration_enabled', _vibrationEnabled);
      await prefs.setBool('flashlight_enabled', _flashlightEnabled);
      await prefs.setBool('sound_enabled', _soundEnabled);
      await prefs.setInt('alert_timeout', _alertTimeoutSeconds);
      await prefs.setString('emergency_doctor_number', _emergencyDoctorNumber);
      await prefs.setString('emergency_doctor_name', _emergencyDoctorName);
    } catch (e) {
      print('Error saving settings: $e');
    }
  }

  /// Update settings
  Future<void> updateSettings({
    String? customRingtone,
    bool? vibrationEnabled,
    bool? flashlightEnabled,
    bool? soundEnabled,
    int? alertTimeoutSeconds,
    String? emergencyDoctorNumber,
    String? emergencyDoctorName,
  }) async {
    if (customRingtone != null) _customRingtone = customRingtone;
    if (vibrationEnabled != null) _vibrationEnabled = vibrationEnabled;
    if (flashlightEnabled != null) _flashlightEnabled = flashlightEnabled;
    if (soundEnabled != null) _soundEnabled = soundEnabled;
    if (alertTimeoutSeconds != null) {
      _alertTimeoutSeconds = alertTimeoutSeconds;
    }
    if (emergencyDoctorNumber != null) {
      _emergencyDoctorNumber = emergencyDoctorNumber;
    }
    if (emergencyDoctorName != null) {
      _emergencyDoctorName = emergencyDoctorName;
    }

    await _saveSettings();
    notifyListeners();
  }

  /// Connect to Raspberry Pi
  Future<bool> connect(String raspberryPiIp) async {
    try {
      final success = await _apiService.testConnection(raspberryPiIp);

      if (success) {
        _connectionStatus = ConnectionStatus.connected(raspberryPiIp);
        notifyListeners();
        return true;
      } else {
        _connectionStatus = ConnectionStatus.disconnected(
          'Failed to connect to Raspberry Pi',
        );
        notifyListeners();
        return false;
      }
    } catch (e) {
      _connectionStatus = ConnectionStatus.disconnected(e.toString());
      notifyListeners();
      return false;
    }
  }

  /// Disconnect from Raspberry Pi
  void disconnect() {
    stopMonitoring();
    _apiService.disconnect();
    _connectionStatus = ConnectionStatus.disconnected();
    _currentData = SensorData.empty();
    _clearChartData();
    notifyListeners();
  }

  /// Start monitoring sensor data
  void startMonitoring() {
    if (!_connectionStatus.isConnected) {
      print('Cannot start monitoring: Not connected');
      return;
    }

    if (_isMonitoring) {
      print('Already monitoring');
      return;
    }

    _isMonitoring = true;
    _monitoringTimer = Timer.periodic(Duration(seconds: 1), (_) {
      _fetchLiveData();
    });

    notifyListeners();
    print('Monitoring started');
  }

  /// Stop monitoring
  void stopMonitoring() {
    _isMonitoring = false;
    _monitoringTimer?.cancel();
    _monitoringTimer = null;
    stopAlert();
    notifyListeners();
    print('Monitoring stopped');
  }

  /// Fetch live data from Raspberry Pi
  Future<void> _fetchLiveData() async {
    try {
      final data = await _apiService.fetchLiveData();

      if (data != null) {
        // === DEBUG LOGGING START ===
        print('========================================');
        print('RECEIVED DATA FROM BACKEND:');
        print('  ecg: ${data.ecg}');
        print('  prediction: ${data.prediction}');
        print('  confidence: ${data.confidence}');
        print('  alert: ${data.alert}');
        print('  emergency: ${data.emergency}');
        print('  status: ${data.status}');
        print('  isSeizureDetected: ${data.isSeizureDetected}');
        print('  _isAlertActive: $_isAlertActive');
        print('========================================');
        // === DEBUG LOGGING END ===

        // Reset connection failure count on successful data fetch
        _connectionFailureCount = 0;
        _connectionStatus =
            ConnectionStatus.connected(_apiService.baseUrl ?? 'unknown');

        _currentData = data;

        // Add to history
        _dataHistory.add(data);
        if (_dataHistory.length > _maxHistorySize) {
          _dataHistory.removeAt(0);
        }

        // Update chart data
        _updateChartData(data);

        // Check for seizure
        if (data.isSeizureDetected && !_isAlertActive) {
          print('🚨🚨🚨 SEIZURE DETECTED - STARTING ALERT! 🚨🚨🚨');
          _startAlert();
        } else if (!data.isSeizureDetected && _isAlertActive) {
          print('✓ Seizure stopped - stopping alert');
          stopAlert();
        } else if (data.isSeizureDetected && _isAlertActive) {
          print('⚠️ Seizure still active (alert already running)');
        } else {
          print('✓ Normal status - no seizure detected');
        }

        notifyListeners();
      } else {
        print('⚠️ WARNING: Received null data from API');
        _handleConnectionFailure();
      }
    } catch (e) {
      print('❌ ERROR fetching live data: $e');
      _handleConnectionFailure();
    }
  }

  /// Handle connection failure
  void _handleConnectionFailure() {
    _connectionFailureCount++;
    print(
        '⚠️ Connection failure count: $_connectionFailureCount/$_maxConnectionFailures');

    if (_connectionFailureCount >= _maxConnectionFailures) {
      print('❌ Backend OFFLINE - Connection lost!');
      _connectionStatus =
          ConnectionStatus.disconnected('Connection lost - backend offline');
      notifyListeners();
    }
  }

  /// Update chart data
  void _updateChartData(SensorData data) {
    _ecgChartData.add(data.ecg.toDouble());
    _axChartData.add(data.ax);
    _ayChartData.add(data.ay);
    _azChartData.add(data.az);

    // Keep only last N points
    if (_ecgChartData.length > _maxChartPoints) {
      _ecgChartData.removeAt(0);
      _axChartData.removeAt(0);
      _ayChartData.removeAt(0);
      _azChartData.removeAt(0);
    }
  }

  /// Clear chart data
  void _clearChartData() {
    _ecgChartData.clear();
    _axChartData.clear();
    _ayChartData.clear();
    _azChartData.clear();
  }

  /// Start alert (seizure detected)
  Future<void> _startAlert() async {
    if (_isAlertActive) return;

    _isAlertActive = true;
    _alertStartTime = DateTime.now();
    notifyListeners();

    print('🚨 ALERT: Seizure detected!');

    // Start vibration
    if (_vibrationEnabled) {
      _startVibration();
    }

    // Start sound alert
    if (_soundEnabled) {
      _playAlertSound();
    }

    // Start countdown timer for emergency call
    _startAlertCountdown();
  }

  /// Stop alert
  Future<void> stopAlert() async {
    if (!_isAlertActive) return;

    _isAlertActive = false;
    _alertStartTime = null;
    _alertTimer?.cancel();
    _alertTimer = null;

    // Stop vibration
    await _stopVibration();

    // Stop sound
    await _stopAlertSound();

    notifyListeners();
    print('Alert stopped');
  }

  /// Start alert countdown
  void _startAlertCountdown() {
    _alertTimer?.cancel();
    _alertTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      final countdown = alertCountdown;

      if (countdown != null && countdown <= 0) {
        timer.cancel();
        _initiateEmergencyCall();
      }

      notifyListeners();
    });
  }

  /// Initiate emergency call to doctor
  Future<void> _initiateEmergencyCall() async {
    if (_isEmergencyCallActive) return;

    _isEmergencyCallActive = true;
    notifyListeners();

    print('📞 Initiating emergency call to $_emergencyDoctorName...');

    // Simulate call duration (30 seconds)
    _emergencyTimer = Timer(Duration(seconds: 30), () {
      _endEmergencyCall();
    });
  }

  /// Cancel emergency call (user dismissed alert in time)
  void cancelEmergencyCall() {
    _emergencyTimer?.cancel();
    _emergencyTimer = null;
    _endEmergencyCall();
  }

  /// End emergency call
  void _endEmergencyCall() {
    _isEmergencyCallActive = false;
    stopAlert();
    notifyListeners();
    print('Emergency call ended');
  }

  /// Start vibration pattern
  Future<void> _startVibration() async {
    try {
      // Use haptic feedback as fallback
      HapticFeedback.heavyImpact();
      // Repeat vibration
      Timer.periodic(Duration(milliseconds: 500), (timer) {
        if (!_isAlertActive) {
          timer.cancel();
          return;
        }
        HapticFeedback.heavyImpact();
      });
    } catch (e) {
      print('Error starting vibration: $e');
    }
  }

  /// Stop vibration
  Future<void> _stopVibration() async {
    // Vibration will stop when alert is cancelled
  }

  /// Play alert sound
  Future<void> _playAlertSound() async {
    try {
      print('🔊 Playing alert sound...');
      // Sound would be played here with audioplayers package
      // For now, just log
    } catch (e) {
      print('Error playing alert sound: $e');
    }
  }

  /// Stop alert sound
  Future<void> _stopAlertSound() async {
    try {
      print('🔇 Stopping alert sound...');
    } catch (e) {
      print('Error stopping alert sound: $e');
    }
  }

  /// Get connection status message
  String getConnectionStatusMessage() {
    if (_connectionStatus.isConnected) {
      return 'Connected to ${_connectionStatus.raspberryPiIp}';
    } else if (_connectionStatus.errorMessage != null) {
      return 'Error: ${_connectionStatus.errorMessage}';
    } else {
      return 'Not connected';
    }
  }

  @override
  void dispose() {
    _monitoringTimer?.cancel();
    _alertTimer?.cancel();
    _emergencyTimer?.cancel();
    _apiService.dispose();
    super.dispose();
  }
}
