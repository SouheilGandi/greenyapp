import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenyapp/apps/mobile_user/widgets/app_bar/app_bar.dart';
import 'package:greenyapp/apps/mobile_user/widgets/navigation/drawer/app_drawer.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/domain/entities/alert_dto.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/presentation/bloc/notifications/notifications_bloc.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/presentation/widgets/notifications/filters_panel.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/presentation/widgets/notifications/notification_list.dart';
import 'notification_detail_page.dart';

class NotificationsScreen extends StatelessWidget {
  final List<String> rooms;
  const NotificationsScreen({super.key, required this.rooms});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar('Notifications'),
      drawer: AppDrawer(),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: FiltersPanel(rooms: rooms),
          ),
          _seenTools(),
          _countsBar(),
          const Divider(height: 1),
          Expanded(
            child: BlocBuilder<NotificationsBloc, NotificationsState>(
              builder: (context, state) {
                if (state.loading) {
                  return const Center(child: CircularProgressIndicator());
                }
                final visible = _computeVisible(state);
                return RefreshIndicator(
                  onRefresh:
                      () async => context.read<NotificationsBloc>().add(
                        const NotificationsRefreshRequested(),
                      ),
                  child: NotificationList(
                    items: visible,
                    onOpen:
                        (p) => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => NotificationDetailPage(alert: p),
                          ),
                        ),
                    onToggleSeen:
                        (p) => context.read<NotificationsBloc>().add(
                          NotificationsToggleSeen(
                            roomId: p.roomId,
                            sensorName: p.sensorName,
                            seen: !p.seen,
                          ),
                        ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _countsBar() {
    return BlocBuilder<NotificationsBloc, NotificationsState>(
      builder: (context, state) {
        final visible = _computeVisible(state);
        final active = visible.where((e) => e.status == 'active').length;
        final resolved = visible.where((e) => e.status == 'resolved').length;
        final unseen = visible.where((e) => !e.seen).length;

        Widget pill(Color c, String label, int n) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: c.withValues(alpha: .1),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: c.withValues(alpha: .2)),
          ),
          child: Text(
            '$label: $n',
            style: TextStyle(color: c, fontWeight: FontWeight.w600),
          ),
        );

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              pill(Colors.red, 'Active', active),
              const SizedBox(width: 20),
              pill(Colors.green, 'Resolved', resolved),
              const SizedBox(width: 20),
              pill(Colors.blueGrey, 'Unseen', unseen),
            ],
          ),
        );
      },
    );
  }

  List<AlertDto> _computeVisible(NotificationsState state) {
    List<AlertDto> list;
    switch (state.mainFilter) {
      case 'active':
        list = List.of(state.activeAlerts);
        // Active → sort by last breach (most recent activity)
        list.sort((a, b) => b.lastBreachAt.compareTo(a.lastBreachAt));
        break;
      case 'resolved':
        list = List.of(state.history);
        // Resolved → sort by resolvedAt, fallback to lastBreachAt
        int cmp(AlertDto a, AlertDto b) {
          DateTime refA = a.resolvedAt ?? a.lastBreachAt;
          DateTime refB = b.resolvedAt ?? b.lastBreachAt;
          return refB.compareTo(refA);
        }
        list.sort(cmp);
        break;
      case 'messages':
        list = const [];
        break;
      case 'all':
      default:
        list = [...state.activeAlerts, ...state.history];
        list.sort((a, b) {
          final aRef = a.resolvedAt ?? a.lastBreachAt;
          final bRef = b.resolvedAt ?? b.lastBreachAt;
          return bRef.compareTo(aRef);
        });
    }
    if (state.roomFilter != 'all') {
      list = list.where((l) => l.roomId == state.roomFilter).toList();
    }
    if (state.onlyUnseen) {
      list = list.where((l) => !l.seen).toList();
    }
    return list;
  }

  Widget _seenTools() {
    return BlocBuilder<NotificationsBloc, NotificationsState>(
      // rebuild when anything that changes the visible list or the toggle matters
      buildWhen:
          (p, c) =>
              p.onlyUnseen != c.onlyUnseen ||
              p.mainFilter != c.mainFilter ||
              p.roomFilter != c.roomFilter ||
              p.timeFilter != c.timeFilter ||
              p.activeAlerts != c.activeAlerts ||
              p.history != c.history,
      builder: (context, state) {
        final bloc = context.read<NotificationsBloc>();
        _computeVisible(state);

        return Padding(
          padding: const EdgeInsets.fromLTRB(45, 0, 45, 15),
          child: Column(
            children: [
              // -------- Card 1: Show only unseen ----------
              Container(
                width: double.infinity,
                height: 50,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.markunread, size: 20, color: Colors.green),
                    const SizedBox(width: 8),
                    const Text(
                      'Show only unseen',
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                      ),
                    ),
                    const Spacer(),
                    Switch(
                      value: state.onlyUnseen,
                      onChanged:
                          (v) => bloc.add(NotificationsOnlyUnseenChanged(v)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
