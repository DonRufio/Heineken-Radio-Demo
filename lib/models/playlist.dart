import 'song.dart';

class Playlist {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final List<Song> songs;
  final bool isFeatured;
  
  Playlist({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.songs,
    this.isFeatured = false,
  });
  
  // Factory constructor to create a Playlist from JSON data
  factory Playlist.fromJson(Map<String, dynamic> json) {
    final List<dynamic> songsJson = json['songs'] as List<dynamic>;
    final List<Song> songsList = songsJson
        .map((songJson) => Song.fromJson(songJson as Map<String, dynamic>))
        .toList();
    
    return Playlist(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      imageUrl: json['imageUrl'] as String,
      songs: songsList,
      isFeatured: json['isFeatured'] as bool? ?? false,
    );
  }
  
  // Convert Playlist to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'imageUrl': imageUrl,
      'songs': songs.map((song) => song.toJson()).toList(),
      'isFeatured': isFeatured,
    };
  }
  
  // Get the total duration of all songs in the playlist
  Duration get totalDuration {
    return songs.fold(
      Duration.zero,
      (total, song) => total + song.duration,
    );
  }
  
  // Format the total duration as HH:MM:SS
  String get formattedTotalDuration {
    final hours = totalDuration.inHours;
    final minutes = totalDuration.inMinutes.remainder(60);
    final seconds = totalDuration.inSeconds.remainder(60);
    
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else {
      return '${minutes}m ${seconds}s';
    }
  }
  
  // Get the number of songs in the playlist
  int get songCount => songs.length;
}