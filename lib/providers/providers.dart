import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/audio_service.dart';
import '../services/navigation_service.dart';
import '../services/data_service.dart';
import '../services/history_service.dart';
import '../services/carousel_service.dart';

class AppProviders extends StatelessWidget {
  final Widget child;
  
  const AppProviders({Key? key, required this.child}) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AudioService()),
        ChangeNotifierProvider(create: (_) => NavigationService()),
        ChangeNotifierProvider(create: (_) => DataService()),
        ChangeNotifierProvider(create: (_) => HistoryService()),
        ChangeNotifierProvider(create: (_) => CarouselService()),
        // Add more providers here as needed
      ],
      child: child,
    );
  }
}