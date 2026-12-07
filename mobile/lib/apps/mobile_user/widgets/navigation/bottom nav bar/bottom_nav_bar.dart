import 'package:flutter/material.dart';
import 'package:greenyapp/shared/core/constants/app_colors.dart';

class BottomNavBar extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: widget.currentIndex,
      onTap: widget.onTap,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
        BottomNavigationBarItem(
          icon: Icon(Icons.camera_enhance_rounded),
          label: 'GreenAI',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.circle_notifications_rounded),
          label: 'Notifications',
        ),
      ],
      selectedItemColor: AppColors.primaryColor, // Light green color
      unselectedItemColor: Colors.black,
      showUnselectedLabels: true,
      type: BottomNavigationBarType.fixed,
      backgroundColor: Colors.white,
      elevation: 12.0,
    );
  }
}
