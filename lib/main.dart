import 'package:flutter/material.dart';

import 'screens/splash_screen.dart';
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
      title: 'Heineken Radio',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.transparent,
        primaryColor: const Color(0xFFEB0100),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFEB0100),
          secondary: Color(0xFFEB0100),
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Colors.white),
          bodyMedium: TextStyle(color: Colors.white),
          titleLarge: TextStyle(color: Colors.white),
          titleMedium: TextStyle(color: Colors.white),
          titleSmall: TextStyle(color: Colors.white),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF27824D),
          foregroundColor: Colors.white,
        ),
      ),
      home: const SplashScreen(),
    );
  }
}