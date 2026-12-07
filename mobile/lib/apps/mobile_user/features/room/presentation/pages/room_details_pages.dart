// lib/features/roomdetails/room_details_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:greenyapp/apps/mobile_user/widgets/app_bar/app_bar.dart';
import 'package:greenyapp/apps/mobile_user/features/room/presentation/tabs/room/room_tab_bar.dart';
import 'package:greenyapp/apps/mobile_user/features/action/presentation/pages/actions_tab.dart';

import 'package:greenyapp/apps/mobile_user/features/room/presentation/bloc/monitoring/monitoring_bloc.dart';
import 'package:greenyapp/apps/mobile_user/features/room/presentation/tabs/monitoring/monitoring_screen.dart';

import 'package:greenyapp/apps/mobile_user/features/threshold/presentation/bloc/threshold_bloc.dart';
import 'package:greenyapp/apps/mobile_user/features/threshold/presentation/bloc/threshold_event.dart';
import 'package:greenyapp/apps/mobile_user/features/threshold/presentation/pages/thresholds_tab.dart';

import 'package:greenyapp/apps/mobile_user/features/alerts/presentation/pages/alert/alert_tab.dart';

import 'package:greenyapp/apps/mobile_user/features/room/presentation/widgets/room/room_header.dart';

class RoomDetailsPage extends StatefulWidget {
  final String roomId;
  final int initialTab;
  const RoomDetailsPage({super.key, required this.roomId, this.initialTab = 0});

  @override
  State<RoomDetailsPage> createState() => _RoomDetailsPageState();
}

class _RoomDetailsPageState extends State<RoomDetailsPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();

    _tabController = TabController(
      length: 4,
      vsync: this,
      initialIndex: widget.initialTab,
    );

    // fire up live streams once
    context.read<MonitoringBloc>().add(StartMonitoring(widget.roomId));
    context.read<ThresholdBloc>().add(ThresholdsStarted(widget.roomId));
    // If you have an AlertsBloc that also streams, start it here too.
    // context.read<AlertsBloc>().add(AlertsStarted(widget.roomId));
  }

  @override
  void dispose() {
    // stop live stream when we leave the page
    // context.read<MonitoringBloc>().add(const StopMonitoring());
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar('Room Details'),
      body: BlocBuilder<MonitoringBloc, MonitoringState>(
        builder: (_, state) {
          // 0️⃣ loading / error gates
          if (state is MonitoringLoading || state is MonitoringInitial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is MonitoringError) {
            return Center(
              child: Text(
                state.message,
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          // 1️⃣ successful load – we have a Room snapshot
          final room = (state as MonitoringLoaded).room;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // header is rebuilt every time new Room arrives
              RoomHeader(room: room),

              RoomTabBarWidget(tabController: _tabController),

              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    /// The first tab pulls its UI directly from MonitoringBloc;
                    /// no extra BlocBuilder needed.
                    const MonitoringScreen(roomId: '' /* not used inside */),

                    ActionsTab(roomId: widget.roomId, room: room),

                    ThresholdsTabWidget(roomId: widget.roomId, room: room),

                    AlertTab(roomId: widget.roomId),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
