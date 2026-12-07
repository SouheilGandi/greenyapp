import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenyapp/apps/mobile_user/features/room/presentation/tabs/monitoring/monitoring_tab_widget.dart.dart';
import '../../bloc/monitoring/monitoring_bloc.dart';

class MonitoringScreen extends StatelessWidget {
  final String roomId;
  const MonitoringScreen({super.key, required this.roomId});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MonitoringBloc, MonitoringState>(
      builder: (_, state) {
        if (state is MonitoringLoaded) {
          return MonitoringTabWidget(room: state.room);
        }
        if (state is MonitoringError) {
          return Center(child: Text(state.message));
        }
        // Loading / initial
        return const Center(child: CircularProgressIndicator());
      },
    );
  }
}
