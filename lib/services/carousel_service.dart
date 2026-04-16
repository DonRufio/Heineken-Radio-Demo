import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'contentful_service.dart';

class CarouselItem {
  final String id;
  final String imageUrl;
  final String title;
  final String? linkUrl;

  CarouselItem({
    required this.id,
    required this.imageUrl,
    required this.title,
    this.linkUrl,
  });
}

class CarouselService extends ChangeNotifier {
  final ContentfulService _contentful = ContentfulService();

  List<CarouselItem> _items = [];
  bool _isLoading = false;
  String? _error;

  // Fallback items used when Contentful is unreachable
  final List<CarouselItem> _fallbackItems = [
    CarouselItem(
      id: '1',
      imageUrl: 'assets/images/bg1.jpg',
      title: 'Heineken Radio',
    ),
    CarouselItem(
      id: '2',
      imageUrl: 'assets/images/bg2.jpg',
      title: 'Listen Live',
    ),
  ];

  final Map<String, bool> _preloadedImages = {};

  CarouselService() {
    _loadBanners();
  }

  List<CarouselItem> get items => _items.isNotEmpty ? _items : _fallbackItems;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void markImageAsPreloaded(String imageUrl) =>
      _preloadedImages[imageUrl] = true;

  bool isImagePreloaded(String imageUrl) =>
      _preloadedImages[imageUrl] ?? false;

  Future<void> preloadAllImages(BuildContext context) async {
    for (final item in items) {
      if (item.imageUrl.startsWith('http') && !isImagePreloaded(item.imageUrl)) {
        try {
          await precacheImage(
            CachedNetworkImageProvider(item.imageUrl, cacheKey: item.imageUrl),
            context,
          );
          markImageAsPreloaded(item.imageUrl);
        } catch (_) {}
      }
    }
  }

  Future<void> _loadBanners() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _contentful.fetchEntries('banners');
      final fetched = <CarouselItem>[];

      for (final item in response.items) {
        final sys = item['sys'] as Map<String, dynamic>? ?? {};
        final fields = item['fields'] as Map<String, dynamic>? ?? {};

        final id = sys['id'] as String? ?? '';
        final name = fields['name'] as String? ?? '';
        final bannerUrl = fields['bannerUrl'] as String?;
        final imageUrl = response.resolveAssetUrl(fields['bannerImage']);

        if (imageUrl != null && imageUrl.isNotEmpty) {
          fetched.add(CarouselItem(
            id: id,
            imageUrl: imageUrl,
            title: name,
            linkUrl: bannerUrl,
          ));
        }
      }

      if (fetched.isEmpty) {
        _error = 'No banners found in Contentful';
        _items = _fallbackItems;
      } else {
        _items = fetched;
      }

      if (kDebugMode) {
        print('[CarouselService] Loaded ${_items.length} banners from Contentful');
      }
    } catch (e) {
      _error = 'Error loading banners: $e';
      _items = _fallbackItems;
      if (kDebugMode) {
        print('[CarouselService] $_error');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshCarouselItems() => _loadBanners();
}
