import 'package:flutter/material.dart';

import '../screens/bookings/bookings_screen.dart';
import '../screens/explore/explore_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/messages/messages_screen.dart';
import '../screens/profile/profile_screen.dart';
import 'app_bottom_nav_bar.dart';
import 'main_tab_controller.dart';

/// Top-level shell holding the five main tabs. Each tab keeps its own state
/// via IndexedStack so switching tabs doesn't rebuild/reset scroll position.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  static const _tabs = [
    HomeScreen(),
    ExploreScreen(),
    BookingsScreen(),
    MessagesScreen(),
    ProfileScreen(),
  ];

  void _goToTab(int index) => setState(() => _currentIndex = index);

  @override
  Widget build(BuildContext context) {
    return MainTabController(
      goToTab: _goToTab,
      child: Scaffold(
        body: IndexedStack(index: _currentIndex, children: _tabs),
        bottomNavigationBar: AppBottomNavBar(
          currentIndex: _currentIndex,
          onTap: _goToTab,
        ),
      ),
    );
  }
}
