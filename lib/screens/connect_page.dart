import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ConnectPage extends StatelessWidget {
  const ConnectPage({Key? key}) : super(key: key);

  Future<void> _launchUrl(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url)) {
      throw Exception('Could not launch $urlString');
    }
  }

  Future<void> _launchEmail() async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: 'TheRock@gmail.com',
    );
    if (!await launchUrl(emailLaunchUri)) {
      throw Exception('Could not launch email');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Connect'),
        centerTitle: true,
      ),
      body: Center(
        child: GridView.count(
          crossAxisCount: 2,
          padding: const EdgeInsets.all(24.0),
          mainAxisSpacing: 24.0,
          crossAxisSpacing: 24.0,
          shrinkWrap: true,
          children: [
            // Facebook
            _buildSocialButton(
              icon: Icons.facebook,
              label: 'Facebook',
              color: Colors.blue,
              onTap: () => _launchUrl('https://facebook.com/TheRock'),
            ),
            // Instagram
            _buildSocialButton(
              icon: Icons.camera_alt,
              label: 'Instagram',
              color: Colors.pink,
              onTap: () => _launchUrl('https://instagram.com/TheRock'),
            ),
            // Twitter
            _buildSocialButton(
              icon: Icons.flutter_dash,
              label: 'Twitter',
              color: Colors.lightBlue,
              onTap: () => _launchUrl('https://twitter.com/TheRock'),
            ),
            // Email
            _buildSocialButton(
              icon: Icons.email,
              label: 'Email',
              color: const Color(0xFFEB0100),
              onTap: _launchEmail,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSocialButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 48,
              color: color,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}