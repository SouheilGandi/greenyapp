import 'package:flutter/material.dart';

class EmptyState extends StatelessWidget {
  final String title;
  final String? subtitle;
  final VoidCallback? onAction;
  final String actionLabel;
  const EmptyState({
    super.key,
    required this.title,
    this.subtitle,
    this.onAction,
    this.actionLabel = 'Create User',
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(subtitle!, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 16),
          if (onAction != null)
            FilledButton(onPressed: onAction, child: Text(actionLabel)),
        ],
      ),
    );
  }
}
