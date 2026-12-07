import 'package:flutter/material.dart';
import 'package:greenyapp/shared/core/constants/app_colors.dart';

class GreenButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final double? width;
  final double height;
  final double fontSize;
  final FontWeight fontWeight;

  const GreenButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.width,
    this.height = 50,
    this.fontSize = 18,
    this.fontWeight = FontWeight.w500,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: SizedBox(
        width: width ?? double.infinity,
        height: height,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            elevation: 10,
          ),
          child: Text(
            text,
            style: TextStyle(
              fontSize: fontSize,
              fontFamily: 'Roboto',
              fontWeight: fontWeight,
              color: Colors.white,
              letterSpacing: 2.5,
            ),
          ),
        ),
      ),
    );
  }
}
