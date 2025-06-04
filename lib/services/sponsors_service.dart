import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:cached_network_image/cached_network_image.dart';
import '../models/sponsor.dart';

class SponsorsService extends ChangeNotifier {
  List<Sponsor> _sponsors = [];
  bool _isLoading = false;
  String? _error;
  
  // Google Sheets published to web URL - using the same URL as carousel service
  String _sheetUrl = 'https://docs.google.com/spreadsheets/d/e/2PACX-1vQKZkY3RjCgRAMN9gyv1EpAQ5ASvzNAeATBFVZP6CTYtw6xX-VEUPBOzAwXLqKATjdz4U6V7EvP3jrH/pub?output=csv';
  
  // Specify the sheet name for sponsors (using the same sheet as carousel)
  String _sheetName = 'Banners';

  // Cache for preloaded images
  final Map<String, bool> _preloadedImages = {};
  
  SponsorsService() {
    _loadSponsors();
  }

  List<Sponsor> get sponsors => _sponsors;
  bool get isLoading => _isLoading;
  bool get hasError => _error != null;
  String get error => _error ?? '';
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
    for (var sponsor in sponsors) {
      if (sponsor.imageUrl.startsWith('http') && !isImagePreloaded(sponsor.imageUrl)) {
        try {
          // Use CachedNetworkImageProvider for better caching
          await precacheImage(
            CachedNetworkImageProvider(
              sponsor.imageUrl,
              // Use a unique cache key
              cacheKey: sponsor.imageUrl,
            ),
            context,
          );
          // Mark as preloaded
          markImageAsPreloaded(sponsor.imageUrl);
        } catch (e) {
          // Silently handle errors
        }
      }
    }
  }

  Future<void> _loadSponsors() async {
    if (_sheetUrl.isEmpty) {
      _error = 'Sheet URL is not configured';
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
        print('Fetching sponsors data from: $fetchUrl');
      }
      
      final response = await http.get(Uri.parse(fetchUrl));
      
      if (response.statusCode == 200) {
        // Parse the CSV or JSON data based on the response content type
        final List<Sponsor> fetchedSponsors = [];
        
        // This is a simplified example - you'll need to adjust the parsing
        // based on your actual data format (CSV or JSON)
        if (response.headers['content-type']?.contains('json') ?? false) {
          // Parse JSON
          final List<dynamic> data = json.decode(response.body);
          for (var item in data) {
            fetchedSponsors.add(Sponsor(
              id: item['id'] ?? '',
              imageUrl: item['imageUrl'] ?? '',
              title: item['title'] ?? '',
              description: item['description'] ?? '',
              linkUrl: item['linkUrl'],
            ));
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
                  // Process the image URL to ensure it works with Google Drive links
                  String imageUrl = values[imageUrlIndex].trim();
                  imageUrl = _processGoogleDriveImageUrl(imageUrl);
                  
                  fetchedSponsors.add(Sponsor(
                    id: i.toString(),
                    imageUrl: imageUrl,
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
        
        _sponsors = fetchedSponsors;
        if (_sponsors.isEmpty) {
          _error = 'No sponsors found in the spreadsheet';
        }
      } else {
        _error = 'Failed to load sponsors data: ${response.statusCode}';
      }
    } catch (e) {
      _error = 'Error loading sponsors data: $e';
      if (kDebugMode) {
        print(_error);
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Manually refresh the sponsors data
  Future<void> refreshSponsors() async {
    await _loadSponsors();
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
  
  // Helper method to process Google Drive image URLs
  String _processGoogleDriveImageUrl(String url) {
    // Check if this is a Google Drive URL
    if (url.contains('drive.google.com')) {
      // If it's already in the correct format (uc?export=view&id=), return it
      if (url.contains('uc?export=view&id=')) {
        return url;
      }
      
      // If it's in the file/d/{id}/view format, convert it
      final RegExp fileIdRegex = RegExp(r'file/d/([^/]+)/view');
      final match = fileIdRegex.firstMatch(url);
      
      if (match != null && match.groupCount >= 1) {
        final fileId = match.group(1);
        return 'https://drive.google.com/uc?export=view&id=$fileId';
      }
    }
    
    // Return the original URL if it's not a Google Drive URL or already in the correct format
    return url;
  }
}