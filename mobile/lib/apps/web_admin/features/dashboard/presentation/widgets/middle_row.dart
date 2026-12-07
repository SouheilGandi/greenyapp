import 'package:flutter/material.dart';
import 'package:greenyapp/apps/web_admin/features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:greenyapp/apps/web_admin/features/dashboard/presentation/widgets/active_alerts.dart';
import 'package:greenyapp/apps/web_admin/features/dashboard/presentation/widgets/rooms_overview.dart';

class MiddleRow extends StatelessWidget {
  final DashboardState state;
  const MiddleRow({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    // Build room table card
    final roomsCard = Card(
      elevation: 0,
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: RoomsOverviewTable(rooms: state.rooms),
      ),
    );

    // Build alerts card
    final alertsCard = Card(
      elevation: 0,
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: ActiveAlertsList(alerts: state.activeAlerts),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        // Stack vertically on tablets and mobile (< 900px)
        if (width < 900) {
          return Column(
            children: [
              roomsCard,
              const SizedBox(height: 16),
              alertsCard,
            ],
          );
        }

        // Two-column layout on desktop (>= 900px)
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 2, child: roomsCard),
            const SizedBox(width: 16),
            Expanded(flex: 1, child: alertsCard),
          ],
        );
      },
    );
  }
}
