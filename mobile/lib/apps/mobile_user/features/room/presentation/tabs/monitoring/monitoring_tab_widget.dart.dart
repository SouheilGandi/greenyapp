import 'package:flutter/material.dart';
import 'package:greenyapp/apps/mobile_user/features/room/presentation/widgets/monitoring/metrics/climate_metrics.dart';
import 'package:greenyapp/apps/mobile_user/features/room/presentation/widgets/monitoring/metrics/monitoring_section_header.dart';
import 'package:greenyapp/apps/mobile_user/features/room/presentation/widgets/monitoring/metrics/water_metrics.dart';
import 'package:greenyapp/apps/mobile_user/features/room/data/models/room.dart';

class MonitoringTabWidget extends StatelessWidget {
  final Room room;
  const MonitoringTabWidget({super.key, required this.room});

  @override
  Widget build(BuildContext context) {
    final monitoring = room.monitoring;
    final all = room.visibleSensors;
    final water = all.where((k) => k.startsWith('water_')).toList();
    final air = all.where((k) => k.startsWith('air_')).toList();
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MonitoringSectionHeader(title: 'Water'),
          const SizedBox(height: 8),
          WaterMetrics(monitoring: monitoring, sensors: water),
          const SizedBox(height: 20),
          MonitoringSectionHeader(title: 'Air'),
          const SizedBox(height: 8),
          ClimateMetrics(monitoring: monitoring, sensors: air),
        ],
      ),
    );
  }
}
