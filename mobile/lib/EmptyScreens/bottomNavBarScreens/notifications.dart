import 'package:flutter/material.dart';
import 'package:greenyapp/core/widgets/app_bar/app_bar.dart';
import 'package:greenyapp/core/widgets/navigation/drawer/app_drawer.dart';

class Notifications extends StatefulWidget {
  const Notifications({super.key});

  @override
  State<Notifications> createState() => _NotificationsState();
}

class _NotificationsState extends State<Notifications> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar(),
      drawer: const AppDrawer(),
      body: Center(child: Text('Notifications')),
    );
  }
}
