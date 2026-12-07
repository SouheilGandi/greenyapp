import 'package:flutter/material.dart';
import 'package:greenyapp/shared/core/constants/app_colors.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/data/models/alert_rt.dart';

class AlertStatusBadge extends StatelessWidget {
  const AlertStatusBadge({super.key, required this.level});
  final AlertRtLevel level;

  @override
  Widget build(BuildContext context) {
    final (bg, icon) = switch (level) {
      AlertRtLevel.warning => (AppColors.warningColor, Icons.warning_amber),
      AlertRtLevel.critical => (AppColors.criticalAlertColor, Icons.warning),
    };

    return CircleAvatar(
      backgroundColor: bg,
      child: Icon(icon, color: Colors.black87, size: 18),
    );
  }
}
