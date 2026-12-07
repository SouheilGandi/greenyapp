import 'package:flutter/material.dart';

/// A widget that builds different layouts based on screen size
class ResponsiveBuilder extends StatelessWidget {
  /// Layout for mobile screens (< 600px)
  final Widget mobile;

  /// Optional layout for tablet screens (600-1200px)
  /// If null, will use desktop layout for tablet sizes
  final Widget? tablet;

  /// Layout for desktop screens (>= 1200px)
  final Widget desktop;

  const ResponsiveBuilder({
    super.key,
    required this.mobile,
    this.tablet,
    required this.desktop,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 1200) {
          return desktop;
        } else if (constraints.maxWidth >= 600 && tablet != null) {
          return tablet!;
        } else if (constraints.maxWidth >= 600) {
          return desktop; // Fallback to desktop if no tablet layout provided
        } else {
          return mobile;
        }
      },
    );
  }
}
