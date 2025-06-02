import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/gig.dart';

class GigsService extends ChangeNotifier {
  bool _isLoading = false;
  String? _error;
  List<Gig> _gigs = [];

  // Google Sheet URL - using the same URL as carousel service
  final String _sheetUrl = 'https://docs.google.com/spreadsheets/d/e/2PACX-1vTDel1aXaEObOWAh_Q3MihqjBDXtsJin1CNhoif-hKaYr36SEDg_VuWXc2plzx5IvXZ0yl2SpFLX62_/pub?output=csv';
  
  // Specify the sheet name for gigs
  final String _sheetName = 'Gigs';

  // Getters
  bool get isLoading => _isLoading;
  bool get hasError => _error != null;
  String get error => _error ?? '';
  List<Gig> get gigs => _gigs;

  // Constructor - load gigs when created
  GigsService() {
    loadGigs();
  }

  // Load gigs from Google Sheets
  Future<void> loadGigs() async {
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
        print('Fetching gigs data from: $fetchUrl');
      }
      
      final response = await http.get(Uri.parse(fetchUrl));
      
      if (response.statusCode == 200) {
        // Parse the CSV data
        final List<Gig> fetchedGigs = [];
        
        // Assume CSV format
        final List<String> lines = const LineSplitter().convert(response.body);
        
        // Skip header row
        if (lines.length > 1) {
          // First identify the column indices from header
          final headerLine = lines[0];
          final List<String> headers = _parseCSVLine(headerLine);
          
          int gigTitleIndex = headers.indexOf('GigTitle');
          int dateIndex = headers.indexOf('Date');
          int venueIndex = headers.indexOf('Venue');
          int descriptionIndex = headers.indexOf('Description');
          int supportIndex = headers.indexOf('Support');
          int ticketPriceIndex = headers.indexOf('TicketPrice');
          int ticketLinkIndex = headers.indexOf('TicketLink');
          int posterImageIndex = headers.indexOf('PosterImage');
          
          // Only proceed if we found the required columns
          if (gigTitleIndex >= 0 && dateIndex >= 0 && venueIndex >= 0 && posterImageIndex >= 0) {
            for (int i = 1; i < lines.length; i++) {
              if (lines[i].trim().isEmpty) continue; // Skip empty lines
              
              final List<String> values = _parseCSVLine(lines[i]);
              
              // Check if we have enough values for the required fields
              if (values.length > math.max(math.max(gigTitleIndex, dateIndex), math.max(venueIndex, posterImageIndex))) {
                // Process the image URL to ensure it works with Google Drive links
                String imageUrl = values[posterImageIndex].trim();
                imageUrl = _processGoogleDriveImageUrl(imageUrl);
                
                fetchedGigs.add(Gig(
                  id: i.toString(),
                  title: values[gigTitleIndex].trim(),
                  date: values[dateIndex].trim(),
                  venue: values[venueIndex].trim(),
                  imageUrl: imageUrl,
                  description: descriptionIndex >= 0 && values.length > descriptionIndex ? values[descriptionIndex].trim() : '',
                  support: supportIndex >= 0 && values.length > supportIndex ? values[supportIndex].trim() : '',
                  ticketPrice: ticketPriceIndex >= 0 && values.length > ticketPriceIndex ? values[ticketPriceIndex].trim() : '',
                  ticketUrl: ticketLinkIndex >= 0 && values.length > ticketLinkIndex ? values[ticketLinkIndex].trim() : 'https://www.ticketmaster.ie',
                ));
              }
            }
          } else {
            _error = 'Required columns not found in CSV header';
          }
        }
        
        _gigs = fetchedGigs;
        if (_gigs.isEmpty) {
          _error = 'No gigs found in the spreadsheet';
        }
      } else {
        _error = 'Failed to load gigs data: ${response.statusCode}';
      }
    } catch (e) {
      _error = 'Error loading gigs data: $e';
      if (kDebugMode) {
        print(_error);
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get a specific gig by ID
  Gig? getGigById(String id) {
    try {
      return _gigs.firstWhere((gig) => gig.id == id);
    } catch (e) {
      return null;
    }
  }

  // Refresh gigs data
  Future<void> refreshGigs() async {
    await loadGigs();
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