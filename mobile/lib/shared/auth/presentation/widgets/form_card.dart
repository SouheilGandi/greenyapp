import 'package:flutter/material.dart';

class FormCard extends StatelessWidget {
  final Widget content;
  final double width;
  final EdgeInsetsGeometry padding;
  final double borderRadius;

  const FormCard({
    super.key,
    required this.content,
    this.width = double.infinity,
    this.padding = const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
    this.borderRadius = 16.0,
  });

  @override
  Widget build(BuildContext context) {
    // Card with subtle shadow and rounded corners to match your UI
    return Center(
      child: Container(
        width: width,
        margin: const EdgeInsets.symmetric(horizontal: 20.0),
        padding: padding,
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .08),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: content,
      ),
    );
  }
}
