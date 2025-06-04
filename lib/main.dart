import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'screens/main_app_screen.dart';
import 'providers/providers.dart';

void main() {
  runApp(
    const AppProviders(
      child: RockRadioApp(),
    ),
  );
}

class RockRadioApp extends StatelessWidget {
  const RockRadioApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'The Rock Radio',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.black,
        primaryColor: const Color(0xFFEB0100),
        colorScheme: ColorScheme.dark(
          primary: const Color(0xFFEB0100),
          secondary: const Color(0xFFEB0100),
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Colors.white),
          bodyMedium: TextStyle(color: Colors.white),
          titleLarge: TextStyle(color: Colors.white),
          titleMedium: TextStyle(color: Colors.white),
          titleSmall: TextStyle(color: Colors.white),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: const Color(0xFFEB0100),
          foregroundColor: Colors.white,
        ),
      ),
      home: const MainAppScreen(),
    );
  }
}