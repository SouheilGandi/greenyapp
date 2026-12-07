// climate_metrics.dart
import 'package:flutter/material.dart';
import 'package:greenyapp/apps/mobile_user/features/room/data/models/monitoring.dart';
import 'metric_tile.dart';

class ClimateMetrics extends StatelessWidget {
  final Monitoring monitoring;
  final List<String> sensors;
  const ClimateMetrics({
    super.key,
    required this.monitoring,
    required this.sensors,
  });

  @override
  Widget build(BuildContext context) {
    return MetricTileGrid(monitoring: monitoring, sensors: sensors);
  }
}
