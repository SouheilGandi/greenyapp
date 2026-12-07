import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenyapp/shared/core/di/service_locator.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/presentation/bloc/alerts/alerts_bloc.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/presentation/widgets/alert/alert_card.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/presentation/widgets/alert/alert_empty_view.dart';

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
                itemBuilder:
                    (_, i) => Column(
                      children: [
                        Divider(height: 15),
                        AlertCard(alert: alerts[i]),
                      ],
                    ),
              ),
              AlertsError(:final message) => Center(child: Text(message)),
            },
      ),
    );
  }
}
