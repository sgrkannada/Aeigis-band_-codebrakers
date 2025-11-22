import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:torch_light/torch_light.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:volume_controller/volume_controller.dart';
import 'package:http/http.dart' as http;
import '../providers/app_provider.dart';
import '../widgets/sensor_card.dart';
import '../widgets/ecg_chart.dart';
import '../widgets/acceleration_chart.dart';

/// Dashboard Screen
/// Main monitoring interface showing live sensor data and alerts
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin {
  late AnimationController _alertAnimationController;
  late Animation<double> _alertPulseAnimation;

  // Emergency response
  bool _isFlashing = false;
  bool _lastEmergencyState = false;
  bool _isBeeping = false;

  // Audio and Timer for emergency
  final AudioPlayer _audioPlayer = AudioPlayer();
  Timer? _autoCallTimer;
  Timer? _countdownTimer;
  int _countdownSeconds = 20;
  bool _emergencyDialogShown = false;
  double? _originalVolume;

  @override
  void initState() {
    super.initState();

    // Start monitoring automatically
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<AppProvider>(context, listen: false);
      if (!provider.isMonitoring) {
        provider.startMonitoring();
      }
    });

    // Setup alert animation
    _alertAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);

    _alertPulseAnimation = Tween<double>(begin: 0.9, end: 1.1).animate(
      CurvedAnimation(
        parent: _alertAnimationController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _alertAnimationController.dispose();
    _audioPlayer.dispose();
    _autoCallTimer?.cancel();
    _countdownTimer?.cancel();
    _stopEmergencyResponse();
    super.dispose();
  }

  /// Start emergency response - flashlight, vibration, alarm, audio
  Future<void> _startEmergencyResponse() async {
    if (_isFlashing) return; // Already responding

    _isFlashing = true;
    _emergencyDialogShown = true;
    _countdownSeconds = 20;
    print('🚨 EMERGENCY RESPONSE ACTIVATED 🚨');

    // Set volume to maximum
    await _setMaxVolume();

    // Start audio alarm
    await _startAudioAlarm();

    // Start flashlight flashing
    _flashlightLoop();

    // Start vibration
    _vibrationLoop();

    // Start auto-call countdown timer
    _startAutoCallTimer();
  }

  /// Set device volume to maximum
  Future<void> _setMaxVolume() async {
    try {
      // Save original volume
      _originalVolume = VolumeController().getVolume() as double?;
      print('Original volume: $_originalVolume');

      // Set to maximum volume
      VolumeController().setVolume(1.0);
      print('Volume set to maximum');
    } catch (e) {
      print('Error setting volume: $e');
    }
  }

  /// Restore original volume
  Future<void> _restoreVolume() async {
    try {
      if (_originalVolume != null) {
        VolumeController().setVolume(_originalVolume!);
        print('Volume restored to $_originalVolume');
      }
    } catch (e) {
      print('Error restoring volume: $e');
    }
  }

  /// Start audio alarm with looping
  Future<void> _startAudioAlarm() async {
    try {
      print('🔊 Starting custom ringtone alarm...');

      // Set audio to loop continuously
      await _audioPlayer.setReleaseMode(ReleaseMode.loop);

      // Try to play custom ringtone from assets
      // If you have a custom ringtone file, place it in assets/sounds/
      try {
        await _audioPlayer.play(AssetSource('sounds/emergency_alarm.mp3'));
        print('✓ Playing custom emergency ringtone');
      } catch (e) {
        print('⚠️ Custom ringtone not found, using system beep: $e');
        // Fallback to system beep if custom ringtone not available
        _startBeepLoop();
      }
    } catch (e) {
      print('Error starting audio alarm: $e');
      _startBeepLoop();
    }
  }

  /// Start auto-call timer (calls emergency after 20 seconds)
  void _startAutoCallTimer() {
    // Countdown timer to update UI
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdownSeconds > 0) {
        setState(() {
          _countdownSeconds--;
        });
      } else {
        timer.cancel();
      }
    });

    // Auto-call timer - triggers after 20 seconds
    _autoCallTimer = Timer(const Duration(seconds: 20), () {
      if (_emergencyDialogShown && mounted) {
        print('⏰ AUTO-CALLING EMERGENCY CONTACT - 20 SECONDS ELAPSED');
        print('📞 Navigating to emergency call screen...');

        // Stop emergency responses
        _stopEmergencyResponse();

        // Close dialog if open
        if (Navigator.canPop(context)) {
          Navigator.of(context).pop();
        }

        // Navigate to emergency call screen with realistic calling UI
        Navigator.of(context).pushNamed('/emergency_call');

        print('✓ Emergency call screen opened - Call simulation started');
      }
    });

    print('⏰ Auto-call timer started (20 seconds)');
  }

  /// System beep loop (fallback if custom ringtone unavailable)
  Future<void> _startBeepLoop() async {
    if (_isBeeping) return;
    _isBeeping = true;

    print('🔔 Starting system beep loop (fallback)');

    while (_isBeeping && _isFlashing) {
      try {
        // System notification sound - loud and attention-grabbing
        await SystemSound.play(SystemSoundType.alert);
        await Future.delayed(const Duration(milliseconds: 400));
      } catch (e) {
        print('Beep error: $e');
        await Future.delayed(const Duration(milliseconds: 400));
      }
    }
  }

  /// Flash the flashlight on and off
  Future<void> _flashlightLoop() async {
    while (_isFlashing) {
      try {
        // Turn on
        await TorchLight.enableTorch();
        await Future.delayed(const Duration(milliseconds: 300));

        if (!_isFlashing) break;

        // Turn off
        await TorchLight.disableTorch();
        await Future.delayed(const Duration(milliseconds: 300));
      } catch (e) {
        print('Flashlight error: $e');
        // Flashlight might not be available, continue anyway
        await Future.delayed(const Duration(milliseconds: 600));
      }
    }
  }

  /// Vibrate in pattern
  Future<void> _vibrationLoop() async {
    while (_isFlashing) {
      // Strong vibration pattern
      HapticFeedback.heavyImpact();
      await Future.delayed(const Duration(milliseconds: 200));
      HapticFeedback.heavyImpact();
      await Future.delayed(const Duration(milliseconds: 200));
      HapticFeedback.heavyImpact();
      await Future.delayed(const Duration(milliseconds: 400));
    }
  }

  /// Stop all emergency responses
  Future<void> _stopEmergencyResponse() async {
    print('Stopping emergency response...');
    _isFlashing = false;
    _isBeeping = false;
    _emergencyDialogShown = false;

    // Cancel timers
    _autoCallTimer?.cancel();
    _countdownTimer?.cancel();

    // Stop audio alarm
    try {
      print('🔇 Stopping audio alarm...');
      await _audioPlayer.stop();
      print('✓ Audio alarm stopped');
    } catch (e) {
      print('Error stopping audio: $e');
    }

    // Restore volume
    await _restoreVolume();

    // Turn off flashlight
    try {
      await TorchLight.disableTorch();
    } catch (e) {
      print('Error disabling torch: $e');
    }
  }

  /// Check for emergency state and trigger response
  void _checkEmergencyState(AppProvider provider) {
    final currentData = provider.currentData;
    print('DEBUG: Checking emergency state');

    // Check if emergency flag is set (from new 10-second window analysis)
    final isEmergency = currentData.emergency == true ||
        currentData.status.contains('SEIZURE') ||
        (currentData.prediction == 1 && currentData.alert == true);

    print('DEBUG: Checking emergency - emergency: ${currentData.emergency}, '
        'alert: ${currentData.alert}, prediction: ${currentData.prediction}, '
        'status: ${currentData.status}');

    // Trigger emergency response on state change
    if (isEmergency && !_lastEmergencyState) {
      print('🚨 SEIZURE DETECTED - ACTIVATING EMERGENCY RESPONSE 🚨');
      print('🚨 Emergency: ${currentData.emergency}');
      print('🚨 Alert: ${currentData.alert}');
      print('🚨 Status: ${currentData.status}');
      _startEmergencyResponse();

      // Show emergency dialog
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _showEmergencyDialog();
        }
      });
    } else if (!isEmergency && _lastEmergencyState) {
      // Seizure stopped
      print('✓ Seizure activity stopped - deactivating emergency response');
      _stopEmergencyResponse();
    }

    _lastEmergencyState = isEmergency;
  }

  /// Show emergency alert dialog
  void _showEmergencyDialog() {
    if (!mounted) return;

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => WillPopScope(
          onWillPop: () async => false,
          child: AlertDialog(
            backgroundColor: Colors.red[900],
            title: Row(
              children: [
                const Icon(Icons.warning_amber_rounded,
                    color: Colors.white, size: 32),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'SEIZURE DETECTED!',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Emergency response activated:',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
                const SizedBox(height: 12),
                _buildEmergencyItem('🔊 Emergency alarm at MAXIMUM volume'),
                _buildEmergencyItem('📱 Phone vibrating continuously'),
                _buildEmergencyItem('🔦 Flashlight flashing (SOS pattern)'),
                const SizedBox(height: 20),

                // Auto-call countdown
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.5),
                      width: 2,
                    ),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.timer_outlined,
                        color: Colors.white,
                        size: 32,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'AUTO-CALLING IN:',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$_countdownSeconds',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                        ),
                      ),
                      Text(
                        'seconds',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        '⚠️ Press STOP to cancel emergency call',
                        style: TextStyle(
                          color: Colors.yellowAccent,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              // STOP button
              TextButton.icon(
                onPressed: () {
                  _stopEmergencyResponse();
                  Navigator.of(context).pop();
                },
                icon: const Icon(Icons.stop_circle, size: 20),
                label: const Text(
                  'STOP',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: TextButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.red[900],
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                ),
              ),
              const SizedBox(width: 8),
              // CALL NOW button
              ElevatedButton.icon(
                onPressed: () {
                  _autoCallTimer?.cancel();
                  _countdownTimer?.cancel();
                  Navigator.of(context).pop();
                  Navigator.of(context).pushNamed('/emergency_call');
                },
                icon: const Icon(Icons.phone, size: 20),
                label: const Text(
                  'CALL NOW',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                ),
              ),
            ],
          ),
        ),
      );
    } catch (e) {
      print('Error showing dialog: $e');
    }
  }

  Widget _buildEmergencyItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Colors.greenAccent, size: 20),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(color: Colors.white, fontSize: 14),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        // Check for emergency state changes
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _checkEmergencyState(provider);
        });
        return Scaffold(
          appBar: AppBar(
            title: const Text('Live Monitoring'),
            actions: [
              // Connection Status Indicator
              Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: provider.isConnected
                          ? Colors.green
                          : Colors.red.shade700,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          provider.isConnected ? 'LIVE' : 'OFFLINE',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // Demo Button
              Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: ElevatedButton.icon(
                  onPressed: () async {
                    // Trigger demo seizure
                    final apiService = provider.apiService;
                    if (apiService.baseUrl != null) {
                      try {
                        // Call trigger-seizure endpoint
                        final response = await http.get(
                          Uri.parse('${apiService.baseUrl}/trigger-seizure'),
                        );
                        if (response.statusCode == 200) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('🚨 Demo Seizure Triggered!'),
                              backgroundColor: Colors.red,
                              duration: Duration(seconds: 2),
                            ),
                          );
                        }
                      } catch (e) {
                        print('Error triggering demo: $e');
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Error: $e'),
                            backgroundColor: Colors.orange,
                          ),
                        );
                      }
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Not connected to backend'),
                          backgroundColor: Colors.orange,
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.play_arrow, size: 16),
                  label: const Text(
                    'DEMO',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    minimumSize: Size.zero,
                  ),
                ),
              ),
              // Settings Button
              IconButton(
                icon: const Icon(Icons.settings),
                onPressed: () {
                  Navigator.pushNamed(context, '/settings');
                },
              ),
            ],
          ),
          body: Column(
            children: [
              // Alert Banner (shown when seizure detected)
              if (provider.isAlertActive) _buildAlertBanner(provider),

              // Main Content
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    // Refresh connection
                    await Future.delayed(const Duration(seconds: 1));
                  },
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      // Status Card
                      _buildStatusCard(provider),
                      const SizedBox(height: 16),

                      // Sensor Data Cards
                      Row(
                        children: [
                          Expanded(
                            child: SensorCard(
                              title: 'ECG',
                              value: provider.currentData.ecg.toString(),
                              unit: 'BPM',
                              icon: Icons.favorite,
                              color: Colors.red,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: SensorCard(
                              title: 'Confidence',
                              value: provider.currentData.confidencePercent,
                              unit: '',
                              icon: Icons.analytics,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Acceleration Cards
                      Row(
                        children: [
                          Expanded(
                            child: SensorCard(
                              title: 'Accel X',
                              value: provider.currentData.ax.toStringAsFixed(2),
                              unit: 'm/s²',
                              icon: Icons.swap_horiz,
                              color: Colors.orange,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: SensorCard(
                              title: 'Accel Y',
                              value: provider.currentData.ay.toStringAsFixed(2),
                              unit: 'm/s²',
                              icon: Icons.swap_vert,
                              color: Colors.purple,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: SensorCard(
                              title: 'Accel Z',
                              value: provider.currentData.az.toStringAsFixed(2),
                              unit: 'm/s²',
                              icon: Icons.height,
                              color: Colors.teal,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // ECG Chart
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'ECG Waveform',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                height: 150,
                                child: ECGChart(data: provider.ecgChartData),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Acceleration Chart
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Acceleration',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                height: 200,
                                child: AccelerationChart(
                                  axData: provider.axChartData,
                                  ayData: provider.ayChartData,
                                  azData: provider.azChartData,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Disconnect Button
                      OutlinedButton.icon(
                        onPressed: () {
                          _showDisconnectDialog(context, provider);
                        },
                        icon: const Icon(Icons.link_off),
                        label: const Text('Disconnect'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAlertBanner(AppProvider provider) {
    final countdown = provider.alertCountdown;

    return AnimatedBuilder(
      animation: _alertPulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _alertPulseAnimation.value,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.red.shade700, Colors.red.shade500],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.red.withOpacity(0.5),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.white,
                      size: 32,
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      '⚠️ SEIZURE DETECTED ⚠️',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (countdown != null && countdown > 0) ...[
                  Text(
                    'Emergency call in $countdown seconds',
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      provider.stopAlert();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 12,
                      ),
                    ),
                    child: const Text(
                      'I\'M OK - CANCEL ALERT',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
                if (provider.isEmergencyCallActive) ...[
                  const Text(
                    'Calling emergency contact...',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pushNamed(context, '/emergency-call');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.red,
                    ),
                    child: const Text('VIEW CALL'),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusCard(AppProvider provider) {
    final data = provider.currentData;
    final isSeizure = data.isSeizureDetected;

    return Card(
      color: isSeizure ? Colors.red.shade50 : Colors.green.shade50,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Icon(
              isSeizure ? Icons.error_outline : Icons.check_circle_outline,
              size: 64,
              color: isSeizure ? Colors.red : Colors.green,
            ),
            const SizedBox(height: 12),
            Text(
              data.status,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: isSeizure ? Colors.red.shade900 : Colors.green.shade900,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Last updated: ${_formatTimestamp(data.timestamp)}',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTimestamp(String timestamp) {
    try {
      final dt = DateTime.parse(timestamp);
      return '${dt.hour.toString().padLeft(2, '0')}:'
          '${dt.minute.toString().padLeft(2, '0')}:'
          '${dt.second.toString().padLeft(2, '0')}';
    } catch (e) {
      return 'N/A';
    }
  }

  void _showDisconnectDialog(BuildContext context, AppProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Disconnect'),
        content: const Text(
          'Are you sure you want to disconnect from the Raspberry Pi?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              provider.disconnect();
              Navigator.pop(context);
              Navigator.pushReplacementNamed(context, '/connect');
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Disconnect'),
          ),
        ],
      ),
    );
  }
}
