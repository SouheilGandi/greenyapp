import 'package:flutter/material.dart';

class RoomTabBarWidget extends StatelessWidget {
  final TabController tabController;

  const RoomTabBarWidget({super.key, required this.tabController});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      elevation: 2,
      color: theme.colorScheme.surface,
      child: TabBar(
        controller: tabController,
        labelColor: theme.colorScheme.primary,
        unselectedLabelColor: theme.hintColor,
        indicatorColor: theme.colorScheme.primary,
        indicatorWeight: 3,
        tabs: const [
          Tab(icon: Icon(Icons.show_chart_rounded), text: 'Monitoring'),
          Tab(icon: Icon(Icons.settings_remote), text: 'Actions'),
          Tab(icon: Icon(Icons.tune), text: 'Thresholds'),
          Tab(icon: Icon(Icons.warning_amber), text: 'Alerts'),
        ],
      ),
    );
  }
}
