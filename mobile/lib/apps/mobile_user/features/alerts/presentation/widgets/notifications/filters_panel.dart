import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/presentation/bloc/notifications/notifications_bloc.dart';
import 'package:greenyapp/apps/mobile_user/features/room/presentation/bloc/room/room_bloc.dart';
import 'package:greenyapp/apps/mobile_user/features/room/presentation/bloc/room/room_state.dart';

class FiltersPanel extends StatelessWidget {
  final List<String> rooms;
  const FiltersPanel({super.key, required this.rooms});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotificationsBloc, NotificationsState>(
      buildWhen:
          (p, c) =>
              p.mainFilter != c.mainFilter ||
              p.roomFilter != c.roomFilter ||
              p.timeFilter != c.timeFilter,
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: _mainFilterDropdown(context, state)),
                const SizedBox(width: 12),
                _timeButton(context, state),
              ],
            ),
            if (state.mainFilter == 'active' || state.mainFilter == 'resolved')
              const SizedBox(height: 12),
            if (state.mainFilter == 'active' || state.mainFilter == 'resolved')
              _roomDropdown(context, state),
          ],
        );
      },
    );
  }

  Widget _mainFilterDropdown(BuildContext context, NotificationsState state) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButton<String>(
        value: state.mainFilter,
        underline: const SizedBox.shrink(),
        isExpanded: true,
        items: const [
          DropdownMenuItem(value: 'all', child: Text('All')),
          DropdownMenuItem(value: 'resolved', child: Text('Resolved Alerts')),
          DropdownMenuItem(value: 'active', child: Text('Active Alerts')),
          DropdownMenuItem(value: 'messages', child: Text('Messages')),
        ],
        onChanged: (v) {
          if (v != null) {
            context.read<NotificationsBloc>().add(
              NotificationsMainFilterChanged(v),
            );
          }
        },
      ),
    );
  }

  Widget _roomDropdown(BuildContext context, NotificationsState state) {
    // read room names from RoomBloc
    final roomNameById = <String, String>{};
    final rbState = context.watch<RoomBloc>().state;
    if (rbState is RoomLoadSuccess) {
      for (final r in rbState.rooms) {
        try {
          final dynamic dr = r;
          final id = dr.roomId.toString();
          final name = (dr.name ?? id).toString();
          roomNameById[id] = name;
        } catch (_) {}
      }
    }
    final items = ['all', ...rooms]; // 'rooms' is your List<String> of IDs

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButton<String>(
        value: state.roomFilter,
        underline: const SizedBox.shrink(),
        isExpanded: true,
        items:
            items.map((id) {
              final label =
                  (id == 'all') ? 'All rooms' : (roomNameById[id] ?? id);
              return DropdownMenuItem(value: id, child: Text(label));
            }).toList(),
        onChanged: (v) {
          if (v != null) {
            context.read<NotificationsBloc>().add(
              NotificationsRoomFilterChanged(v),
            );
          }
        },
      ),
    );
  }

  Widget _timeButton(BuildContext context, NotificationsState state) {
    return InkWell(
      onTap: () => _openTimeDialog(context, state.timeFilter),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.access_time, size: 18),
            const SizedBox(width: 8),
            Text(_label(state.timeFilter)),
          ],
        ),
      ),
    );
  }

  Future<void> _openTimeDialog(BuildContext context, String current) async {
    final bloc = context.read<NotificationsBloc>();
    await showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) {
        Widget tile(String v, String title, String sub) => ListTile(
          title: Text(title),
          subtitle: Text(sub),
          trailing: current == v ? const Icon(Icons.check) : null,
          onTap: () {
            bloc.add(NotificationsTimeFilterChanged(v));
            Navigator.pop(context);
          },
        );
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              tile(
                'month',
                'All (last 30 days)',
                'Show items from the last month',
              ),
              tile('week', 'This week', 'Show items from the last 7 days'),
              tile('day', 'Today', 'Only today’s items'),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  String _label(String f) {
    switch (f) {
      case 'day':
        return 'Today';
      case 'week':
        return 'This week';
      default:
        return 'All (1 month)';
    }
  }
}
