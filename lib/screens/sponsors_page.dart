import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/sponsors_service.dart';
import '../models/sponsor.dart';

class SponsorsPage extends StatefulWidget {
  const SponsorsPage({Key? key}) : super(key: key);

  @override
  State<SponsorsPage> createState() => _SponsorsPageState();
}

class _SponsorsPageState extends State<SponsorsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final sponsorsService =
          Provider.of<SponsorsService>(context, listen: false);
      sponsorsService.preloadAllImages(context);
    });
  }

  Future<void> _launchUrl(String? url) async {
    if (url == null || url.isEmpty) return;
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not launch $url')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text(
          'SPONSORS',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 2.0,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              final sponsorsService =
                  Provider.of<SponsorsService>(context, listen: false);
              sponsorsService.refreshSponsors();
            },
          ),
        ],
      ),
      body: Container(
        color: Colors.black.withValues(alpha: 0.60),
        child: Consumer<SponsorsService>(
          builder: (context, sponsorsService, child) {
            if (sponsorsService.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (sponsorsService.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline,
                          size: 48, color: Color(0xFFEB0100)),
                      const SizedBox(height: 16),
                      Text(
                        'Error loading sponsors',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        sponsorsService.error,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.6)),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: () => sponsorsService.refreshSponsors(),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Try Again'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF27824D),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (sponsorsService.sponsors.isEmpty) {
              return Center(
                child: Text(
                  'No sponsors available',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
                ),
              );
            }

            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                    horizontal: 24.0, vertical: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 16),

                    // ── Header card ──────────────────────────────────────
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          vertical: 28, horizontal: 24),
                      decoration: BoxDecoration(
                        color: const Color(0xFF27824D).withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color:
                              const Color(0xFF27824D).withValues(alpha: 0.45),
                          width: 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.handshake_outlined,
                            color: Color(0xFF27824D),
                            size: 52,
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'OUR SPONSORS',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 3.5,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'With thanks to our amazing partners\nwho make Heineken Radio possible',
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
                    _sectionLabel('WITH THANKS TO'),
                    const SizedBox(height: 12),

                    // ── Sponsor cards ────────────────────────────────────
                    ...sponsorsService.sponsors
                        .map((s) => Padding(
                              padding: const EdgeInsets.only(bottom: 16.0),
                              child: _buildSponsorCard(s),
                            ))
                        .toList(),

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            );
          },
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

  Widget _buildSponsorCard(Sponsor sponsor) {
    final hasLink = sponsor.linkUrl != null && sponsor.linkUrl!.isNotEmpty;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: hasLink ? () => _launchUrl(sponsor.linkUrl) : null,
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Green top accent strip
                Container(height: 3, color: const Color(0xFF27824D)),

                // Sponsor banner image
                AspectRatio(
                  aspectRatio: 1080 / 321,
                  child: CachedNetworkImage(
                    imageUrl: sponsor.imageUrl,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      color: Colors.grey[850],
                      child: const Center(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: Colors.grey[850],
                      child: const Center(
                        child: Icon(Icons.business,
                            size: 40, color: Colors.white38),
                      ),
                    ),
                  ),
                ),

                // Info row
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (sponsor.title.isNotEmpty)
                              Text(
                                sponsor.title,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            if (sponsor.description.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                sponsor.description,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.55),
                                  fontSize: 13,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (hasLink) ...[
                        const SizedBox(width: 12),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: const Color(0xFF27824D).withValues(alpha: 0.8),
                          size: 14,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
