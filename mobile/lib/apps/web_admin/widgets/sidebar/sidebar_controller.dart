import 'package:flutter/material.dart';

/// Provides access to sidebar toggle functionality throughout the admin layout
class SidebarController extends InheritedWidget {
  final VoidCallback? onToggle;
  final bool isMobile;

  const SidebarController({
    super.key,
    required this.onToggle,
    required this.isMobile,
    required super.child,
  });

  /// Get the sidebar controller from the widget tree
  static SidebarController? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<SidebarController>();
  }

  /// Get the sidebar controller from the widget tree (throws if not found)
  static SidebarController of(BuildContext context) {
    final controller = maybeOf(context);
    assert(controller != null, 'SidebarController not found in context');
    return controller!;
  }

  @override
  bool updateShouldNotify(SidebarController oldWidget) {
    return onToggle != oldWidget.onToggle || isMobile != oldWidget.isMobile;
  }
}
