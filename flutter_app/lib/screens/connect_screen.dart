import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import '../providers/app_provider.dart';

class ConnectScreen extends StatefulWidget {
  const ConnectScreen({super.key});

  @override
  State<ConnectScreen> createState() => _ConnectScreenState();
}

class _ConnectScreenState extends State<ConnectScreen>
    with TickerProviderStateMixin {
  final TextEditingController _ipController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late AnimationController _pulseController;
  late AnimationController _scanController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _scanAnimation;

  bool _isConnecting = false;
  bool _isScanning = false;
  String? _errorMessage;
  String? _discoveredIP;
  String _connectionStatus = 'Disconnected';

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _ipController.text = '10.20.151.28'; // Default IP
    // Auto-discovery removed - user can manually trigger scan
  }

  void _setupAnimations() {
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _scanController = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );

    _pulseAnimation = Tween<double>(
      begin: 0.8,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    _scanAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _scanController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _scanController.dispose();
    _ipController.dispose();
    super.dispose();
  }

  void _startManualScan() async {
    setState(() {
      _isScanning = true;
      _errorMessage = null;
      _connectionStatus = 'Searching for device...';
    });

    _scanController.repeat();

    try {
      final provider = Provider.of<AppProvider>(context, listen: false);
      final discoveredIP = await provider.apiService.autoDiscover();

      if (mounted) {
        setState(() {
          _isScanning = false;
          _scanController.stop();

          if (discoveredIP != null) {
            _discoveredIP = discoveredIP;
            _ipController.text = discoveredIP;
            _connectionStatus = 'Device found at $discoveredIP';
            _errorMessage = null;

            // Auto-connect with a small delay for better UX
            Future.delayed(const Duration(milliseconds: 800), () {
              if (mounted) _handleConnect();
            });
          } else {
            _connectionStatus = 'No device found - Enter IP manually';
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isScanning = false;
          _scanController.stop();
          _connectionStatus = 'Search failed - Enter IP manually';
          _errorMessage = e.toString();
        });
      }
    }
  }

  void _handleConnect() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isConnecting = true;
      _errorMessage = null;
      _connectionStatus = 'Connecting to ${_ipController.text}...';
    });

    try {
      final provider = Provider.of<AppProvider>(context, listen: false);
      final success = await provider.connect(_ipController.text.trim());

      if (mounted) {
        if (success) {
          setState(() {
            _connectionStatus = 'Connected successfully!';
          });

          // Haptic feedback
          HapticFeedback.lightImpact();

          // Navigate to dashboard
          Navigator.of(context).pushReplacementNamed('/dashboard');
        } else {
          setState(() {
            _isConnecting = false;
            _errorMessage = 'Failed to connect to device';
            _connectionStatus = 'Connection failed';
          });

          HapticFeedback.mediumImpact();
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isConnecting = false;
          _errorMessage = e.toString();
          _connectionStatus = 'Connection error';
        });

        HapticFeedback.mediumImpact();
      }
    }
  }

  void _handleManualEntry() {
    setState(() {
      _isScanning = false;
      _scanController.stop();
      _connectionStatus = 'Enter device IP address';
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              theme.primaryColor,
              theme.primaryColor.withOpacity(0.8),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  // Header section
                  _buildHeader(theme),

                  SizedBox(height: size.height * 0.1),

                  // Main connection card
                  _buildConnectionCard(theme, size),

                  SizedBox(height: size.height * 0.1),

                  // Footer section
                  _buildFooter(theme),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Column(
      children: [
        const SizedBox(height: 20),
        Text(
          'Seizure Guardian',
          style: theme.textTheme.headlineMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Connect to your monitoring device',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: Colors.white.withOpacity(0.9),
          ),
        ),
      ],
    );
  }

  Widget _buildConnectionCard(ThemeData theme, Size size) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Connection status indicator
            _buildStatusIndicator(theme),

            const SizedBox(height: 24),

            // Status text
            Text(
              _connectionStatus,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),

            if (_errorMessage != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.red.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      FontAwesomeIcons.triangleExclamation,
                      color: Colors.red,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 32),

            // IP input form
            Form(
              key: _formKey,
              child: TextFormField(
                controller: _ipController,
                enabled: !_isConnecting,
                keyboardType: TextInputType.url,
                decoration: InputDecoration(
                  labelText: 'Device IP Address',
                  hintText: '192.168.43.100',
                  prefixIcon: const Icon(FontAwesomeIcons.wifi),
                  suffixIcon: _discoveredIP != null
                      ? const Icon(
                          FontAwesomeIcons.magnifyingGlass,
                          color: Colors.green,
                          size: 16,
                        )
                      : null,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter an IP address';
                  }

                  // Basic IP validation
                  final ipRegex = RegExp(
                    r'^(\d{1,3}\.){3}\d{1,3}$',
                  );

                  if (!ipRegex.hasMatch(value.trim())) {
                    return 'Please enter a valid IP address';
                  }

                  return null;
                },
              ),
            ),

            const SizedBox(height: 24),

            // Action buttons
            _buildActionButtons(theme),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusIndicator(ThemeData theme) {
    if (_isConnecting) {
      return const SpinKitRing(
        color: Colors.blue,
        size: 60.0,
      );
    }

    if (_isScanning) {
      return AnimatedBuilder(
        animation: _scanAnimation,
        builder: (context, child) {
          return Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.blue.withOpacity(0.3),
                width: 2,
              ),
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: CircularProgressIndicator(
                    value: _scanAnimation.value,
                    strokeWidth: 3,
                    color: Colors.blue,
                  ),
                ),
                const Center(
                  child: Icon(
                    FontAwesomeIcons.magnifyingGlass,
                    color: Colors.blue,
                    size: 24,
                  ),
                ),
              ],
            ),
          );
        },
      );
    }

    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _pulseAnimation.value,
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _discoveredIP != null
                  ? Colors.green.withOpacity(0.1)
                  : Colors.grey.withOpacity(0.1),
              border: Border.all(
                color: _discoveredIP != null ? Colors.green : Colors.grey,
                width: 2,
              ),
            ),
            child: Icon(
              _discoveredIP != null
                  ? FontAwesomeIcons.check
                  : FontAwesomeIcons.wifi,
              color: _discoveredIP != null ? Colors.green : Colors.grey,
              size: 28,
            ),
          ),
        );
      },
    );
  }

  Widget _buildActionButtons(ThemeData theme) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _isConnecting || _isScanning ? null : _handleConnect,
            child: _isConnecting
                ? const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(width: 12),
                      Text('Connecting...'),
                    ],
                  )
                : const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(FontAwesomeIcons.link),
                      SizedBox(width: 12),
                      Text('Connect to Device'),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed:
                    _isConnecting || _isScanning ? null : _startManualScan,
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(FontAwesomeIcons.magnifyingGlass, size: 16),
                    SizedBox(width: 8),
                    Text('Auto-Scan'),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton(
                onPressed:
                    _isConnecting || _isScanning ? null : _handleManualEntry,
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(FontAwesomeIcons.keyboard, size: 16),
                    SizedBox(width: 8),
                    Text('Manual'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFooter(ThemeData theme) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  const Icon(
                    FontAwesomeIcons.lightbulb,
                    color: Colors.white70,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Quick Setup Tips',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '• Make sure your device and phone are on the same WiFi network\n'
                '• Common IP addresses: 192.168.1.x or 192.168.43.x\n'
                '• Use Auto-Scan to automatically find your device',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.white70,
                  height: 1.4,
                ),
                softWrap: true,
                overflow: TextOverflow.visible,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Professional Health Monitoring • Version 2.0.0',
          style: theme.textTheme.bodySmall?.copyWith(
            color: Colors.white60,
          ),
          textAlign: TextAlign.center,
          softWrap: true,
          overflow: TextOverflow.ellipsis,
          maxLines: 2,
        ),
      ],
    );
  }
}
