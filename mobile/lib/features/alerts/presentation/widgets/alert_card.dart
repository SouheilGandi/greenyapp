import 'package:flutter/material.dart';
import 'package:greenyapp/features/alerts/data/models/alert_rt.dart';
import 'package:greenyapp/features/alerts/presentation/widgets/alert_status_badge.dart';
import 'package:intl/intl.dart';

class AlertCard extends StatelessWidget {
  final AlertRt alert;
  const AlertCard({super.key, required this.alert});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final df = DateFormat.Hm().format(alert.lastBreachAt);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      elevation: 2,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: _borderColor(context), width: 1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: AlertStatusBadge(level: alert.type),
        title: Text(
          alert.sensorName.toUpperCase(),
          style: theme.textTheme.titleSmall,
        ),
        subtitle: Text(alert.message),
        trailing: Text(df, style: theme.textTheme.labelSmall),
      ),
    );
  }

  Color _borderColor(BuildContext ctx) => switch (alert.type) {
    AlertRtLevel.warning => Colors.amber,
    AlertRtLevel.critical => Colors.red,
  };
}
