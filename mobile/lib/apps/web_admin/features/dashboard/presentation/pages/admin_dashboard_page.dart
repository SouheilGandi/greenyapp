import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:greenyapp/apps/web_admin/features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:greenyapp/apps/web_admin/features/dashboard/presentation/widgets/kpi_row.dart';
import 'package:greenyapp/apps/web_admin/features/dashboard/presentation/widgets/middle_row.dart';

import 'package:greenyapp/apps/web_admin/widgets/appbar/web_appbar.dart';
import 'package:greenyapp/apps/web_admin/widgets/sidebar/sidebar_controller.dart';
import 'package:greenyapp/shared/core/di/service_locator.dart' as di;

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Get sidebar controller from layout
    final sidebarController = SidebarController.maybeOf(context);

    return BlocProvider(
      create: (_) => di.sl<DashboardBloc>()..add(const DashboardStarted()),
      child: Scaffold(
        appBar: WebAppbar(
          title: 'Dashboard',
          onMenuPressed:
              sidebarController?.isMobile == true
                  ? () => Scaffold.of(context).openDrawer()
                  : sidebarController?.onToggle,
        ),
        body: const _DashboardBody(),
        backgroundColor: Colors.white,
      ),
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocBuilder<DashboardBloc, DashboardState>(
      builder: (context, state) {
        if (state.loading && state.summary == null) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.error != null && state.summary == null) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Failed to load dashboard',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  state.error!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed:
                      () => context.read<DashboardBloc>().add(
                        const DashboardRefreshed(),
                      ),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        final summary = state.summary;

        return LayoutBuilder(
          builder: (ctx, constraints) {
            final availableWidth = constraints.maxWidth;

            final contentWidth =
                availableWidth < 800
                    ? availableWidth
                    : availableWidth.clamp(0.0, 1400.0);

            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: contentWidth),
                child: RefreshIndicator(
                  onRefresh:
                      () async => context.read<DashboardBloc>().add(
                        const DashboardRefreshed(),
                      ),
                  child: Column(
                    children: [
                      if (summary != null)
                        KpiRow(summary: summary, loading: state.loading),
                      const SizedBox(height: 24),
                      MiddleRow(state: state),
                      const SizedBox(height: 24),
                      //todo charts/analytics
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
