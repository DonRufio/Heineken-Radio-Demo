class Song {
  final String id;
  final String title;
  final String artist;
  final String album;
  final String coverImageUrl;
  final Duration duration;
  final String? streamUrl;
  
  Song({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.coverImageUrl,
    required this.duration,
    this.streamUrl,
  });
  
  // Factory constructor to create a Song from JSON data
  factory Song.fromJson(Map<String, dynamic> json) {
    return Song(
      id: json['id'] as String,
      title: json['title'] as String,
      artist: json['artist'] as String,
      album: json['album'] as String,
      coverImageUrl: json['coverImageUrl'] as String,
      duration: Duration(seconds: json['durationSeconds'] as int),
      streamUrl: json['streamUrl'] as String?,
    );
  }
  
  // Convert Song to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'artist': artist,
      'album': album,
      'coverImageUrl': coverImageUrl,
      'durationSeconds': duration.inSeconds,
      'streamUrl': streamUrl,
    };
  }
  
  // Format the duration as mm:ss
  String get formattedDuration {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}