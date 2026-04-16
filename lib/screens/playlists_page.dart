import 'package:flutter/material.dart';

class PlaylistsPage extends StatelessWidget {
  const PlaylistsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Sample playlist data - in a real app, this would come from a database or API
    final List<Map<String, dynamic>> playlists = [
      {
        'name': 'Classic Rock Hits',
        'description': 'The greatest classic rock songs of all time',
        'songCount': 42,
        'image': 'classic_rock.jpg',
      },
      {
        'name': 'Metal Mayhem',
        'description': 'Heavy metal tracks to get your blood pumping',
        'songCount': 35,
        'image': 'metal.jpg',
      },
      {
        'name': 'Rock Ballads',
        'description': 'Slow rock songs for a mellow mood',
        'songCount': 28,
        'image': 'ballads.jpg',
      },
      {
        'name': 'Alternative Rock',
        'description': 'The best alternative rock tracks',
        'songCount': 31,
        'image': 'alternative.jpg',
      },
      {
        'name': 'Rock Legends',
        'description': 'Songs from the greatest rock bands of all time',
        'songCount': 50,
        'image': 'legends.jpg',
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Playlists'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // TODO: Implement search functionality
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Featured playlist
          Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey[900],
              image: const DecorationImage(
                image: AssetImage('assets/images/featured_playlist.jpg'),
                fit: BoxFit.cover,
                opacity: 0.5,
              ),
            ),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.8),
                  ],
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'FEATURED PLAYLIST',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'This Week\'s Top Rock Hits',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFEB0100),
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      // TODO: Navigate to featured playlist
                    },
                    child: const Text('PLAY NOW'),
                  ),
                ],
              ),
            ),
          ),
          
          // Playlists list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: playlists.length,
              itemBuilder: (context, index) {
                final playlist = playlists[index];
                return Card(
                  color: Colors.grey[850],
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.grey[800],
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Icon(Icons.music_note, size: 30),
                    ),
                    title: Text(
                      playlist['name'],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(playlist['description']),
                        const SizedBox(height: 8),
                        Text('${playlist['songCount']} songs'),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.play_circle_filled, size: 40),
                      color: Colors.red[700],
                      onPressed: () {
                        // TODO: Play playlist
                      },
                    ),
                    isThreeLine: true,
                    onTap: () {
                      // TODO: Navigate to playlist detail
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFEB0100),
        onPressed: () {
          // TODO: Create new playlist
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}