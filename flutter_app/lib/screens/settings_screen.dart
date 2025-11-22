import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';

/// Settings Screen
/// Allows user to customize alert behavior and emergency contacts
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _doctorNameController;
  late TextEditingController _doctorNumberController;
  late TextEditingController _alertTimeoutController;

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<AppProvider>(context, listen: false);
    _doctorNameController = TextEditingController(
      text: provider.emergencyDoctorName,
    );
    _doctorNumberController = TextEditingController(
      text: provider.emergencyDoctorNumber,
    );
    _alertTimeoutController = TextEditingController(
      text: provider.alertTimeoutSeconds.toString(),
    );
  }

  @override
  void dispose() {
    _doctorNameController.dispose();
    _doctorNumberController.dispose();
    _alertTimeoutController.dispose();
    super.dispose();
  }

  Future<void> _pickCustomRingtone() async {
    // Show dialog with ringtone options instead of file picker
    final provider = Provider.of<AppProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Ringtone'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Default Alarm'),
              leading: const Icon(Icons.music_note),
              onTap: () async {
                await provider.updateSettings(customRingtone: 'default');
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Default ringtone selected')),
                  );
                }
              },
            ),
            ListTile(
              title: const Text('Alert Sound 1'),
              leading: const Icon(Icons.notifications_active),
              onTap: () async {
                await provider.updateSettings(customRingtone: 'alert1');
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Alert sound 1 selected')),
                  );
                }
              },
            ),
            ListTile(
              title: const Text('Alert Sound 2'),
              leading: const Icon(Icons.volume_up),
              onTap: () async {
                await provider.updateSettings(customRingtone: 'alert2');
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Alert sound 2 selected')),
                  );
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveSettings() async {
    final provider = Provider.of<AppProvider>(context, listen: false);

    // Validate timeout
    final timeout = int.tryParse(_alertTimeoutController.text);
    if (timeout == null || timeout < 5 || timeout > 60) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Alert timeout must be between 5 and 60 seconds'),
        ),
      );
      return;
    }

    await provider.updateSettings(
      emergencyDoctorName: _doctorNameController.text,
      emergencyDoctorNumber: _doctorNumberController.text,
      alertTimeoutSeconds: timeout,
    );

    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Settings saved!')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveSettings,
            tooltip: 'Save Settings',
          ),
        ],
      ),
      body: Consumer<AppProvider>(
        builder: (context, provider, child) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Alert Settings Section
              _buildSectionHeader('Alert Settings', Icons.notifications_active),
              const SizedBox(height: 16),

              // Vibration Toggle
              Card(
                child: SwitchListTile(
                  title: const Text('Vibration'),
                  subtitle: const Text('Vibrate phone during seizure alert'),
                  value: provider.vibrationEnabled,
                  onChanged: (value) {
                    provider.updateSettings(vibrationEnabled: value);
                  },
                  secondary: const Icon(Icons.vibration),
                ),
              ),
              const SizedBox(height: 12),

              // Sound Toggle
              Card(
                child: SwitchListTile(
                  title: const Text('Sound Alert'),
                  subtitle: const Text('Play alarm sound during seizure alert'),
                  value: provider.soundEnabled,
                  onChanged: (value) {
                    provider.updateSettings(soundEnabled: value);
                  },
                  secondary: const Icon(Icons.volume_up),
                ),
              ),
              const SizedBox(height: 12),

              // Flashlight Toggle
              Card(
                child: SwitchListTile(
                  title: const Text('Flashlight'),
                  subtitle: const Text(
                    'Flash phone light during seizure alert',
                  ),
                  value: provider.flashlightEnabled,
                  onChanged: (value) {
                    provider.updateSettings(flashlightEnabled: value);
                  },
                  secondary: const Icon(Icons.flashlight_on),
                ),
              ),
              const SizedBox(height: 12),

              // Custom Ringtone
              Card(
                child: ListTile(
                  title: const Text('Alert Ringtone'),
                  subtitle: Text(
                    provider.customRingtone == 'default'
                        ? 'Default alarm sound'
                        : 'Alert sound ${provider.customRingtone.replaceAll('alert', '')}',
                  ),
                  leading: const Icon(Icons.music_note),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: _pickCustomRingtone,
                ),
              ),
              const SizedBox(height: 12),

              // Alert Timeout
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.timer),
                          const SizedBox(width: 12),
                          const Text(
                            'Alert Timeout',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Time before emergency call is initiated',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _alertTimeoutController,
                        decoration: const InputDecoration(
                          labelText: 'Timeout (seconds)',
                          suffixText: 'sec',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Emergency Contact Section
              _buildSectionHeader('Emergency Contact', Icons.phone),
              const SizedBox(height: 16),

              // Doctor Name
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: TextField(
                    controller: _doctorNameController,
                    decoration: const InputDecoration(
                      labelText: 'Doctor Name',
                      prefixIcon: Icon(Icons.person),
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Doctor Phone Number
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: TextField(
                    controller: _doctorNumberController,
                    decoration: const InputDecoration(
                      labelText: 'Phone Number',
                      prefixIcon: Icon(Icons.phone),
                      border: OutlineInputBorder(),
                      hintText: '+1-555-DOCTOR',
                    ),
                    keyboardType: TextInputType.phone,
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // App Information Section
              _buildSectionHeader('App Information', Icons.info),
              const SizedBox(height: 16),

              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.apps),
                      title: const Text('Version'),
                      trailing: const Text('1.0.0'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.description),
                      title: const Text('About'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () => _showAboutDialog(),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.help_outline),
                      title: const Text('Help & Support'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () => _showHelpDialog(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Test Alert Button
              ElevatedButton.icon(
                onPressed: () => _testAlert(provider),
                icon: const Icon(Icons.play_arrow),
                label: const Text('Test Alert System'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
              const SizedBox(height: 32),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Colors.red.shade700),
        const SizedBox(width: 12),
        Text(
          title,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.red.shade700,
          ),
        ),
      ],
    );
  }

  void _testAlert(AppProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Test Alert'),
        content: const Text(
          'This will trigger a test alert with all enabled features (vibration, sound, flashlight).\n\n'
          'The alert will stop after 5 seconds.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Implement test alert logic here
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Test alert triggered!'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            child: const Text('Start Test'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('About Seizure Detection SOS'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Seizure Detection SOS',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text('Version 1.0.0'),
              SizedBox(height: 16),
              Text(
                'An intelligent emergency response system that uses machine learning '
                'to detect seizures in real-time through ECG and accelerometer sensors.',
              ),
              SizedBox(height: 16),
              Text('Features:', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text('• Real-time seizure detection'),
              Text('• Multi-sensor monitoring (ECG + Accelerometer)'),
              Text('• Automatic emergency alerts'),
              Text('• AI-powered doctor communication'),
              Text('• Customizable alert settings'),
              SizedBox(height: 16),
              Text(
                '© 2024 Seizure Detection Team',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Help & Support'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'How to Use:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12),
              Text('1. Connect to Raspberry Pi via WiFi hotspot'),
              SizedBox(height: 8),
              Text('2. Start monitoring from the dashboard'),
              SizedBox(height: 8),
              Text('3. The app will alert you if a seizure is detected'),
              SizedBox(height: 8),
              Text('4. Cancel the alert if it\'s a false alarm'),
              SizedBox(height: 8),
              Text('5. If not cancelled, an emergency call will be initiated'),
              SizedBox(height: 16),
              Text(
                'Troubleshooting:',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12),
              Text('• Ensure Raspberry Pi is powered on'),
              Text('• Check WiFi hotspot connection'),
              Text('• Verify correct IP address'),
              Text('• Restart the detection server if needed'),
              SizedBox(height: 16),
              Text(
                'For technical support, contact:\nsupport@seizuredetection.com',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
