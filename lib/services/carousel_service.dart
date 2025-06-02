import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:cached_network_image/cached_network_image.dart';

class CarouselItem {
  final String id;
  final String imageUrl;
  final String title;
  final String description;
  final String? linkUrl;

  CarouselItem({
    required this.id,
    required this.imageUrl,
    required this.title,
    required this.description,
    this.linkUrl,
  });

  factory CarouselItem.fromJson(Map<String, dynamic> json) {
    return CarouselItem(
      id: json['id'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      linkUrl: json['linkUrl'],
    );
  }
}

class CarouselService extends ChangeNotifier {
  List<CarouselItem> _items = [];
  bool _isLoading = false;
  String? _error;
  
  // Google Sheets published to web URL
  // This should be the URL of your Google Sheet published to the web as CSV or JSON
  // Example: https://docs.google.com/spreadsheets/d/e/2PACX-1vRnPzKCkMtUDxdflI9WGRhV-BFq/pub?output=csv
  // IMPORTANT: You need to publish this sheet to the web via File > Share > Publish to the web
  // and replace this URL with the published URL that ends with /pub?output=csv
  String _sheetUrl = 'https://docs.google.com/spreadsheets/d/e/2PACX-1vQKZkY3RjCgRAMN9gyv1EpAQ5ASvzNAeATBFVZP6CTYtw6xX-VEUPBOzAwXLqKATjdz4U6V7EvP3jrH/pub?output=csv';
  
  // Optional: Specify a sheet name to use a specific sheet within the Google Sheet document
  // If left empty, the first sheet will be used
  // Example: 'Sheet1' or 'Carousel'
  String _sheetName = 'Banners';
  
  // Section identifier for this carousel (useful when using multiple carousels)
  String _sectionName = 'default';
  
  
  // Fallback items in case the remote fetch fails
  final List<CarouselItem> _fallbackItems = [
    CarouselItem(
      id: '1',
      imageUrl: 'assets/images/bg1.jpg',
      title: 'The Rock Radio',
      description: 'Your home for rock music',
      linkUrl: null,
    ),
    CarouselItem(
      id: '2',
      imageUrl: 'assets/images/bg2.jpg',
      title: 'Listen Live',
      description: 'Tune in to the latest hits',
      linkUrl: null,
    ),
  ];

  // Cache for preloaded images
  final Map<String, bool> _preloadedImages = {};
  
  CarouselService() {
    _loadCarouselItems();
  }

  List<CarouselItem> get items => _items.isNotEmpty ? _items : _fallbackItems;
  bool get isLoading => _isLoading;
  String? get error => _error;
  Map<String, bool> get preloadedImages => _preloadedImages;
  
  // Method to mark an image as preloaded
  void markImageAsPreloaded(String imageUrl) {
    _preloadedImages[imageUrl] = true;
  }
  
  // Check if an image is already preloaded
  bool isImagePreloaded(String imageUrl) {
    return _preloadedImages[imageUrl] ?? false;
  }

  // Preload all images in the background with CachedNetworkImage
  Future<void> preloadAllImages(BuildContext context) async {
    for (var item in items) {
      if (item.imageUrl.startsWith('http') && !isImagePreloaded(item.imageUrl)) {
        try {
          // Use CachedNetworkImageProvider for better caching
          await precacheImage(
            CachedNetworkImageProvider(
              item.imageUrl,
              // Use a unique cache key
              cacheKey: item.imageUrl,
            ),
            context,
          );
          // Mark as preloaded
          markImageAsPreloaded(item.imageUrl);
        } catch (e) {
          // Silently handle errors
        }
      }
    }
  }

  Future<void> _loadCarouselItems() async {
    if (_sheetUrl.isEmpty) {
      _items = _fallbackItems;
      notifyListeners();
      return;
    }
    
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Attempt to fetch data from Google Sheets
      // Convert edit URL to export URL if needed
      String fetchUrl = _sheetUrl;
      
      // Extract the sheet GID if it exists in the URL
      String? sheetGid;
      if (_sheetUrl.contains('gid=')) {
        final gidMatch = RegExp(r'gid=([0-9]+)').firstMatch(_sheetUrl);
        if (gidMatch != null && gidMatch.groupCount >= 1) {
          sheetGid = gidMatch.group(1);
          if (kDebugMode) {
            print('Found sheet GID in URL: $sheetGid');
          }
        }
      }
      
      if (fetchUrl.contains('/edit?')) {
        // Convert from edit URL to export URL for CSV
        fetchUrl = fetchUrl.replaceAll('/edit?', '/export?format=csv&');
        
        // Add sheet GID parameter if we have one from the URL or sheet name is specified
        if (sheetGid != null) {
          fetchUrl += '&gid=$sheetGid';
        } else if (_sheetName.isNotEmpty) {
          // Note: To use a specific sheet by name, you'll need to manually find its gid
          // and update the code or URL accordingly
          if (kDebugMode) {
            print('Using sheet name: $_sheetName - you need to find its GID');
          }
        }
      }
      
      if (kDebugMode) {
        print('Fetching carousel data from: $fetchUrl');
      }
      
      final response = await http.get(Uri.parse(fetchUrl));
      
      if (response.statusCode == 200) {
        // Parse the CSV or JSON data based on the response content type
        final List<CarouselItem> fetchedItems = [];
        
        // This is a simplified example - you'll need to adjust the parsing
        // based on your actual data format (CSV or JSON)
        if (response.headers['content-type']?.contains('json') ?? false) {
          // Parse JSON
          final List<dynamic> data = json.decode(response.body);
          for (var item in data) {
            fetchedItems.add(CarouselItem.fromJson(item));
          }
        } else {
          // Assume CSV format
          final List<String> lines = const LineSplitter().convert(response.body);
          
          // Skip header row
          if (lines.length > 1) {
            // First identify the column indices from header
            final headerLine = lines[0];
            final List<String> headers = _parseCSVLine(headerLine);
            
            int imageUrlIndex = headers.indexOf('imageUrl');
            int titleIndex = headers.indexOf('title');
            int descriptionIndex = headers.indexOf('description');
            int linkUrlIndex = headers.indexOf('linkUrl');
            
            // Only proceed if we found the required columns
            if (imageUrlIndex >= 0 && titleIndex >= 0 && descriptionIndex >= 0) {
              for (int i = 1; i < lines.length; i++) {
                if (lines[i].trim().isEmpty) continue; // Skip empty lines
                
                final List<String> values = _parseCSVLine(lines[i]);
                if (values.length > math.max(math.max(imageUrlIndex, titleIndex), descriptionIndex)) {
                  fetchedItems.add(CarouselItem(
                    id: i.toString(),
                    imageUrl: values[imageUrlIndex].trim(),
                    title: values[titleIndex].trim(),
                    description: values[descriptionIndex].trim(),
                    linkUrl: linkUrlIndex >= 0 && values.length > linkUrlIndex ? values[linkUrlIndex].trim() : null,
                  ));
                }
              }
            } else {
              _error = 'Required columns not found in CSV header';
            }
          }
        }
        
        _items = fetchedItems;
        if (_items.isEmpty) {
          _items = _fallbackItems;
          _error = 'No carousel items found in the spreadsheet';
        }
      } else {
        _error = 'Failed to load carousel data: ${response.statusCode}';
        _items = _fallbackItems;
      }
    } catch (e) {
      _error = 'Error loading carousel data: $e';
      _items = _fallbackItems;
      if (kDebugMode) {
        print(_error);
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Manually refresh the carousel data
  Future<void> refreshCarouselItems() async {
    await _loadCarouselItems();
  }
  
  // Factory method to create a service for a specific section with a specific sheet GID
  static CarouselService forSection(String sectionName, String gid, {String baseUrl = ''}) {
    final service = CarouselService();
    service._sectionName = sectionName;
    
    // If a base URL is provided, use it; otherwise, use the default URL
    if (baseUrl.isNotEmpty) {
      service._sheetUrl = baseUrl;
    }
    
    // Add the GID parameter to the URL if provided
    if (gid.isNotEmpty) {
      // Check if the URL already has parameters
      if (service._sheetUrl.contains('?')) {
        // Check if the URL already has a GID parameter
        if (service._sheetUrl.contains('gid=')) {
          // Replace the existing GID parameter
          service._sheetUrl = service._sheetUrl.replaceAll(RegExp(r'gid=[0-9]+'), 'gid=$gid');
        } else {
          // Add the GID parameter
          service._sheetUrl += '&gid=$gid';
        }
      } else {
        // Add the GID parameter as the first parameter
        service._sheetUrl += '?gid=$gid';
      }
    }
    
    if (kDebugMode) {
      print('Created carousel service for section: $sectionName with URL: ${service._sheetUrl}');
    }
    
    // Load the carousel items for this section
    service._loadCarouselItems();
    
    return service;
  }
  
  // Helper method to parse CSV lines correctly, handling quoted values
  List<String> _parseCSVLine(String line) {
    List<String> result = [];
    bool inQuotes = false;
    StringBuffer currentValue = StringBuffer();
    
    for (int i = 0; i < line.length; i++) {
      String char = line[i];
      
      if (char == '"') {
        // Handle quotes
        if (inQuotes && i + 1 < line.length && line[i + 1] == '"') {
          // Double quotes inside quoted string - add a single quote
          currentValue.write('"');
          i++; // Skip the next quote
        } else {
          // Toggle quote mode
          inQuotes = !inQuotes;
        }
      } else if (char == ',' && !inQuotes) {
        // End of value
        result.add(currentValue.toString());
        currentValue = StringBuffer();
      } else {
        // Add character to current value
        currentValue.write(char);
      }
    }
    
    // Add the last value
    result.add(currentValue.toString());
    
    return result;
  }
}