import 'package:flutter/material.dart';
import 'package:golden_kennel/pages/appointments.dart';

import 'package:golden_kennel/pages/home_page.dart';
import 'package:golden_kennel/pages/store.dart';
import 'package:golden_kennel/pages/profile_page.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  Widget _getPage(int index) {
    switch (index) {
      case 0:
        return  HomePage();
      case 1:
        return const AppointmentsPage();
      case 2:
        return const StorePage();
      case 3:
        return const ProfilePage();
      default:
        return const HomePage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: BottomNavigationBar(
        selectedItemColor: Colors.purple,
        unselectedItemColor: Colors.grey,
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add),
            label: 'Add Appointment',
          ),
            BottomNavigationBarItem(
            icon: Icon(Icons.store),
            label: 'Store',
            ),
            BottomNavigationBarItem(
            icon: Icon(Icons.pets),
            label: 'Profile',
          ),
        ],
      ),
      body: _getPage(_currentIndex), 
    );
  }
}
