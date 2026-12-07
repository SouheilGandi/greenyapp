import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:greenyapp/apps/web_admin/features/web_auth/presentation/cubit/web_auth_cubit.dart';
import 'package:greenyapp/shared/core/constants/app_colors.dart';
import 'package:greenyapp/shared/core/constants/constants.dart';

class AdminSidebar extends StatelessWidget {
  final bool collapsed;
  final VoidCallback? onToggle;

  const AdminSidebar({super.key, this.collapsed = false, this.onToggle});

  @override
  Widget build(BuildContext context) {
    final route = GoRouterState.of(context).uri.path;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(2, 0),
          ),
        ],
      ),
      width: collapsed ? 72 : 220,
      child: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 16),

            // Logo Section
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child:
                  collapsed
                      ? Container(
                        key: const ValueKey('icon'),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.eco,
                          size: 28,
                          color: AppColors.primaryColor,
                        ),
                      )
                      : Padding(
                        key: const ValueKey('logo'),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Image.asset(
                          AppAssets.logowWithBorder,
                          height: 50,
                          filterQuality: FilterQuality.high,
                        ),
                      ),
            ),

            const SizedBox(height: 24),

            // Navigation Section Label
            if (!collapsed) ...[
              Divider(height: 1, thickness: 1, color: Colors.grey.shade200),
              const SizedBox(height: 8),
            ],

            // Main Navigation
            _NavTile(
              icon: Icons.dashboard_rounded,
              label: 'Dashboard',
              selected: route.startsWith('/dashboard'),
              onTap: () => context.go('/dashboard'),
              collapsed: collapsed,
            ),
            _NavTile(
              icon: Icons.people_rounded,
              label: 'Users',
              selected: route.startsWith('/users'),
              onTap: () => context.go('/users'),
              collapsed: collapsed,
            ),
            _NavTile(
              icon: Icons.chat_bubble_rounded,
              label: 'Chat',
              selected: route.startsWith('/admin_chat'),
              onTap: () => context.go('/admin_chat'),
              collapsed: collapsed,
            ),

            const Spacer(),

            // Bottom Section
            Divider(height: 1, thickness: 1, color: Colors.grey.shade200),

            const SizedBox(height: 8),

            _NavTile(
              icon: Icons.settings_rounded,
              label: 'Settings',
              selected: route.startsWith('/settings'),
              onTap: () => context.go('/settings'),
              collapsed: collapsed,
            ),
            _NavTile(
              icon: Icons.logout_rounded,
              label: 'Logout',
              selected: false,
              destructive: true,
              onTap: () async {
                final cubit = context.read<WebAuthCubit>();
                await cubit.logout();
              },
              collapsed: collapsed,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _NavTile extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool destructive;
  final bool collapsed;

  const _NavTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.destructive = false,
    this.collapsed = false,
  });

  @override
  State<_NavTile> createState() => _NavTileState();
}

class _NavTileState extends State<_NavTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final isSelected = widget.selected;
    final isDestructive = widget.destructive;

    // Colors
    Color backgroundColor;
    Color iconColor;
    Color textColor;

    if (isSelected) {
      backgroundColor = AppColors.primaryColor;
      iconColor = Colors.white;
      textColor = Colors.white;
    } else if (isDestructive) {
      backgroundColor = _hovered ? Colors.red.shade50 : Colors.transparent;
      iconColor = Colors.red.shade700;
      textColor = Colors.red.shade700;
    } else {
      backgroundColor = _hovered ? Colors.grey.shade100 : Colors.transparent;
      iconColor = Colors.grey.shade700;
      textColor = Colors.grey.shade800;
    }

    final content = Container(
      margin: EdgeInsets.symmetric(
        horizontal: widget.collapsed ? 12 : 12,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: widget.onTap,
          onHover: (hovering) {
            setState(() => _hovered = hovering);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child:
                widget.collapsed
                    ? Center(
                      child: Icon(widget.icon, color: iconColor, size: 22),
                    )
                    : Row(
                      children: [
                        Icon(widget.icon, color: iconColor, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            widget.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: textColor,
                              fontSize: 14,
                              fontWeight:
                                  isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ),
                      ],
                    ),
          ),
        ),
      ),
    );

    // Show tooltip when collapsed
    if (widget.collapsed) {
      return Tooltip(
        message: widget.label,
        preferBelow: false,
        waitDuration: const Duration(milliseconds: 300),
        child: content,
      );
    }

    return content;
  }
}
