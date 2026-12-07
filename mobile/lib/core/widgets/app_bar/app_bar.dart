import 'package:flutter/material.dart';
import 'package:greenyapp/core/constants/app_colors.dart';

PreferredSizeWidget customAppBar() {
  return AppBar(
    title: const Text(
      'Greeny',
      style: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        fontFamily: 'Roboto',
        color: Colors.white,
        letterSpacing: 1,
        shadows: [
          Shadow(
            color: Colors.black,
            offset: Offset(0, 2.5),
            blurRadius: 4,
          ),
        ],
      ),
    ),
    backgroundColor: AppColors.primaryColor,
    elevation: 8.0,
    centerTitle: true,
  );
}
