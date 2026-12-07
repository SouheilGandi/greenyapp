import 'package:flutter/material.dart';
import 'package:greenyapp/shared/core/constants/app_colors.dart';

enum Type { connection, operation }

class StatusOperations extends StatelessWidget {
  final Type _type;
  final Color backgroundColor;
  final Color textColor;
  final IconData icon;
  final String text;
  final double height;
  final double borderRadius;
  final EdgeInsets padding;
  final TextStyle? textStyle;

  const StatusOperations({
    super.key,
    required Type type,
    required this.backgroundColor,
    required this.textColor,
    required this.icon,
    required this.text,
    this.height = 36.0,
    this.borderRadius = 20.0,
    this.padding = const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
    this.textStyle = const TextStyle(
      fontFamily: 'Roboto',
      fontSize: 12.0,
      fontWeight: FontWeight.w400,
    ),
  }) : _type = type;

  factory StatusOperations.connection({
    Key? key,
    required bool isConnected,
    Color? connectedColor,
    Color? disconnectedColor,
    double height = 36.0,
    double borderRadius = 20.0,
    EdgeInsets? padding,
    TextStyle? textStyle,
  }) {
    final Color bgColor =
        isConnected
            ? connectedColor ?? AppColors.connectedColor
            : disconnectedColor ?? AppColors.disconnectedColor;

    return StatusOperations(
      key: key,
      type: Type.connection,
      backgroundColor: bgColor,
      textColor: Colors.black,
      icon: Icons.circle,
      text: isConnected ? 'Connected' : 'Disconnected',
      height: height,
      borderRadius: borderRadius,
      padding:
          padding ??
          const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      textStyle: textStyle,
    );
  }

  factory StatusOperations.operation({
    Key? key,
    required String mode,
    Color? autopilotColor,
    Color? manualColor,
    double height = 36.0,
    double borderRadius = 20.0,
    EdgeInsets? padding,
    TextStyle? textStyle,
  }) {
    final String normalized = mode.toLowerCase();

    final Color bgColor =
        normalized == 'autopilot'
            ? autopilotColor ?? AppColors.autopilotColor
            : manualColor ?? AppColors.manualColor;

    final IconData modeIcon = _getIconForMode(mode);

    final String label =
        normalized == 'autopilot'
            ? 'Autopilot'
            : normalized == 'manual'
            ? 'Manual'
            : mode;

    return StatusOperations(
      key: key,
      type: Type.operation,
      backgroundColor: bgColor,
      textColor: Colors.black,
      icon: modeIcon,
      text: label,
      height: height,
      borderRadius: borderRadius,
      padding:
          padding ??
          const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      textStyle: textStyle,
    );
  }

  static IconData _getIconForMode(String mode) {
    final String normalizedMode = mode.toLowerCase();

    if (normalizedMode == 'autopilot') {
      return Icons.auto_awesome;
    } else if (normalizedMode == 'manual') {
      return Icons.touch_app_outlined;
    } else if (normalizedMode.contains('auto')) {
      return Icons.auto_awesome;
    } else {
      return Icons.settings;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isConnection = _type == Type.connection;
    final double iconSize = isConnection ? 10.0 : 16.0;
    final Color iconColor = isConnection ? textColor : Colors.black54;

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
          Icon(icon, size: iconSize, color: iconColor),
          const SizedBox(width: 8.0),
          Text(
            text,
            style:
                textStyle?.copyWith(color: textColor) ??
                TextStyle(color: textColor),
          ),
        ],
      ),
    );
  }
}
