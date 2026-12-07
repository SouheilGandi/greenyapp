// lib/core/widgets/navigation/host_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenyapp/apps/mobile_user/widgets/navigation/bottom%20nav%20bar/bottom_nav_bar.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/presentation/pages/notifications/notification_screen.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/presentation/bloc/notifications/notifications_bloc.dart';
import 'package:greenyapp/apps/mobile_user/features/disease/presentation/pages/plant_selection_screen.dart';
import 'package:greenyapp/apps/mobile_user/features/room/presentation/bloc/room/room_bloc.dart';
import 'package:greenyapp/apps/mobile_user/features/room/presentation/bloc/room/room_state.dart';
import 'package:greenyapp/apps/mobile_user/features/room/presentation/pages/home_screen.dart';

class HostScreen extends StatefulWidget {
  const HostScreen({super.key});

  @override
  State<HostScreen> createState() => _HostScreenState();
}

class _HostScreenState extends State<HostScreen> {
  int _currentIndex = 0;

  List<String> _rooms = [];
  bool _roomsLoaded = false;

  StreamSubscription? _roomBlocSub;

  @override
  void initState() {
    super.initState();
    _attachRoomBlocListener();
  }

  void _attachRoomBlocListener() {
    final roomBloc = context.read<RoomBloc>();

    // If RoomBloc already has data, use it immediately
    final state = roomBloc.state;
    if (state is RoomLoadSuccess) {
      _updateRoomsFromRoomState(state);
    } else if (state is RoomLoadFailure) {
      // mark loaded (empty) so UI won't block forever
      setState(() {
        _rooms = <String>[];
        _roomsLoaded = true;
      });
      // still notify NotificationsBloc with empty list to avoid waiting
      context.read<NotificationsBloc>().add(NotificationsStarted(_rooms));
    }

    // Listen for future changes: when RoomLoadSuccess fires later, update
    _roomBlocSub = roomBloc.stream.listen((newState) {
      if (!mounted) return;
      if (newState is RoomLoadSuccess) {
        _updateRoomsFromRoomState(newState);
      } else if (newState is RoomLoadFailure) {
        setState(() {
          _rooms = <String>[];
          _roomsLoaded = true;
        });
        context.read<NotificationsBloc>().add(NotificationsStarted(_rooms));
      }
    });
  }

  void _updateRoomsFromRoomState(RoomLoadSuccess state) {
    // Defensive extraction of roomId from each domain room object
    final ids = <String>[];
    for (final r in state.rooms) {
      try {
        final dynamic dr = r;
        final id =
            (dr.roomId != null)
                ? dr.roomId.toString()
                : (dr.uid != null)
                ? dr.uid.toString()
                : dr.toString();
        ids.add(id);
      } catch (_) {
        ids.add(r.toString());
      }
    }

    // Update local UI state and notify notifications bloc
    setState(() {
      _rooms = ids;
      _roomsLoaded = true;
    });

    // Notify the single, app-level NotificationsBloc. It should cancel old subs and resubscribe.
    context.read<NotificationsBloc>().add(NotificationsStarted(_rooms));
  }

  void _onTabSelected(int index) {
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);
  }

  @override
  void dispose() {
    _roomBlocSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screens = <Widget>[
      const HomeScreen(),
      const PlantSelection(),
      _roomsLoaded
          ? NotificationsScreen(rooms: _rooms)
          : const Scaffold(body: Center(child: CircularProgressIndicator())),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: screens),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: _onTabSelected,
      ),
    );
  }
}
