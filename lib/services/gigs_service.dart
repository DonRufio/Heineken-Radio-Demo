import 'package:flutter/foundation.dart';
import '../models/gig.dart';
import 'contentful_service.dart';

class GigsService extends ChangeNotifier {
  final ContentfulService _contentful = ContentfulService();

  bool _isLoading = false;
  String? _error;
  List<Gig> _gigs = [];

  bool get isLoading => _isLoading;
  bool get hasError => _error != null;
  String get error => _error ?? '';
  List<Gig> get gigs => _gigs;

  GigsService() {
    loadGigs();
  }

  Future<void> loadGigs() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _contentful.fetchEntries('events');
      final fetched = <Gig>[];

      for (final item in response.items) {
        final sys = item['sys'] as Map<String, dynamic>? ?? {};
        final fields = item['fields'] as Map<String, dynamic>? ?? {};

        final id = sys['id'] as String? ?? '';
        final imageUrl = response.resolveAssetUrl(fields['eventImage']);

        if (imageUrl == null || imageUrl.isEmpty) continue;

        // ticketPrice comes from Contentful as a Number (double/int)
        final rawPrice = fields['ticketPrice'];
        final String ticketPrice = rawPrice != null
            ? '€${(rawPrice as num).toStringAsFixed(2)}'
            : '';

        fetched.add(Gig(
          id: id,
          title: fields['eventTitle'] as String? ?? '',
          venue: fields['eventVenue'] as String? ?? '',
          date: fields['eventDate'] as String? ?? '',
          imageUrl: imageUrl,
          description: fields['eventDescription'] as String? ?? '',
          support: fields['eventSupport'] as String? ?? '',
          ticketPrice: ticketPrice,
          ticketUrl: fields['linkToBuy'] as String? ?? 'https://www.ticketmaster.ie',
        ));
      }

      // Sort ascending by date
      fetched.sort((a, b) => a.date.compareTo(b.date));

      _gigs = fetched;
      if (_gigs.isEmpty) {
        _error = 'No events found in Contentful';
      }

      if (kDebugMode) {
        print('[GigsService] Loaded ${_gigs.length} events from Contentful');
      }
    } catch (e) {
      _error = 'Error loading events: $e';
      if (kDebugMode) {
        print('[GigsService] $_error');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Gig? getGigById(String id) {
    try {
      return _gigs.firstWhere((gig) => gig.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> refreshGigs() => loadGigs();
}
