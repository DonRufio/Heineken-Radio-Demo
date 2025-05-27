import 'package:flutter/material.dart';
import '../screens/home_page.dart';
import '../screens/history_page.dart';

class NavigationService extends ChangeNotifier {
  int _currentIndex = 0;
  
  final List<Widget> _screens = [
    const HomePage(), // Listen Live
    const HistoryPage(), // History
    const Center(child: Text('Gigs & News', style: TextStyle(fontSize: 24, color: Colors.white))),
    const Center(child: Text('Sponsors', style: TextStyle(fontSize: 24, color: Colors.white))),
    const Center(child: Text('Contact Us', style: TextStyle(fontSize: 24, color: Colors.white))),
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