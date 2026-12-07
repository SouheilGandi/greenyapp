import 'package:flutter/material.dart';
import 'package:greenyapp/apps/web_admin/widgets/sidebar/admin_sidebar.dart';
import 'package:greenyapp/apps/web_admin/widgets/sidebar/sidebar_controller.dart';

class AdminLayout extends StatefulWidget {
  final Widget child;
  const AdminLayout({super.key, required this.child});

  @override
  State<AdminLayout> createState() => _AdminLayoutState();
}

class _AdminLayoutState extends State<AdminLayout> {
  // State for sidebar collapse
  bool _sidebarCollapsed = false;

  void _toggleSidebar() {
    setState(() {
      _sidebarCollapsed = !_sidebarCollapsed;
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isMobile = width < 600;
        final isTablet = width >= 600 && width < 900;

        // Mobile: Use Drawer
        if (isMobile) {
          return Scaffold(
            drawer: const Drawer(child: AdminSidebar(collapsed: false)),
            body: SidebarController(
              onToggle: null, // Drawer uses Scaffold.openDrawer
              isMobile: true,
              child: Builder(builder: (context) => widget.child),
            ),
          );
        }

        // Tablet/Desktop: Persistent sidebar
        // Tablet auto-collapses unless manually expanded
        final shouldCollapse = isTablet ? true : _sidebarCollapsed;

        return Scaffold(
          body: SidebarController(
            onToggle: _toggleSidebar,
            isMobile: false,
            child: Row(
              children: [
                AdminSidebar(
                  collapsed: shouldCollapse,
                  onToggle: _toggleSidebar,
                ),
                const VerticalDivider(width: 1),
                Expanded(child: widget.child),
              ],
            ),
          ),
        );
      },
    );
  }
}
