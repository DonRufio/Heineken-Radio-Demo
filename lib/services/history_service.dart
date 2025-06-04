import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as parser;
import 'package:html/dom.dart' as dom;
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;

/// Represents a single entry in the stream history
class StreamHistoryEntry {
  final String time; // Time the song was played
  final String title; // Title of the song
  
  // Split the title into artist and track
  String get artist {
    if (title.contains(' - ')) {
      return title.split(' - ')[0].trim();
    }
    return '';
  }
  
  String get track {
    if (title.contains(' - ')) {
      return title.split(' - ')[1].trim();
    }
    return title;
  }
  
  StreamHistoryEntry({required this.time, required this.title});
  
  @override
  String toString() => '$time: $title';
}

/// A service for fetching and managing the stream history
class HistoryService extends ChangeNotifier {
  final String _historyUrl = 'https://therock-airserv.radioca.st/played.html?sid=1';
  List<StreamHistoryEntry> _history = [];
  bool _isLoading = false;
  String _error = '';
  
  // Getters
  List<StreamHistoryEntry> get history => _history;
  bool get isLoading => _isLoading;
  String get error => _error;
  bool get hasError => _error.isNotEmpty;
  
  HistoryService() {
    // Initialize timezone data
    tz_data.initializeTimeZones();
    // Fetch history when service is created
    fetchStreamHistory();
  }
  
  /// Fetches the stream history from the radio station's website
  Future<void> fetchStreamHistory() async {
    _isLoading = true;
    _error = '';
    notifyListeners();
    
    try {
      if (kDebugMode) {
        print('Fetching stream history from $_historyUrl');
      }
      
      final response = await http.get(Uri.parse(_historyUrl));
      
      if (response.statusCode == 200) {
        final html = response.body;
        
        if (kDebugMode) {
          print('Received HTML response with length: ${html.length}');
        }
        
        // Try to parse the HTML content
        final List<StreamHistoryEntry> parsedHistory = [];
        try {
          final document = parser.parse(html);
          
          // Find all tables in the document
          final tables = document.getElementsByTagName('table');
          
          if (kDebugMode) {
            print('Found ${tables.length} tables in the HTML');
          }
          
          // Look for the table with the song history
          // Based on the HTML structure, it's the second table (index 1)
          if (tables.length >= 2) {
            final historyTable = tables[1]; // Get the second table
            final rows = historyTable.getElementsByTagName('tr');
            
            if (kDebugMode) {
              print('Found ${rows.length} rows in the history table');
            }
            
            // Skip the header row
            for (var i = 1; i < rows.length; i++) {
              final row = rows[i];
              final cells = row.getElementsByTagName('td');
              
              if (cells.length >= 2) {
                var time = cells[0].text.trim();
                final title = cells[1].text.trim();
                
                // Convert time to proper timezone
                if (time.isNotEmpty) {
                  // Parse the time string to DateTime
                  final now = DateTime.now();
                  final timeParts = time.split(':');
                  if (timeParts.length == 3) {
                    final hour = int.parse(timeParts[0]);
                    final minute = int.parse(timeParts[1]);
                    final second = int.parse(timeParts[2]);
                    
                    // Create a DateTime in UTC with today's date and the parsed time
                    var timeDate = DateTime.utc(now.year, now.month, now.day, hour, minute, second);
                    
                    // Get Dublin timezone
                    var dublin = tz.getLocation('Europe/Dublin');
                    
                    // Convert UTC to Dublin time
                    final dublinTime = tz.TZDateTime.from(timeDate, dublin);
                    
                    // Format the time back to string
                    time = '${dublinTime.hour.toString().padLeft(2, '0')}:${dublinTime.minute.toString().padLeft(2, '0')}:${dublinTime.second.toString().padLeft(2, '0')}';                    
                  }
                }
                
                // Skip the current song (which has a "Current Song" label)
                if (cells.length > 2 && cells[2].text.contains('Current Song')) {
                  if (kDebugMode) {
                    print('Skipping current song: $time - $title');
                  }
                  continue;
                }
                
                if (time.isNotEmpty && title.isNotEmpty) {
                  parsedHistory.add(StreamHistoryEntry(time: time, title: title));
                  if (kDebugMode) {
                    print('Added history entry: $time - $title');
                  }
                }
              }
            }
          } else {
            if (kDebugMode) {
              print('Could not find the history table in the HTML');
            }
          }
        } catch (e) {
          if (kDebugMode) {
            print('Error parsing HTML: $e');
          }
        }
        
        // If we successfully parsed history entries, use them
        // Otherwise, use sample data as fallback
        if (parsedHistory.isNotEmpty) {
          _history = parsedHistory.take(10).toList();
          if (kDebugMode) {
            print('Successfully parsed ${_history.length} history entries');
            for (var entry in _history) {
              print('  $entry');
            }
          }
        } else {
          if (kDebugMode) {
            print('No history entries parsed, using sample data');
          }
          
          // Use sample data as fallback
          _history = [
            StreamHistoryEntry(time: '00:07:24', title: 'Foo Fighters - Best of You'),
            StreamHistoryEntry(time: '00:03:53', title: 'Glyder - Chronicled Deceit'),
            StreamHistoryEntry(time: '23:58:46', title: 'Peter Gabriel - Sledgehammer'),
            StreamHistoryEntry(time: '23:55:14', title: 'ACDC - Realize'),
            StreamHistoryEntry(time: '23:50:16', title: 'Myles Kennedy - Love Rain Down'),
            StreamHistoryEntry(time: '23:45:46', title: 'Charlie Sexton - Don\'t Look Back (Album Version)'),
            StreamHistoryEntry(time: '23:41:39', title: 'Asking Alexandria - Alone In A Room'),
            StreamHistoryEntry(time: '23:36:21', title: 'Disturbed - The Sound of Silence'),
            StreamHistoryEntry(time: '23:31:43', title: 'Aerosmith - Magic Touch'),
            StreamHistoryEntry(time: '23:28:04', title: 'Kings Crown - Still Alive'),
          ];
        }
      } else {
        _error = 'Failed to load history: HTTP ${response.statusCode}';
        if (kDebugMode) {
          print(_error);
        }
        
        // Use sample data as fallback
        _history = [
          StreamHistoryEntry(time: '00:07:24', title: 'Foo Fighters - Best of You'),
          StreamHistoryEntry(time: '00:03:53', title: 'Glyder - Chronicled Deceit'),
          StreamHistoryEntry(time: '23:58:46', title: 'Peter Gabriel - Sledgehammer'),
          StreamHistoryEntry(time: '23:55:14', title: 'ACDC - Realize'),
          StreamHistoryEntry(time: '23:50:16', title: 'Myles Kennedy - Love Rain Down'),
          StreamHistoryEntry(time: '23:45:46', title: 'Charlie Sexton - Don\'t Look Back (Album Version)'),
          StreamHistoryEntry(time: '23:41:39', title: 'Asking Alexandria - Alone In A Room'),
          StreamHistoryEntry(time: '23:36:21', title: 'Disturbed - The Sound of Silence'),
          StreamHistoryEntry(time: '23:31:43', title: 'Aerosmith - Magic Touch'),
          StreamHistoryEntry(time: '23:28:04', title: 'Kings Crown - Still Alive'),
        ];
      }
    } catch (e) {
      _error = 'Failed to fetch stream history: $e';
      if (kDebugMode) {
        print(_error);
      }
      
      // Use sample data as fallback
      _history = [
        StreamHistoryEntry(time: '00:07:24', title: 'Foo Fighters - Best of You'),
        StreamHistoryEntry(time: '00:03:53', title: 'Glyder - Chronicled Deceit'),
        StreamHistoryEntry(time: '23:58:46', title: 'Peter Gabriel - Sledgehammer'),
        StreamHistoryEntry(time: '23:55:14', title: 'ACDC - Realize'),
        StreamHistoryEntry(time: '23:50:16', title: 'Myles Kennedy - Love Rain Down'),
        StreamHistoryEntry(time: '23:45:46', title: 'Charlie Sexton - Don\'t Look Back (Album Version)'),
        StreamHistoryEntry(time: '23:41:39', title: 'Asking Alexandria - Alone In A Room'),
        StreamHistoryEntry(time: '23:36:21', title: 'Disturbed - The Sound of Silence'),
        StreamHistoryEntry(time: '23:31:43', title: 'Aerosmith - Magic Touch'),
        StreamHistoryEntry(time: '23:28:04', title: 'Kings Crown - Still Alive'),
      ];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  /// Refreshes the stream history
  Future<void> refreshHistory() {
    return fetchStreamHistory();
  }
}