import 'package:flutter/material.dart';

class AlertEmptyView extends StatelessWidget {
  const AlertEmptyView({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'No active alerts 🎉',
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }
}
