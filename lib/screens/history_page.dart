import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dio/dio.dart';
import 'dart:async';
import '../services/history_service.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({Key? key}) : super(key: key);

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final Map<String, String> _artworkCache = {};
  final Dio _dio = Dio();
  Timer? _refreshTimer;

  static const String _lastFmApiKey = '211e0402ad2fa10ced1738ea836909df';
  static const String _lastFmBaseUrl = 'https://ws.audioscrobbler.com/2.0/';

  @override
  void initState() {
    super.initState();
    _refreshTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
      final historyService =
          Provider.of<HistoryService>(context, listen: false);
      historyService.refreshHistory();
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<String> _getArtwork(String artist, String track) async {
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
        'format': 'json',
      });

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        if (data['track'] != null &&
            data['track']['album'] != null &&
            data['track']['album']['image'] != null) {
          final List<dynamic> artwork = data['track']['album']['image'];
          if (artwork.isNotEmpty) {
            final largeImage = artwork[artwork.length - 1]['#text'];
            if (largeImage != null && largeImage.toString().isNotEmpty) {
              _artworkCache[cacheKey] = largeImage.toString();
              return largeImage.toString();
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Error fetching album artwork: $e');
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text(
          'HISTORY',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 2.0,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              final historyService =
                  Provider.of<HistoryService>(context, listen: false);
              historyService.refreshHistory();
            },
          ),
        ],
      ),
      body: Container(
        color: Colors.black.withValues(alpha: 0.60),
        child: Consumer<HistoryService>(
          builder: (context, historyService, child) {
            if (historyService.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (historyService.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline,
                          size: 48, color: Color(0xFFEB0100)),
                      const SizedBox(height: 16),
                      Text(
                        'Error loading history',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        historyService.error,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.6)),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: () => historyService.refreshHistory(),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Try Again'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF27824D),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (historyService.history.isEmpty) {
              return Center(
                child: Text(
                  'No history available',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
                ),
              );
            }

            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                    horizontal: 24.0, vertical: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 16),

                    // ── Header card ──────────────────────────────────────
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          vertical: 28, horizontal: 24),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEB0100).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFFEB0100)
                              .withValues(alpha: 0.40),
                          width: 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.queue_music,
                            color: Color(0xFFEB0100),
                            size: 52,
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'RECENTLY PLAYED',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 3.5,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'The last tracks played on\nHeineken Radio',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.65),
                              fontSize: 14,
                              height: 1.6,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 36),

                    // ── Section label ────────────────────────────────────
                    _sectionLabel('TRACK HISTORY'),
                    const SizedBox(height: 12),

                    // ── Track tiles ──────────────────────────────────────
                    ...historyService.history
                        .asMap()
                        .entries
                        .map((entry) => Padding(
                              padding: const EdgeInsets.only(bottom: 12.0),
                              child: _buildTrackTile(
                                  entry.value, entry.key + 1),
                            ))
                        .toList(),

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  Widget _sectionLabel(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.45),
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 2.5,
        ),
      ),
    );
  }

  Widget _buildTrackTile(StreamHistoryEntry entry, int position) {
    return FutureBuilder<String>(
      future: _getArtwork(entry.artist, entry.track),
      builder: (context, snapshot) {
        final artworkUrl =
            snapshot.hasData && snapshot.data!.isNotEmpty ? snapshot.data! : '';

        return ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.40),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.06),
                width: 1,
              ),
            ),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  // Red left accent strip
                  Container(width: 4, color: const Color(0xFFEB0100)),

                  // Album artwork / placeholder
                  SizedBox(
                    width: 80,
                    height: 80,
                    child: artworkUrl.isNotEmpty
                        ? Image.network(
                            artworkUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                _artworkPlaceholder(),
                          )
                        : snapshot.connectionState == ConnectionState.waiting
                            ? Container(
                                color: Colors.grey[850],
                                child: const Center(
                                  child: SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2),
                                  ),
                                ),
                              )
                            : _artworkPlaceholder(),
                  ),

                  // Track info
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            entry.track,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 5),
                          Text(
                            entry.artist,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.55),
                              fontSize: 13,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Time + position badge
                  Padding(
                    padding: const EdgeInsets.only(right: 14),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEB0100)
                                .withValues(alpha: 0.20),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '#$position',
                            style: const TextStyle(
                              color: Color(0xFFEB0100),
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Icon(Icons.access_time,
                            size: 12,
                            color: Colors.white.withValues(alpha: 0.35)),
                        const SizedBox(height: 2),
                        Text(
                          entry.time,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.40),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _artworkPlaceholder() {
    return Container(
      color: Colors.grey[850],
      child: const Center(
        child: Icon(Icons.album, size: 32, color: Colors.white24),
      ),
    );
  }
}
