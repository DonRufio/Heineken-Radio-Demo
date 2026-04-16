import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/navigation_service.dart';

class MainAppScreen extends StatelessWidget {
  const MainAppScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<NavigationService>(
      builder: (context, navigationService, child) {
        return Scaffold(
          body: Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/bg2.jpg'),
                fit: BoxFit.cover,
              ),
            ),
            child: navigationService.currentScreen,
          ),
          bottomNavigationBar: BottomNavigationBar(
            backgroundColor: Colors.grey[900],
            selectedItemColor: const Color(0xFF27824D),
            unselectedItemColor: Colors.grey,
            currentIndex: navigationService.currentIndex,
            onTap: (index) => navigationService.navigateTo(index),
            type: BottomNavigationBarType.fixed, // Required for more than 3 items
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.radio),
                label: 'Listen Live',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.history),
                label: 'History',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.event),
                label: 'Gigs',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.business),
                label: 'Sponsors',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.contact_mail),
                label: 'Connect',
              ),
            ],
          ),
        );
      },
    );
  }
}