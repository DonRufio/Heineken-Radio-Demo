import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/audio_service.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _notificationsEnabled = true;
  bool _highQualityStreaming = true;
  double _volumeLevel = 0.8;
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Audio Settings Section
          _buildSectionHeader('Audio Settings'),
          _buildSliderSetting(
            'Volume',
            'Adjust the playback volume',
            Icons.volume_up,
            _volumeLevel,
            (value) {
              setState(() {
                _volumeLevel = value;
              });
              // TODO: Implement volume control
            },
          ),
          _buildSwitchSetting(
            'High Quality Streaming',
            'Use higher quality audio (uses more data)',
            Icons.high_quality,
            _highQualityStreaming,
            (value) {
              setState(() {
                _highQualityStreaming = value;
              });
              // TODO: Implement quality switching
            },
          ),
          
          const Divider(),
          
          // Notification Settings
          _buildSectionHeader('Notifications'),
          _buildSwitchSetting(
            'Enable Notifications',
            'Get notified about special broadcasts',
            Icons.notifications,
            _notificationsEnabled,
            (value) {
              setState(() {
                _notificationsEnabled = value;
              });
              // TODO: Implement notification toggling
            },
          ),
          
          const Divider(),
          
          // About Section
          _buildSectionHeader('About'),
          ListTile(
            leading: const Icon(Icons.info),
            title: const Text('App Version'),
            subtitle: const Text('1.0.0'),
          ),
          ListTile(
            leading: const Icon(Icons.link),
            title: const Text('Visit Website'),
            subtitle: const Text('www.therockradio.com'),
            onTap: () {
              // TODO: Implement website link
            },
          ),
          ListTile(
            leading: const Icon(Icons.email),
            title: const Text('Contact Us'),
            subtitle: const Text('contact@therockradio.com'),
            onTap: () {
              // TODO: Implement email contact
            },
          ),
          
          const SizedBox(height: 20),
          
          // Reset button
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEB0100),
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              // Show confirmation dialog
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Reset Settings?'),
                  content: const Text('This will reset all settings to their default values.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () {
                        // Reset settings
                        setState(() {
                          _notificationsEnabled = true;
                          _highQualityStreaming = true;
                          _volumeLevel = 0.8;
                        });
                        Navigator.pop(context);
                      },
                      child: const Text('Reset'),
                    ),
                  ],
                ),
              );
            },
            child: const Text('Reset All Settings'),
          ),
        ],
      ),
    );
  }
  
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: const Color(0xFFEB0100),
        ),
      ),
    );
  }
  
  Widget _buildSwitchSetting(String title, String subtitle, IconData icon, bool value, Function(bool) onChanged) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: const Color(0xFFEB0100),
      ),
    );
  }
  
  Widget _buildSliderSetting(String title, String subtitle, IconData icon, double value, Function(double) onChanged) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(subtitle),
          Slider(
            value: value,
            onChanged: onChanged,
            activeColor: const Color(0xFFEB0100),
            inactiveColor: Colors.grey[700],
          ),
        ],
      ),
      isThreeLine: true,
    );
  }
}