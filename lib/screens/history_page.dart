import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/history_service.dart';
import 'package:dio/dio.dart';
import 'dart:async';

class HistoryPage extends StatefulWidget {
  const HistoryPage({Key? key}) : super(key: key);

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final Map<String, String> _artworkCache = {};
  final Dio _dio = Dio();
  Timer? _refreshTimer;
  
  // Last.fm API configuration
  static const String _lastFmApiKey = '211e0402ad2fa10ced1738ea836909df';
  static const String _lastFmBaseUrl = 'https://ws.audioscrobbler.com/2.0/';

  @override
  void initState() {
    super.initState();
    // Set up a timer to refresh the history every 60 seconds
    _refreshTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
      final historyService = Provider.of<HistoryService>(context, listen: false);
      historyService.refreshHistory();
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  // Fetch album artwork from Last.fm API
  Future<String> _getArtwork(String artist, String track) async {
    // Check cache first
    final cacheKey = '$artist - $track';
    if (_artworkCache.containsKey(cacheKey)) {
      return _artworkCache[cacheKey]!;
    }

    try {
      final response = await _dio.get(_lastFmBaseUrl, queryParameters: {
        'method': 'track.getInfo',
        'api_key': _lastFmApiKey,
        'artist': artist,
        'track': track,
        'format': 'json'
      });

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;

        if (data['track'] != null &&
            data['track']['album'] != null &&
            data['track']['album']['image'] != null) {
          final List<dynamic> artwork = data['track']['album']['image'];
          if (artwork.isNotEmpty) {
            // Get the largest image (last in the array)
            final largeImage = artwork[artwork.length - 1]['#text'];
            if (largeImage != null && largeImage.toString().isNotEmpty) {
              // Cache the result
              _artworkCache[cacheKey] = largeImage.toString();
              return largeImage.toString();
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Error fetching album artwork: $e');
    }

    // Return empty string if artwork not found
    return '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recently Played'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              final historyService = Provider.of<HistoryService>(context, listen: false);
              historyService.refreshHistory();
            },
          ),
        ],
      ),
      body: Consumer<HistoryService>(
        builder: (context, historyService, child) {
          if (historyService.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (historyService.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    'Error loading history',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(historyService.error),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => historyService.refreshHistory(),
                    child: const Text('Try Again'),
                  ),
                ],
              ),
            );
          }

          if (historyService.history.isEmpty) {
            return const Center(
              child: Text('No history available'),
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
                    'Last 10 Played Songs',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: historyService.history.length,
                    itemBuilder: (context, index) {
                      final entry = historyService.history[index];
                      return FutureBuilder<String>(
                        future: _getArtwork(entry.artist, entry.track),
                        builder: (context, snapshot) {
                          final hasArtwork = snapshot.hasData && snapshot.data!.isNotEmpty;
                          
                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                            color: Colors.grey[900],
                            elevation: 4,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () {
                                // Could show more details or play the song
                              },
                              child: Row(
                                children: [
                                  // Album artwork or placeholder
                                  Container(
                                    width: 80,
                                    height: 80,
                                    decoration: BoxDecoration(
                                      borderRadius: const BorderRadius.only(
                                        topLeft: Radius.circular(12),
                                        bottomLeft: Radius.circular(12),
                                      ),
                                      color: Colors.grey[800],
                                    ),
                                    child: hasArtwork
                                        ? ClipRRect(
                                            borderRadius: const BorderRadius.only(
                                              topLeft: Radius.circular(12),
                                              bottomLeft: Radius.circular(12),
                                            ),
                                            child: Image.network(
                                              snapshot.data!,
                                              fit: BoxFit.cover,
                                              errorBuilder: (context, error, stackTrace) {
                                                return const Icon(
                                                  Icons.album,
                                                  size: 40,
                                                  color: Colors.white70,
                                                );
                                              },
                                            ),
                                          )
                                        : const Icon(
                                            Icons.album,
                                            size: 40,
                                            color: Colors.white70,
                                          ),
                                  ),
                                  
                                  // Song info
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.all(12.0),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            entry.track,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            entry.artist,
                                            style: TextStyle(
                                              color: Colors.grey[400],
                                              fontSize: 14,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  
                                  // Time played
                                  Padding(
                                    padding: const EdgeInsets.all(12.0),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Icon(
                                          Icons.history,
                                          size: 16,
                                          color: Colors.white70,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          entry.time,
                                          style: TextStyle(
                                            color: Colors.grey[400],
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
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
}