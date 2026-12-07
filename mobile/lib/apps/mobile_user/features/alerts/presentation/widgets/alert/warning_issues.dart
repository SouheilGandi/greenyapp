import 'package:flutter/material.dart';
import 'package:greenyapp/shared/core/constants/app_colors.dart';

enum Type { warning, critical }

class WarningIssues extends StatelessWidget {
  final Type type;
  final int count;
  final Color backgroundColor;
  final Color textColor;
  final IconData icon;
  final double height;
  final double borderRadius;
  final EdgeInsets padding;
  final TextStyle? textStyle;

  const WarningIssues({
    super.key,
    required this.type,
    required this.count,
    required this.backgroundColor,
    required this.textColor,
    required this.icon,
    this.height = 40.0,
    this.borderRadius = 4.0,
    this.padding = const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
    this.textStyle = const TextStyle(
      fontFamily: 'Roboto',
      fontSize: 12.0,
      fontWeight: FontWeight.w400,
    ),
  });

  factory WarningIssues.warning({
    Key? key,
    required int count,
    Color? backgroundColor,
    Color? textColor,
    double height = 40.0,
    double borderRadius = 8.0,
    EdgeInsets? padding,
    TextStyle? textStyle,
  }) {
    return WarningIssues(
      key: key,
      type: Type.warning,
      count: count,
      backgroundColor: backgroundColor ?? AppColors.warningColor,
      textColor: textColor ?? Colors.black,
      icon: Icons.warning_amber_rounded,
      height: height,
      borderRadius: borderRadius,
      padding:
          padding ??
          const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      textStyle: textStyle,
    );
  }

  factory WarningIssues.critical({
    Key? key,
    required int count,
    Color? backgroundColor,
    Color? textColor,
    double height = 40.0,
    double borderRadius = 8.0,
    EdgeInsets? padding,
    TextStyle? textStyle,
  }) {
    return WarningIssues(
      key: key,
      type: Type.critical,
      count: count,
      backgroundColor: backgroundColor ?? AppColors.criticalAlertColor,
      textColor: textColor ?? Colors.black,
      icon: Icons.error_outline,
      height: height,
      borderRadius: borderRadius,
      padding:
          padding ??
          const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      textStyle: textStyle,
    );
  }

  @override
  Widget build(BuildContext context) {
    final String issueText =
        type == Type.warning ? 'Warning(s)' : 'Critical Issue(s)';

    return Container(
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: textColor, size: 20),
          const SizedBox(width: 8.0),
          Text(
            '$count $issueText',
            style:
                textStyle?.copyWith(color: textColor) ??
                TextStyle(color: textColor),
          ),
        ],
      ),
    );
  }
}
