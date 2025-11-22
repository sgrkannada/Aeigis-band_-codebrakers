import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';

/// Emergency Call Screen
/// Simulates a realistic phone call to emergency contact with AI conversation
class EmergencyCallScreen extends StatefulWidget {
  const EmergencyCallScreen({super.key});

  @override
  State<EmergencyCallScreen> createState() => _EmergencyCallScreenState();
}

class _EmergencyCallScreenState extends State<EmergencyCallScreen>
    with TickerProviderStateMixin {
  int _callDuration = 0;
  Timer? _callTimer;
  int _conversationIndex = 0;
  Timer? _conversationTimer;
  bool _isCallConnected = false;
  bool _isCallEnded = false;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  final List<ConversationLine> _conversation = [
    ConversationLine(
      speaker: 'AI Assistant',
      text:
          'Hello, this is an emergency call regarding a patient seizure detection.',
      delay: 2,
    ),
    ConversationLine(
      speaker: 'Doctor',
      text: 'Yes, I\'m listening. What\'s the patient\'s status?',
      delay: 3,
    ),
    ConversationLine(
      speaker: 'AI Assistant',
      text:
          'The patient\'s monitoring system detected abnormal seizure activity approximately 10 seconds ago.',
      delay: 4,
    ),
    ConversationLine(
      speaker: 'AI Assistant',
      text:
          'Current vital signs: Elevated heart rate and irregular movement patterns detected.',
      delay: 3,
    ),
    ConversationLine(
      speaker: 'Doctor',
      text: 'Is the patient conscious? Are they able to respond?',
      delay: 3,
    ),
    ConversationLine(
      speaker: 'AI Assistant',
      text:
          'The patient did not respond to the alert cancellation prompt within the timeout period.',
      delay: 4,
    ),
    ConversationLine(
      speaker: 'Doctor',
      text:
          'Understood. I\'m dispatching emergency medical services to the patient\'s location immediately.',
      delay: 4,
    ),
    ConversationLine(
      speaker: 'AI Assistant',
      text:
          'Thank you, Doctor. Patient location data has been transmitted. EMS is on the way.',
      delay: 3,
    ),
    ConversationLine(
      speaker: 'Doctor',
      text: 'Keep monitoring the patient. I\'ll arrive as soon as possible.',
      delay: 3,
    ),
    ConversationLine(
      speaker: 'AI Assistant',
      text:
          'Understood. Continuous monitoring active. Emergency services notified.',
      delay: 2,
    ),
  ];

  @override
  void initState() {
    super.initState();

    // Pulse animation for call indicator
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.9, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Simulate realistic call connecting with stages
    print('📞 Emergency call initiated...');

    // Stage 1: Dialing (1 second)
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        print('📞 Dialing...');
      }
    });

    // Stage 2: Ringing (2 seconds)
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        print('📞 Ringing...');
      }
    });

    // Stage 3: Call connected (after 3 seconds total)
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _isCallConnected = true;
        });
        print('📞 Call connected! Doctor picked up.');
        _startCallTimer();
        _startConversation();
      }
    });
  }

  void _startCallTimer() {
    _callTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _callDuration++;
        });
      }
    });
  }

  void _startConversation() {
    _playNextConversationLine();
  }

  void _playNextConversationLine() {
    if (_conversationIndex >= _conversation.length) {
      // Conversation ended
      Future.delayed(const Duration(seconds: 2), () {
        _endCall();
      });
      return;
    }

    final line = _conversation[_conversationIndex];
    _conversationTimer = Timer(Duration(seconds: line.delay), () {
      if (mounted) {
        setState(() {
          _conversationIndex++;
        });
        _playNextConversationLine();
      }
    });
  }

  void _endCall() {
    if (mounted) {
      setState(() {
        _isCallEnded = true;
      });

      _callTimer?.cancel();
      _conversationTimer?.cancel();
      _pulseController.stop();

      // Navigate back after showing call ended screen
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          final provider = Provider.of<AppProvider>(context, listen: false);
          provider.cancelEmergencyCall();
          Navigator.pop(context);
        }
      });
    }
  }

  @override
  void dispose() {
    _callTimer?.cancel();
    _conversationTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // Prevent back navigation during active call
        if (!_isCallEnded) {
          _showEndCallDialog();
          return false;
        }
        return true;
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: _isCallEnded ? _buildCallEndedScreen() : _buildCallScreen(),
        ),
      ),
    );
  }

  Widget _buildCallScreen() {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.grey.shade900,
                Colors.black,
              ],
            ),
          ),
          child: Column(
            children: [
              // Top Section - Call Info
              Expanded(
                flex: 2,
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.red.shade900, Colors.red.shade700],
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Status
                      Text(
                        _isCallConnected ? 'Connected' : 'Calling...',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Profile Picture
                      AnimatedBuilder(
                        animation: _pulseAnimation,
                        builder: (context, child) {
                          return Transform.scale(
                            scale:
                                _isCallConnected ? 1.0 : _pulseAnimation.value,
                            child: Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white,
                                border:
                                    Border.all(color: Colors.white, width: 4),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.3),
                                    blurRadius: 20,
                                    spreadRadius: 5,
                                  ),
                                ],
                              ),
                              child: Icon(
                                Icons.person,
                                size: 60,
                                color: Colors.red.shade700,
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 24),

                      // Contact Name
                      Text(
                        provider.emergencyDoctorName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Phone Number
                      Text(
                        provider.emergencyDoctorNumber,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Call Duration
                      if (_isCallConnected)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _formatDuration(_callDuration),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // Middle Section - Conversation
              Expanded(
                flex: 3,
                child: Container(
                  color: Colors.grey.shade900,
                  child: Column(
                    children: [
                      // Conversation Header
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        color: Colors.grey.shade800,
                        child: const Row(
                          children: [
                            Icon(
                              Icons.record_voice_over,
                              color: Colors.white,
                              size: 20,
                            ),
                            SizedBox(width: 12),
                            Text(
                              'AI Assistant Active',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Spacer(),
                            Icon(Icons.mic, color: Colors.green, size: 20),
                          ],
                        ),
                      ),

                      // Conversation List
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _conversationIndex,
                          itemBuilder: (context, index) {
                            final line = _conversation[index];
                            final isAI = line.speaker == 'AI Assistant';

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (!isAI) const Spacer(),
                                  Flexible(
                                    flex: 3,
                                    child: Column(
                                      crossAxisAlignment: isAI
                                          ? CrossAxisAlignment.start
                                          : CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          line.speaker,
                                          style: TextStyle(
                                            color: isAI
                                                ? Colors.blue.shade300
                                                : Colors.green.shade300,
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: isAI
                                                ? Colors.blue.shade900
                                                : Colors.green.shade900,
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          child: Text(
                                            line.text,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (isAI) const Spacer(),
                                ],
                              ),
                            );
                          },
                        ),
                      ),

                      // Typing indicator
                      if (_conversationIndex < _conversation.length)
                        Container(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade800,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _buildDot(),
                                    const SizedBox(width: 4),
                                    _buildDot(),
                                    const SizedBox(width: 4),
                                    _buildDot(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // Bottom Section - Call Controls
              Container(
                padding: const EdgeInsets.symmetric(vertical: 32),
                color: Colors.black,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildCallButton(
                      icon: Icons.mic_off,
                      label: 'Mute',
                      color: Colors.grey.shade700,
                      onPressed: () {},
                    ),
                    _buildCallButton(
                      icon: Icons.volume_up,
                      label: 'Speaker',
                      color: Colors.grey.shade700,
                      onPressed: () {},
                    ),
                    _buildCallButton(
                      icon: Icons.call_end,
                      label: 'End',
                      color: Colors.red.shade600,
                      size: 70,
                      iconSize: 36,
                      onPressed: _showEndCallDialog,
                    ),
                    _buildCallButton(
                      icon: Icons.dialpad,
                      label: 'Keypad',
                      color: Colors.grey.shade700,
                      onPressed: () {},
                    ),
                    _buildCallButton(
                      icon: Icons.person_add,
                      label: 'Add',
                      color: Colors.grey.shade700,
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCallEndedScreen() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.call_end, size: 80, color: Colors.red.shade400),
          const SizedBox(height: 24),
          const Text(
            'Call Ended',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _formatDuration(_callDuration),
            style: const TextStyle(color: Colors.white70, fontSize: 18),
          ),
          const SizedBox(height: 32),
          const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          ),
          const SizedBox(height: 16),
          const Text(
            'Emergency services notified',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildCallButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
    double size = 60,
    double iconSize = 28,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(size / 2),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: Icon(icon, color: Colors.white, size: iconSize),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildDot() {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 600),
      builder: (context, value, child) {
        return Opacity(
          opacity: (value * 2) % 1.0,
          child: Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
        );
      },
      onEnd: () {
        if (mounted) setState(() {});
      },
    );
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  void _showEndCallDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey.shade900,
        title: const Text(
          'End Emergency Call?',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Are you sure you want to end this emergency call?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _endCall();
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('End Call'),
          ),
        ],
      ),
    );
  }
}

/// Conversation Line Model
class ConversationLine {
  final String speaker;
  final String text;
  final int delay; // seconds before showing this line

  ConversationLine({
    required this.speaker,
    required this.text,
    required this.delay,
  });
}
