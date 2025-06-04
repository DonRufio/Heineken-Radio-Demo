import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../services/audio_service.dart';
import '../services/navigation_service.dart';
import '../services/data_service.dart';
import '../services/history_service.dart';
import '../services/carousel_service.dart';
import '../services/gigs_service.dart';
import '../services/sponsors_service.dart';

class AppProviders extends StatelessWidget {
  final Widget child;
  
  const AppProviders({Key? key, required this.child}) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    // Configure CachedNetworkImage for better performance
    CachedNetworkImage.logLevel = CacheManagerLogLevel.none;
    
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AudioService()),
        ChangeNotifierProvider(create: (_) => NavigationService()),
        ChangeNotifierProvider(create: (_) => DataService()),
        ChangeNotifierProvider(create: (_) => HistoryService()),
        ChangeNotifierProvider(create: (context) {
          // Create carousel service
          final service = CarouselService();
          // Pre-warm the cache after the first frame
          WidgetsBinding.instance.addPostFrameCallback((_) {
            service.preloadAllImages(context);
          });
          return service;
        }),
        ChangeNotifierProvider(create: (_) => GigsService()),
        ChangeNotifierProvider(create: (context) {
          // Create sponsors service
          final service = SponsorsService();
          // Pre-warm the cache after the first frame
          WidgetsBinding.instance.addPostFrameCallback((_) {
            service.preloadAllImages(context);
          });
          return service;
        }),
        // Add more providers here as needed
      ],
      child: child,
    );
  }
}