import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:flutter_carousel_widget/flutter_carousel_widget.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:transparent_image/transparent_image.dart' show kTransparentImage;
import 'package:cached_network_image/cached_network_image.dart';
import '../services/audio_service.dart';
import '../services/carousel_service.dart';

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
    
    // Preload carousel images with improved caching
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final carouselService = Provider.of<CarouselService>(context, listen: false);
      // Use the dedicated preloading method
      carouselService.preloadAllImages(context);
    });
  }

  @override
  void dispose() {
    // No need to dispose AudioService here as it's managed by Provider
    // and will be disposed when the app is closed
    super.dispose();
  }
  
  // Build a single carousel item with optimized image loading
  Widget _buildCarouselItem(BuildContext context, CarouselItem item) {
    // Get carousel service to check preloaded status
    final carouselService = Provider.of<CarouselService>(context, listen: false);
    final bool isPreloaded = item.imageUrl.startsWith('http') ? 
        carouselService.isImagePreloaded(item.imageUrl) : true;
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 5.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8.0),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Image with optimized loading using CachedNetworkImage
            item.imageUrl.startsWith('http')
                ? CachedNetworkImage(
                    imageUrl: item.imageUrl,
                    fit: BoxFit.cover,
                    // Use memory cache for faster loading
                    memCacheWidth: MediaQuery.of(context).size.width.toInt(),
                    // Placeholder while loading
                    placeholder: (context, url) => Container(
                      color: Colors.black12,
                    ),
                    // Error widget if image fails to load
                    errorWidget: (context, url, error) => const Center(
                      child: Icon(
                        Icons.image_not_supported,
                        size: 50,
                        color: Colors.grey,
                      ),
                    ),
                    // Fast fade-in animation
                    fadeInDuration: const Duration(milliseconds: 100),
                    // Use disk cache for persistent storage
                    cacheKey: item.imageUrl,
                  )
                : Image.asset(
                    item.imageUrl,
                    fit: BoxFit.cover,
                  ),
            
            // Make the entire carousel item tappable if it has a link
            if (item.linkUrl != null)
              Positioned.fill(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () async {
                      if (item.linkUrl != null) {
                        final Uri url = Uri.parse(item.linkUrl!);
                        try {
                          if (await canLaunchUrl(url)) {
                            await launchUrl(url, mode: LaunchMode.externalApplication);
                          } else {
                            if (kDebugMode) {
                              print('Could not launch $url');
                            }
                          }
                        } catch (e) {
                          if (kDebugMode) {
                            print('Error launching URL: $e');
                          }
                        }
                      }
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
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
                
                // Dynamic image carousel (bottom 1/5 of screen)
                Expanded(
                  flex: 1, // Maintains 1:4 ratio with player section
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.7), // Semi-transparent overlay for better readability
                    ),
                    child: Consumer<CarouselService>(
                      builder: (context, carouselService, child) {
                        if (carouselService.isLoading) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                        
                        if (carouselService.error != null) {
                          return Center(
                            child: Text(
                              'Error loading carousel: ${carouselService.error}',
                              style: const TextStyle(color: Colors.red),
                            ),
                          );
                        }
                        
                        final items = carouselService.items;
                        
                        // Pre-build all carousel items
                        final carouselItems = items.map((item) => _buildCarouselItem(context, item)).toList();
                        
                        return FlutterCarousel(
                          items: carouselItems,
                          options: CarouselOptions(
                            height: double.infinity,
                            viewportFraction: 1.0,
                            enlargeCenterPage: false,
                            autoPlay: true,
                            autoPlayInterval: const Duration(seconds: 5),
                            autoPlayAnimationDuration: const Duration(milliseconds: 500), // Faster animation
                            autoPlayCurve: Curves.fastOutSlowIn,
                            enableInfiniteScroll: true,
                            showIndicator: false,
                            initialPage: 0,
                            padEnds: false,
                            pauseAutoPlayOnTouch: true,
                            // Optimize page changes
                            pageSnapping: true,
                          ),
                        );
                      },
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