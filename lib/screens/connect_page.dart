import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class ConnectPage extends StatelessWidget {
  const ConnectPage({Key? key}) : super(key: key);

  Future<void> _launchUrl(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _launchEmail() async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: 'admin@HKRadioTeam.com',
    );
    await launchUrl(emailLaunchUri);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text(
          'CONNECT',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 2.0,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        color: Colors.black.withValues(alpha: 0.60),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 16),

                // ── Header card ──────────────────────────────────────
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 24),
                  decoration: BoxDecoration(
                    color: const Color(0xFF27824D).withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFF27824D).withValues(alpha: 0.45),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.radio,
                        color: Color(0xFF27824D),
                        size: 52,
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'GET IN TOUCH',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 3.5,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Follow us on social media and stay\nconnected with Heineken Radio',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.65),
                          fontSize: 14,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 36),

                // ── Section label ────────────────────────────────────
                _sectionLabel('FOLLOW US'),
                const SizedBox(height: 12),

                // ── Social tiles ─────────────────────────────────────
                _buildSocialTile(
                  icon: FontAwesomeIcons.facebookF,
                  iconColor: const Color(0xFF1877F2),
                  label: 'Facebook',
                  handle: '/HeinekenIE',
                  accentColor: const Color(0xFF1877F2),
                  onTap: () => _launchUrl('https://www.facebook.com/HeinekenIE/?brand_redir=106792238329048#'),
                ),
                const SizedBox(height: 12),
                _buildSocialTile(
                  icon: FontAwesomeIcons.instagram,
                  iconColor: const Color(0xFFE1306C),
                  label: 'Instagram',
                  handle: '@theheinekencompany',
                  accentColor: const Color(0xFFE1306C),
                  onTap: () => _launchUrl('https://www.instagram.com/theheinekencompany'),
                ),
                const SizedBox(height: 12),
                _buildSocialTile(
                  icon: FontAwesomeIcons.xTwitter,
                  iconColor: Colors.white,
                  label: 'X  (Twitter)',
                  handle: '@HeinekenIE_News',
                  accentColor: Colors.white,
                  onTap: () => _launchUrl('https://x.com/HeinekenIE_News'),
                ),
                const SizedBox(height: 12),
                _buildSocialTile(
                  icon: FontAwesomeIcons.youtube,
                  iconColor: const Color(0xFFFF0000),
                  label: 'YouTube',
                  handle: 'Heineken Playlist',
                  accentColor: const Color(0xFFFF0000),
                  onTap: () => _launchUrl('https://www.youtube.com/playlist?list=UUoiapnTMUfKYwLXcrrC3iPA'),
                ),

                const SizedBox(height: 36),

                // ── Divider ──────────────────────────────────────────
                Row(
                  children: [
                    Expanded(
                      child: Divider(
                        color: Colors.white.withValues(alpha: 0.18),
                        thickness: 1,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'OR',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.35),
                          fontSize: 12,
                          letterSpacing: 2.0,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Divider(
                        color: Colors.white.withValues(alpha: 0.18),
                        thickness: 1,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 36),

                // ── Contact label ────────────────────────────────────
                _sectionLabel('CONTACT US'),
                const SizedBox(height: 12),

                // ── Email CTA card ───────────────────────────────────
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: _launchEmail,
                    borderRadius: BorderRadius.circular(20),
                    child: Ink(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFFEB0100).withValues(alpha: 0.85),
                            const Color(0xFFEB0100).withValues(alpha: 0.45),
                          ],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFFEB0100).withValues(alpha: 0.55),
                          width: 1,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 22,
                        ),
                        child: Row(
                          children: [
                            // Icon circle
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.15),
                                shape: BoxShape.circle,
                              ),
                              child: const Center(
                                child: FaIcon(
                                  FontAwesomeIcons.envelope,
                                  color: Colors.white,
                                  size: 22,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            // Text
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Send Us an Email',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'admin@HKRadioTeam.com',
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.78),
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              color: Colors.white.withValues(alpha: 0.75),
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 48),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  Widget _sectionLabel(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.45),
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 2.5,
        ),
      ),
    );
  }

  Widget _buildSocialTile({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String handle,
    required Color accentColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.40),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.06),
                width: 1,
              ),
            ),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  // Coloured left accent strip
                  Container(width: 4, color: accentColor),
                  // Content
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 16),
                      child: Row(
                        children: [
                          // Icon circle
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: accentColor.withValues(alpha: 0.14),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: FaIcon(
                                icon,
                                color: iconColor,
                                size: 20,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          // Labels
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  label,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  handle,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.48),
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Arrow
                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            color: Colors.white.withValues(alpha: 0.35),
                            size: 14,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
