import 'package:flutter/material.dart';
import '../screens/home_page.dart';
import '../screens/history_page.dart';
import '../screens/gigs_page.dart';
import '../screens/sponsors_page.dart';
import '../screens/connect_page.dart';

class NavigationService extends ChangeNotifier {
  int _currentIndex = 0;
  
  final List<Widget> _screens = [
    const HomePage(), // Listen Live
    const HistoryPage(), // History
    const GigsPage(), // Gigs
    const SponsorsPage(), // Sponsors
    const ConnectPage(), // Connect
  ];
  
  Widget get currentScreen => _screens[_currentIndex];
  int get currentIndex => _currentIndex;
  
  void navigateTo(int index) {
    if (index >= 0 && index < _screens.length && index != _currentIndex) {
      _currentIndex = index;
      notifyListeners();
    }
  }
}