import 'package:flutter/foundation.dart';
import '../models/song.dart';
import '../models/playlist.dart';

class DataService extends ChangeNotifier {
  // Sample songs data
  final List<Song> _songs = [
    Song(
      id: '1',
      title: 'Stairway to Heaven',
      artist: 'Led Zeppelin',
      album: 'Led Zeppelin IV',
      coverImageUrl: 'assets/images/placeholder.svg',
      duration: const Duration(minutes: 8, seconds: 2),
    ),
    Song(
      id: '2',
      title: 'Sweet Child O\'Mine',
      artist: 'Guns N\' Roses',
      album: 'Appetite for Destruction',
      coverImageUrl: 'assets/images/placeholder.svg',
      duration: const Duration(minutes: 5, seconds: 56),
    ),
    Song(
      id: '3',
      title: 'Bohemian Rhapsody',
      artist: 'Queen',
      album: 'A Night at the Opera',
      coverImageUrl: 'assets/images/placeholder.svg',
      duration: const Duration(minutes: 5, seconds: 55),
    ),
    Song(
      id: '4',
      title: 'Smells Like Teen Spirit',
      artist: 'Nirvana',
      album: 'Nevermind',
      coverImageUrl: 'assets/images/placeholder.svg',
      duration: const Duration(minutes: 5, seconds: 1),
    ),
    Song(
      id: '5',
      title: 'Back in Black',
      artist: 'AC/DC',
      album: 'Back in Black',
      coverImageUrl: 'assets/images/placeholder.svg',
      duration: const Duration(minutes: 4, seconds: 15),
    ),
    Song(
      id: '6',
      title: 'Hotel California',
      artist: 'Eagles',
      album: 'Hotel California',
      coverImageUrl: 'assets/images/placeholder.svg',
      duration: const Duration(minutes: 6, seconds: 30),
    ),
    Song(
      id: '7',
      title: 'Enter Sandman',
      artist: 'Metallica',
      album: 'Metallica',
      coverImageUrl: 'assets/images/placeholder.svg',
      duration: const Duration(minutes: 5, seconds: 32),
    ),
    Song(
      id: '8',
      title: 'Comfortably Numb',
      artist: 'Pink Floyd',
      album: 'The Wall',
      coverImageUrl: 'assets/images/placeholder.svg',
      duration: const Duration(minutes: 6, seconds: 23),
    ),
    Song(
      id: '9',
      title: 'Whole Lotta Love',
      artist: 'Led Zeppelin',
      album: 'Led Zeppelin II',
      coverImageUrl: 'assets/images/placeholder.svg',
      duration: const Duration(minutes: 5, seconds: 34),
    ),
    Song(
      id: '10',
      title: 'Paranoid',
      artist: 'Black Sabbath',
      album: 'Paranoid',
      coverImageUrl: 'assets/images/placeholder.svg',
      duration: const Duration(minutes: 2, seconds: 48),
    ),
  ];
  
  // Sample playlists data
  final List<Playlist> _playlists = [];
  
  // Current song being played
  Song? _currentSong;
  
  DataService() {
    _initPlaylists();
  }
  
  void _initPlaylists() {
    // Create sample playlists using the songs
    _playlists.add(
      Playlist(
        id: '1',
        name: 'Classic Rock Hits',
        description: 'The greatest classic rock songs of all time',
        imageUrl: 'assets/images/placeholder.svg',
        songs: _songs.where((song) => 
          song.artist == 'Led Zeppelin' || 
          song.artist == 'Pink Floyd' || 
          song.artist == 'Eagles'
        ).toList(),
        isFeatured: true,
      ),
    );
    
    _playlists.add(
      Playlist(
        id: '2',
        name: 'Metal Mayhem',
        description: 'Heavy metal tracks to get your blood pumping',
        imageUrl: 'assets/images/placeholder.svg',
        songs: _songs.where((song) => 
          song.artist == 'Metallica' || 
          song.artist == 'Black Sabbath'
        ).toList(),
      ),
    );
    
    _playlists.add(
      Playlist(
        id: '3',
        name: 'Rock Ballads',
        description: 'Slow rock songs for a mellow mood',
        imageUrl: 'assets/images/placeholder.svg',
        songs: _songs.where((song) => 
          song.title == 'Stairway to Heaven' || 
          song.title == 'Hotel California' || 
          song.title == 'Comfortably Numb'
        ).toList(),
      ),
    );
    
    _playlists.add(
      Playlist(
        id: '4',
        name: 'Rock Legends',
        description: 'Songs from the greatest rock bands of all time',
        imageUrl: 'assets/images/placeholder.svg',
        songs: _songs.where((song) => 
          song.artist == 'Queen' || 
          song.artist == 'Led Zeppelin' || 
          song.artist == 'AC/DC'
        ).toList(),
      ),
    );
  }
  
  // Get all songs
  List<Song> get songs => _songs;
  
  // Get all playlists
  List<Playlist> get playlists => _playlists;
  
  // Get featured playlist
  Playlist? get featuredPlaylist => 
      _playlists.firstWhere((playlist) => playlist.isFeatured, orElse: () => _playlists.first);
  
  // Get current song
  Song? get currentSong => _currentSong;
  
  // Set current song
  set currentSong(Song? song) {
    _currentSong = song;
    notifyListeners();
  }
  
  // Get a playlist by ID
  Playlist? getPlaylistById(String id) {
    try {
      return _playlists.firstWhere((playlist) => playlist.id == id);
    } catch (e) {
      if (kDebugMode) {
        print('Playlist with ID $id not found: $e');
      }
      return null;
    }
  }
  
  // Get a song by ID
  Song? getSongById(String id) {
    try {
      return _songs.firstWhere((song) => song.id == id);
    } catch (e) {
      if (kDebugMode) {
        print('Song with ID $id not found: $e');
      }
      return null;
    }
  }
  
  // Search songs by title or artist
  List<Song> searchSongs(String query) {
    final lowercaseQuery = query.toLowerCase();
    return _songs.where((song) {
      return song.title.toLowerCase().contains(lowercaseQuery) ||
          song.artist.toLowerCase().contains(lowercaseQuery);
    }).toList();
  }
  
  // Search playlists by name or description
  List<Playlist> searchPlaylists(String query) {
    final lowercaseQuery = query.toLowerCase();
    return _playlists.where((playlist) {
      return playlist.name.toLowerCase().contains(lowercaseQuery) ||
          playlist.description.toLowerCase().contains(lowercaseQuery);
    }).toList();
  }
}