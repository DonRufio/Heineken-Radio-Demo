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
    // Preload images after the first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final sponsorsService = Provider.of<SponsorsService>(context, listen: false);
      sponsorsService.preloadAllImages(context);
    });
  }

  // Launch the sponsor URL when tapped
  Future<void> _launchUrl(String? url) async {
    if (url == null || url.isEmpty) return;
    
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      // Show a snackbar if the URL can't be launched
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not launch $url')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sponsors'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              final sponsorsService = Provider.of<SponsorsService>(context, listen: false);
              sponsorsService.refreshSponsors();
            },
          ),
        ],
      ),
      body: Consumer<SponsorsService>(
        builder: (context, sponsorsService, child) {
          if (sponsorsService.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (sponsorsService.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    'Error loading sponsors',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(sponsorsService.error),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => sponsorsService.refreshSponsors(),
                    child: const Text('Try Again'),
                  ),
                ],
              ),
            );
          }

          if (sponsorsService.sponsors.isEmpty) {
            return const Center(
              child: Text('No sponsors available'),
            );
          }

          return Container(
            color: Colors.black,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    'With thanks to',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16.0),
                    itemCount: sponsorsService.sponsors.length,
                    itemBuilder: (context, index) {
                      final sponsor = sponsorsService.sponsors[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 24.0),
                        child: _buildSponsorCard(context, sponsor),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSponsorCard(BuildContext context, Sponsor sponsor) {
    return Card(
      color: Colors.grey[900],
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _launchUrl(sponsor.linkUrl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Title centered at the top
            if (sponsor.title.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 16.0, bottom: 8.0),
                child: Text(
                  sponsor.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            // Sponsor image with full width like carousel
            AspectRatio(
              aspectRatio: 1080/321, // Exact aspect ratio of the images (1080px x 321px)
              child: Container(
                width: double.infinity, // Full width
                margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: CachedNetworkImage(
                    imageUrl: sponsor.imageUrl,
                    fit: BoxFit.cover, // Cover the space like carousel
                    placeholder: (context, url) => Container(
                      color: Colors.grey[800],
                      child: const Center(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    ),
                    errorWidget: (context, url, error) => const Icon(
                      Icons.business,
                      size: 40,
                      color: Colors.white70,
                    ),
                  ),
                ),
              ),
            ),
            // Bottom padding
            const SizedBox(height: 16.0),
          ],
        ),
      ),
    );
  }
}