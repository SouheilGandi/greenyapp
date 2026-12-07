import 'package:flutter/material.dart';
import 'package:greenyapp/features/room/presentation/widgets/monitoring/metrics/climate_metrics.dart';
import 'package:greenyapp/features/room/presentation/widgets/monitoring/metrics/monitoring_section_header.dart';
import 'package:greenyapp/features/room/presentation/widgets/monitoring/metrics/water_metrics.dart';
import 'package:greenyapp/features/room/data/models/room.dart';

class MonitoringTabWidget extends StatelessWidget {
  final Room room;
  const MonitoringTabWidget({super.key, required this.room});

  @override
  Widget build(BuildContext context) {
    final monitoring = room.monitoring;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MonitoringSectionHeader(title: 'Water', alerts: room.criticalAlerts),
          const SizedBox(height: 8),
          WaterMetrics(monitoring: monitoring),
          const SizedBox(height: 20),
          MonitoringSectionHeader(title: 'Air', alerts: room.warnings),
          const SizedBox(height: 8),
          ClimateMetrics(monitoring: monitoring),
        ],
      ),
    );
  }
}
