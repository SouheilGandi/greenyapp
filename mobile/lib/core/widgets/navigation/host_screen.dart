import 'package:flutter/material.dart';
import 'package:greenyapp/EmptyScreens/bottomNavBarScreens/notifications.dart';
import 'package:greenyapp/core/widgets/navigation/bottom%20nav%20bar/bottom_nav_bar.dart';
import 'package:greenyapp/features/disease/presentation/pages/plant_selection_screen.dart';
import 'package:greenyapp/features/room/presentation/pages/home_screen.dart';

class HostScreen extends StatefulWidget {
  const HostScreen({super.key});

  @override
  State<HostScreen> createState() => _HostScreenState();
}

class _HostScreenState extends State<HostScreen> {
  int _currentIndex = 0;
  static const List<Widget> _screens = [
    HomeScreen(),
    PlantSelection(),
    Notifications(),
  ];

  void _onTabSelected(int index) {
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: _onTabSelected,
      ),
    );
  }
}
