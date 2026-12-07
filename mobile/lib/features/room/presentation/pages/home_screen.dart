import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenyapp/core/widgets/app_bar/app_bar.dart';
import 'package:greenyapp/core/widgets/navigation/drawer/app_drawer.dart';
import 'package:greenyapp/features/room/presentation/bloc/room/room_bloc.dart';
import 'package:greenyapp/features/room/presentation/bloc/room/room_event.dart';
import 'package:greenyapp/features/room/presentation/bloc/room/room_state.dart';
import 'package:greenyapp/features/room/presentation/widgets/room/room_live_tile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // initial load
    context.read<RoomBloc>().add(LoadRooms());
  }

  Future<void> _onRefresh() async {
    // Dispatch a reload
    context.read<RoomBloc>().add(LoadRooms());
    await Future.delayed(const Duration(seconds: 1));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar(),
      drawer: const AppDrawer(),
      body: BlocBuilder<RoomBloc, RoomState>(
        builder: (context, state) {
          if (state is RoomLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is RoomLoadSuccess) {
            final rooms = state.rooms;
            return RefreshIndicator(
              onRefresh: _onRefresh,
              // ensure pull works even if list is short:
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: rooms.length,
                itemBuilder: (_, i) => RoomLiveTile(rooms[i]),
              ),
            );
          } else if (state is RoomLoadFailure) {
            return RefreshIndicator(
              onRefresh: _onRefresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Center(child: Text('Error: ${state.message}')),
                  ),
                ],
              ),
            );
          }
          // initial empty state: allow pull to trigger load
          return RefreshIndicator(
            onRefresh: _onRefresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [SizedBox(height: 200)],
            ),
          );
        },
      ),
    );
  }
}
