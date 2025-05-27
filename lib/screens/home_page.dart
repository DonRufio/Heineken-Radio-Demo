import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/audio_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  @override
  void initState() {
    super.initState();
    // We don't auto-play as browsers require user interaction first
    // The user will need to press the play button to start playback
  }

  @override
  void dispose() {
    // No need to dispose AudioService here as it's managed by Provider
    // and will be disposed when the app is closed
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Listen Live'),
        centerTitle: true,
      ),
      body: Consumer<AudioService>(
        builder: (context, audioService, child) {
          return Container(
            // Apply background image to the entire screen
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/bg2.jpg'),
                fit: BoxFit.cover,
              ),
            ),
            child: Column(
              children: [
                // Player section (upper 4/5 of screen)
                Expanded(
                  flex: 4, // Increased from 2 to 4 to take more screen space
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.7), // Semi-transparent overlay for better readability
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        children: [
                          // Removed "THE ROCK RADIO" heading to give more space to artwork
                          
                          // Album art (shows artwork or placeholder in a perfect square)
                          // Make it larger by giving it more space in the layout
                          Expanded(
                            flex: 4, // Increased flex to make artwork even larger
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                // Calculate the size of the square based on the width
                                // This ensures it stays square and maximizes available width
                                final size = constraints.maxWidth;
                                
                                return Center(
                                  child: AspectRatio(
                                    aspectRatio: 1.0, // Force 1:1 aspect ratio (square)
                                    child: Container(
                                      width: size,
                                      height: size,
                                      decoration: BoxDecoration(
                                        color: Colors.grey[800],
                                        borderRadius: BorderRadius.circular(8),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.3),
                                            spreadRadius: 2,
                                            blurRadius: 5,
                                            offset: const Offset(0, 3),
                                          ),
                                        ],
                                      ),
                                      child: audioService.isLoadingArtwork
                                        ? const Center(
                                            child: CircularProgressIndicator(
                                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white70),
                                            ),
                                          )
                                        : audioService.currentArtworkUrl.isNotEmpty
                                          ? ClipRRect(
                                              borderRadius: BorderRadius.circular(8),
                                              child: Image.network(
                                                audioService.currentArtworkUrl,
                                                fit: BoxFit.cover,
                                                width: size,
                                                height: size,
                                                errorBuilder: (context, error, stackTrace) {
                                                  return const Center(
                                                    child: Icon(
                                                      Icons.album,
                                                      size: 120,
                                                      color: Colors.white70,
                                                    ),
                                                  );
                                                },
                                                loadingBuilder: (context, child, loadingProgress) {
                                                  if (loadingProgress == null) return child;
                                                  return Center(
                                                    child: CircularProgressIndicator(
                                                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.white70),
                                                      value: loadingProgress.expectedTotalBytes != null
                                                          ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                                                          : null,
                                                    ),
                                                  );
                                                },
                                              ),
                                            )
                                          : const Center(
                                              child: Icon(
                                                Icons.album,
                                                size: 120,
                                                color: Colors.white70,
                                              ),
                                            ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          
                          const SizedBox(height: 20),
                          
                          // Song title
                          Text(
                            audioService.currentSongTitle,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          
                          const SizedBox(height: 8),
                          
                          // Artist name
                          Text(
                            audioService.currentArtistName.isNotEmpty
                                ? audioService.currentArtistName
                                : 'The Rock Radio',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey[400],
                            ),
                          ),
                          
                          const SizedBox(height: 20),
                          
                          // Playback controls and volume in a single row
                          // This ensures they take up the same width as the artwork
                          LayoutBuilder(
                            builder: (context, constraints) {
                              return SizedBox(
                                width: constraints.maxWidth,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    // Play/Stop button
                                    FloatingActionButton(
                                      backgroundColor: Colors.red[700],
                                      onPressed: () {
                                        audioService.togglePlay();
                                      },
                                      child: Icon(
                                        audioService.isPlaying ? Icons.stop : Icons.play_arrow,
                                        size: 36,
                                      ),
                                    ),
                                    
                                    // Volume control
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                        child: Row(
                                          children: [
                                            const Icon(Icons.volume_down, size: 20),
                                            Expanded(
                                              child: Slider(
                                                value: audioService.volume,
                                                activeColor: Colors.red[700],
                                                inactiveColor: Colors.grey[600],
                                                onChanged: (newValue) {
                                                  audioService.setVolume(newValue);
                                                },
                                              ),
                                            ),
                                            const Icon(Icons.volume_up, size: 20),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                
                // Reserved space for future use (bottom 1/5 of screen)
                Expanded(
                  flex: 1, // Reduced from flex: 1 in a 1:2 ratio to flex: 1 in a 1:4 ratio
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.7), // Semi-transparent overlay for better readability
                    ),
                    child: const Center(
                      child: Text(
                        'Reserved for future content',
                        style: TextStyle(color: Colors.white54),
                      ),
                    ),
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