import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:dio/dio.dart';
import '../models/song.dart';
import '../models/playlist.dart';

class AudioService extends ChangeNotifier {
  final AudioPlayer _audioPlayer = AudioPlayer();
  final Dio _dio = Dio();
  bool _isPlaying = false;
  Song? _currentSong;
  Playlist? _currentPlaylist;
  int _currentIndex = 0;
  
  // The Rock radio station stream URL
  final String _streamUrl = 'https://therock-airserv.radioca.st/;stream.mp3';
  
  // Current song info API URL
  final String _currentSongUrl = 'https://therock-airserv.radioca.st/currentsong?sid=1';
  
  // Last.fm API configuration
  static const String _lastFmApiKey = '211e0402ad2fa10ced1738ea836909df';
  static const String _lastFmBaseUrl = 'https://ws.audioscrobbler.com/2.0/';
  
  // Timer for polling current song
  Timer? _songPollingTimer;
  
  // Current song information
  String _currentArtist = 'Heineken Radio';
  String _currentTitle = 'Not Playing';
  String _currentArtworkUrl = '';
  bool _isLoadingArtwork = false;
  bool _isDisposed = false;
  bool _skipNextDelay = false;

  // Delay to sync metadata with the buffered audio stream (~30s behind source)
  static const int _metadataDelaySeconds = 30;

  AudioService() {
    _init();
    _fetchCurrentSong();
  }
  
  void _init() async {
    try {
      await _audioPlayer.setUrl(_streamUrl);
      
      // Listen to player state changes
      _audioPlayer.playerStateStream.listen((playerState) {
        final isPlaying = playerState.playing;
        final processingState = playerState.processingState;
        
        if (processingState == ProcessingState.loading ||
            processingState == ProcessingState.buffering) {
          // Loading or buffering
        } else if (processingState == ProcessingState.ready) {
          // Ready to play
          _isPlaying = isPlaying;
          
          // Start polling for current song when playing
          if (isPlaying) {
            _startSongPolling();
          } else {
            _stopSongPolling();
          }
          
          notifyListeners();
        } else if (processingState == ProcessingState.completed) {
          // Playback completed
          _isPlaying = false;
          _stopSongPolling();
          notifyListeners();
        }
      });
      
    } catch (e) {
      if (kDebugMode) {
        print('Error initializing audio player: $e');
      }
    }
  }
  
  // Play the radio stream
  Future<void> play() async {
    try {
      await _audioPlayer.play();
      _isPlaying = true;
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print('Error playing audio: $e');
      }
    }
  }
  
  // Stop the radio stream
  Future<void> stop() async {
    try {
      await _audioPlayer.stop();
      _isPlaying = false;
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print('Error stopping audio: $e');
      }
    }
  }
  
  // Toggle play/stop
  Future<void> togglePlay() async {
    if (_isPlaying) {
      await stop();
      _stopSongPolling();
    } else {
      // Reset the stream URL to ensure we get the live stream
      await _audioPlayer.setUrl(_streamUrl);
      await play();
      _startSongPolling();
    }
  }
  
  // Play a specific song
  Future<void> playSong(Song song) async {
    try {
      _currentSong = song;
      _currentPlaylist = null;
      _currentIndex = 0;
      
      // In a real app, we would use the song's stream URL
      // For now, we'll just simulate playing the song
      await _audioPlayer.setUrl(_streamUrl);
      await play();
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print('Error playing song: $e');
      }
    }
  }
  
  // Play a playlist starting from a specific song
  Future<void> playPlaylist(Playlist playlist, {int startIndex = 0}) async {
    try {
      if (playlist.songs.isEmpty) return;
      
      _currentPlaylist = playlist;
      _currentIndex = startIndex.clamp(0, playlist.songs.length - 1);
      _currentSong = playlist.songs[_currentIndex];
      
      // In a real app, we would use the song's stream URL
      // For now, we'll just simulate playing the song
      await _audioPlayer.setUrl(_streamUrl);
      await play();
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print('Error playing playlist: $e');
      }
    }
  }
  
  // Skip to the next song in the playlist
  Future<void> next() async {
    if (_currentPlaylist == null || _currentPlaylist!.songs.isEmpty) return;
    
    _currentIndex = (_currentIndex + 1) % _currentPlaylist!.songs.length;
    _currentSong = _currentPlaylist!.songs[_currentIndex];
    
    // In a real app, we would use the song's stream URL
    // For now, we'll just simulate playing the song
    await _audioPlayer.setUrl(_streamUrl);
    if (_isPlaying) {
      await play();
    }
    notifyListeners();
  }
  
  // Skip to the previous song in the playlist
  Future<void> previous() async {
    if (_currentPlaylist == null || _currentPlaylist!.songs.isEmpty) return;
    
    _currentIndex = (_currentIndex - 1 + _currentPlaylist!.songs.length) % _currentPlaylist!.songs.length;
    _currentSong = _currentPlaylist!.songs[_currentIndex];
    
    // In a real app, we would use the song's stream URL
    // For now, we'll just simulate playing the song
    await _audioPlayer.setUrl(_streamUrl);
    if (_isPlaying) {
      await play();
    }
    notifyListeners();
  }
  
  // Set volume level (0.0 to 1.0)
  Future<void> setVolume(double volume) async {
    try {
      await _audioPlayer.setVolume(volume);
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print('Error setting volume: $e');
      }
    }
  }

  // Getters
  bool get isPlaying => _isPlaying;
  Song? get currentSong => _currentSong;
  Playlist? get currentPlaylist => _currentPlaylist;
  int get currentIndex => _currentIndex;
  
  // Get current song title
  String get currentSongTitle => _isPlaying ? _currentTitle : 'Not Playing';
  
  // Get current artist name
  String get currentArtistName => _isPlaying ? _currentArtist : 'Heineken Radio';
  
  // Get current artwork URL
  String get currentArtworkUrl => _currentArtworkUrl;
  
  // Check if artwork is loading
  bool get isLoadingArtwork => _isLoadingArtwork;
  
  // Fetch album artwork from Last.fm API
  Future<void> _fetchAlbumArtwork(String artist, String track) async {
    if (artist.isEmpty || track.isEmpty) return;
    
    _isLoadingArtwork = true;
    notifyListeners();
    
    try {
      if (kDebugMode) {
        print('Fetching album artwork for: $artist - $track');
      }
      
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
              _currentArtworkUrl = largeImage.toString();
              
              // Update the Song object with the new artwork URL
              if (_currentSong != null) {
                _currentSong = Song(
                  id: _currentSong!.id,
                  title: _currentSong!.title,
                  artist: _currentSong!.artist,
                  album: _currentSong!.album,
                  coverImageUrl: _currentArtworkUrl,
                  duration: _currentSong!.duration,
                  streamUrl: _currentSong!.streamUrl,
                );
              }
              
              if (kDebugMode) {
                print('Found album artwork: $_currentArtworkUrl');
              }
            }
          }
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching album artwork: $e');
      }
    } finally {
      _isLoadingArtwork = false;
      notifyListeners();
    }
  }
  
  // Get current volume
  double get volume => _audioPlayer.volume;
  
  // Start polling for current song
  void _startSongPolling() {
    // Cancel any existing timer
    _stopSongPolling();

    // Skip the delay on the first fetch so the title shows immediately on play
    _skipNextDelay = true;

    // Fetch immediately
    _fetchCurrentSong();
    
    // Then set up periodic polling every 15 seconds
    _songPollingTimer = Timer.periodic(const Duration(seconds: 15), (timer) {
      _fetchCurrentSong();
    });
  }
  
  // Stop polling for current song
  void _stopSongPolling() {
    _songPollingTimer?.cancel();
    _songPollingTimer = null;
  }
  
  // Fetch current song information
  Future<void> _fetchCurrentSong() async {
    try {
      final response = await http.get(Uri.parse(_currentSongUrl));
      
      if (response.statusCode == 200) {
        final songInfo = response.body.trim();
        
        // Parse the song info (format: "Artist - Title")
        if (songInfo.contains(' - ')) {
          final parts = songInfo.split(' - ');
          if (parts.length >= 2) {
            final newArtist = parts[0].trim();
            final newTitle = parts[1].trim();
            
            // Only fetch artwork if the song has changed
            if (newArtist != _currentArtist || newTitle != _currentTitle) {
              final bool applyDelay = !_skipNextDelay;
              _skipNextDelay = false;

              // Delay update to sync with the buffered audio stream (skipped on first play)
              Future.delayed(Duration(seconds: applyDelay ? _metadataDelaySeconds : 0), () {
                if (_isDisposed) return;

                _currentArtist = newArtist;
                _currentTitle = newTitle;

                // Fetch album artwork
                _fetchAlbumArtwork(_currentArtist, _currentTitle);

                // Create a Song object for compatibility with existing code
                _currentSong = Song(
                  id: 'live-stream',
                  title: _currentTitle,
                  artist: _currentArtist,
                  album: 'Heineken Radio',
                  coverImageUrl: _currentArtworkUrl,
                  duration: const Duration(seconds: 0),  // Live stream has no duration
                );

                notifyListeners();
              });
            }
          }
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching current song: $e');
      }
    }
  }
  
  @override
  void dispose() {
    _isDisposed = true;
    _stopSongPolling();
    _audioPlayer.dispose();
    super.dispose();
  }
}