import 'package:flutter/material.dart';
import 'package:panda_budget_tracker/screens/dashboard_screen.dart';
import 'package:panda_budget_tracker/screens/profile_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.username});

  final String username;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(username: widget.username),
      ProfileScreen(username: widget.username),
    ];

    return Scaffold(
      body: pages[_currentIndex],
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.black,
        indicatorColor: Colors.white,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        selectedIndex: _currentIndex,
        onDestinationSelected: (value) => setState(() => _currentIndex = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined, color: Colors.white),
            selectedIcon: Icon(Icons.dashboard_rounded, color: Colors.black),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded, color: Colors.white),
            selectedIcon: Icon(Icons.person_rounded, color: Colors.black),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
