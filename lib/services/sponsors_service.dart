import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/sponsor.dart';
import 'contentful_service.dart';

class SponsorsService extends ChangeNotifier {
  final ContentfulService _contentful = ContentfulService();

  List<Sponsor> _sponsors = [];
  bool _isLoading = false;
  String? _error;
  final Map<String, bool> _preloadedImages = {};

  List<Sponsor> get sponsors => _sponsors;
  bool get isLoading => _isLoading;
  bool get hasError => _error != null;
  String get error => _error ?? '';
  Map<String, bool> get preloadedImages => _preloadedImages;

  SponsorsService() {
    _loadSponsors();
  }

  void markImageAsPreloaded(String imageUrl) =>
      _preloadedImages[imageUrl] = true;

  bool isImagePreloaded(String imageUrl) =>
      _preloadedImages[imageUrl] ?? false;

  Future<void> preloadAllImages(BuildContext context) async {
    for (final sponsor in _sponsors) {
      if (sponsor.imageUrl.startsWith('http') &&
          !isImagePreloaded(sponsor.imageUrl)) {
        try {
          await precacheImage(
            CachedNetworkImageProvider(sponsor.imageUrl,
                cacheKey: sponsor.imageUrl),
            context,
          );
          markImageAsPreloaded(sponsor.imageUrl);
        } catch (_) {}
      }
    }
  }

  Future<void> _loadSponsors() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _contentful.fetchEntries('sponsors');
      final fetched = <_SponsorWithOrdinal>[];

      for (final item in response.items) {
        final sys = item['sys'] as Map<String, dynamic>? ?? {};
        final fields = item['fields'] as Map<String, dynamic>? ?? {};

        final id = sys['id'] as String? ?? '';
        final imageUrl = response.resolveAssetUrl(fields['sponsorImage']);

        if (imageUrl == null || imageUrl.isEmpty) continue;

        final ordinal = (fields['ordinal'] as num?)?.toInt() ?? 0;

        fetched.add(_SponsorWithOrdinal(
          sponsor: Sponsor(
            id: id,
            imageUrl: imageUrl,
            title: fields['name'] as String? ?? '',
            description: '',
            linkUrl: fields['sponsorUrl'] as String?,
          ),
          ordinal: ordinal,
        ));
      }

      // Sort by ordinal so display order is controlled in Contentful
      fetched.sort((a, b) => a.ordinal.compareTo(b.ordinal));
      _sponsors = fetched.map((e) => e.sponsor).toList();

      if (_sponsors.isEmpty) {
        _error = 'No sponsors found in Contentful';
      }

      if (kDebugMode) {
        print('[SponsorsService] Loaded ${_sponsors.length} sponsors from Contentful');
      }
    } catch (e) {
      _error = 'Error loading sponsors: $e';
      if (kDebugMode) {
        print('[SponsorsService] $_error');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshSponsors() => _loadSponsors();
}

// Private helper to carry ordinal through the sort
class _SponsorWithOrdinal {
  final Sponsor sponsor;
  final int ordinal;
  _SponsorWithOrdinal({required this.sponsor, required this.ordinal});
}
