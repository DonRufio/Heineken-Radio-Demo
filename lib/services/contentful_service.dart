import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Contentful Content Delivery API client.
///
/// Shared by all feature services (banners, gigs, sponsors, etc.).
/// Fetches entries for a given content type and resolves linked assets.
class ContentfulService {
  static const String _spaceId = 'mquhkm22b5sc';
  static const String _accessToken =
      'LQ5APUz-BB-jlWOkFtmVZ9tluV-rreh263402XV3wzo';
  static const String _baseUrl = 'https://cdn.contentful.com';

  /// Fetches all entries for [contentType] and returns the parsed response
  /// as a [ContentfulResponse] which includes both items and resolved assets.
  Future<ContentfulResponse> fetchEntries(String contentType) async {
    final uri = Uri.parse(
      '$_baseUrl/spaces/$_spaceId/environments/master/entries'
      '?content_type=$contentType&access_token=$_accessToken',
    );

    if (kDebugMode) {
      print('[Contentful] GET $uri');
    }

    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw ContentfulException(
        'Contentful API error ${response.statusCode}: ${response.body}',
      );
    }

    final Map<String, dynamic> json =
        jsonDecode(response.body) as Map<String, dynamic>;

    return ContentfulResponse.fromJson(json);
  }
}

/// Parsed Contentful API response.
class ContentfulResponse {
  final List<Map<String, dynamic>> items;

  /// Resolved assets keyed by asset sys.id.
  final Map<String, ContentfulAsset> assets;

  ContentfulResponse({required this.items, required this.assets});

  factory ContentfulResponse.fromJson(Map<String, dynamic> json) {
    // Parse items
    final rawItems = (json['items'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>();

    // Parse included assets
    final includes =
        json['includes'] as Map<String, dynamic>? ?? {};
    final rawAssets =
        (includes['Asset'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();

    final assetMap = <String, ContentfulAsset>{};
    for (final raw in rawAssets) {
      final asset = ContentfulAsset.fromJson(raw);
      assetMap[asset.id] = asset;
    }

    return ContentfulResponse(items: rawItems, assets: assetMap);
  }

  /// Resolves a linked asset field value (a Contentful Link map) to its URL.
  ///
  /// Returns null if the asset cannot be resolved.
  String? resolveAssetUrl(dynamic linkField) {
    if (linkField == null) return null;
    final id =
        (linkField as Map<String, dynamic>)['sys']?['id'] as String?;
    if (id == null) return null;
    return assets[id]?.httpsUrl;
  }
}

/// A single Contentful asset (image, file, etc.).
class ContentfulAsset {
  final String id;
  final String? title;

  /// Protocol-relative URL as returned by Contentful, e.g. `//images.ctfassets.net/...`
  final String? _rawUrl;

  ContentfulAsset({required this.id, required this.title, String? rawUrl})
      : _rawUrl = rawUrl;

  /// Returns the URL with an explicit `https:` scheme.
  String? get httpsUrl {
    if (_rawUrl == null || _rawUrl!.isEmpty) return null;
    if (_rawUrl!.startsWith('//')) return 'https:$_rawUrl';
    return _rawUrl;
  }

  factory ContentfulAsset.fromJson(Map<String, dynamic> json) {
    final sys = json['sys'] as Map<String, dynamic>? ?? {};
    final fields = json['fields'] as Map<String, dynamic>? ?? {};
    final file = fields['file'] as Map<String, dynamic>? ?? {};

    return ContentfulAsset(
      id: sys['id'] as String? ?? '',
      title: fields['title'] as String?,
      rawUrl: file['url'] as String?,
    );
  }
}

class ContentfulException implements Exception {
  final String message;
  ContentfulException(this.message);

  @override
  String toString() => 'ContentfulException: $message';
}
