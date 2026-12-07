import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenyapp/core/di/service_locator.dart';
import 'package:greenyapp/features/alerts/presentation/bloc/alerts_bloc.dart';
import 'package:greenyapp/features/alerts/presentation/widgets/alert_card.dart';
import 'package:greenyapp/features/alerts/presentation/widgets/alert_empty_view.dart';

class AlertTab extends StatelessWidget {
  const AlertTab({super.key, required this.roomId});
  final String roomId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AlertsBloc>()..add(AlertsStarted(roomId)),
      child: BlocBuilder<AlertsBloc, AlertsState>(
        builder:
            (_, state) => switch (state) {
              AlertsInitial() || AlertsLoading() => const Center(
                child: CircularProgressIndicator(),
              ),
              AlertsEmpty() => const AlertEmptyView(),
              AlertsLoaded(:final alerts) => ListView.builder(
                itemCount: alerts.length,
                itemBuilder: (_, i) => AlertCard(alert: alerts[i]),
              ),
              AlertsError(:final message) => Center(child: Text(message)),
            },
      ),
    );
  }
}
