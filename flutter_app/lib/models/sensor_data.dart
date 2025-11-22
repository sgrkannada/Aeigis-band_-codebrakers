/// Sensor Data Model
/// Represents real-time data from ECG and accelerometer sensors
class SensorData {
  final int ecg;
  final double ax;
  final double ay;
  final double az;
  final int prediction;
  final double confidence;
  final String timestamp;
  final String status;
  final bool alert;
  final bool emergency;

  SensorData({
    required this.ecg,
    required this.ax,
    required this.ay,
    required this.az,
    required this.prediction,
    required this.confidence,
    required this.timestamp,
    required this.status,
    required this.alert,
    this.emergency = false,
  });

  /// Create SensorData from JSON
  factory SensorData.fromJson(Map<String, dynamic> json) {
    // Debug logging
    print('📦 SensorData.fromJson - Parsing JSON:');
    print('   Raw JSON: $json');
    print('   alert: ${json['alert']} (type: ${json['alert'].runtimeType})');
    print(
        '   prediction: ${json['prediction']} (type: ${json['prediction'].runtimeType})');
    print(
        '   emergency: ${json['emergency']} (type: ${json['emergency'].runtimeType})');

    final sensorData = SensorData(
      ecg: json['ecg'] ?? 0,
      ax: (json['ax'] ?? 0.0).toDouble(),
      ay: (json['ay'] ?? 0.0).toDouble(),
      az: (json['az'] ?? 0.0).toDouble(),
      prediction: json['prediction'] ?? 0,
      confidence: (json['confidence'] ?? 0.0).toDouble(),
      timestamp: json['timestamp'] ?? '',
      status: json['status'] ?? 'Unknown',
      alert: json['alert'] ?? false,
      emergency: json['emergency'] ?? false,
    );

    print(
        '   Created SensorData: alert=${sensorData.alert}, prediction=${sensorData.prediction}');
    print('   isSeizureDetected: ${sensorData.isSeizureDetected}');

    return sensorData;
  }

  /// Convert SensorData to JSON
  Map<String, dynamic> toJson() {
    return {
      'ecg': ecg,
      'ax': ax,
      'ay': ay,
      'az': az,
      'prediction': prediction,
      'confidence': confidence,
      'timestamp': timestamp,
      'status': status,
      'alert': alert,
      'emergency': emergency,
    };
  }

  /// Check if seizure is detected
  bool get isSeizureDetected {
    final result = alert && prediction == 1;
    if (alert || prediction == 1) {
      print(
          '🔍 isSeizureDetected check: alert=$alert, prediction=$prediction, result=$result');
    }
    return result;
  }

  /// Get confidence percentage
  String get confidencePercent => '${(confidence * 100).toStringAsFixed(1)}%';

  /// Get acceleration magnitude
  double get accelerationMagnitude {
    return (ax * ax + ay * ay + az * az).abs();
  }

  /// Create empty/default sensor data
  factory SensorData.empty() {
    return SensorData(
      ecg: 0,
      ax: 0.0,
      ay: 0.0,
      az: 0.0,
      prediction: 0,
      confidence: 0.0,
      timestamp: DateTime.now().toIso8601String(),
      status: 'Waiting for data...',
      alert: false,
      emergency: false,
    );
  }

  /// Create a copy with some fields updated
  SensorData copyWith({
    int? ecg,
    double? ax,
    double? ay,
    double? az,
    int? prediction,
    double? confidence,
    String? timestamp,
    String? status,
    bool? alert,
    bool? emergency,
  }) {
    return SensorData(
      ecg: ecg ?? this.ecg,
      ax: ax ?? this.ax,
      ay: ay ?? this.ay,
      az: az ?? this.az,
      prediction: prediction ?? this.prediction,
      confidence: confidence ?? this.confidence,
      timestamp: timestamp ?? this.timestamp,
      status: status ?? this.status,
      alert: alert ?? this.alert,
      emergency: emergency ?? this.emergency,
    );
  }

  @override
  String toString() {
    return 'SensorData(ecg: $ecg, accel: ($ax, $ay, $az), prediction: $prediction, status: $status)';
  }
}

/// Alert Status Model
class AlertStatus {
  final int seizure;
  final bool emergency;
  final String status;
  final double confidence;
  final String timestamp;

  AlertStatus({
    required this.seizure,
    this.emergency = false,
    required this.status,
    required this.confidence,
    required this.timestamp,
  });

  factory AlertStatus.fromJson(Map<String, dynamic> json) {
    return AlertStatus(
      seizure: json['seizure'] ?? 0,
      emergency: json['emergency'] ?? false,
      status: json['status'] ?? 'Unknown',
      confidence: (json['confidence'] ?? 0.0).toDouble(),
      timestamp: json['timestamp'] ?? '',
    );
  }

  bool get isSeizureActive => seizure == 1;
  bool get isEmergency => emergency;
}

/// Connection Status Model
class ConnectionStatus {
  final bool isConnected;
  final String? raspberryPiIp;
  final String? errorMessage;

  ConnectionStatus({
    required this.isConnected,
    this.raspberryPiIp,
    this.errorMessage,
  });

  factory ConnectionStatus.disconnected([String? error]) {
    return ConnectionStatus(isConnected: false, errorMessage: error);
  }

  factory ConnectionStatus.connected(String ip) {
    return ConnectionStatus(isConnected: true, raspberryPiIp: ip);
  }
}
