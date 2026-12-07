import 'package:flutter/material.dart';
import 'package:greenyapp/apps/web_admin/features/dashboard/data/models/dashboard_summary.dart';

class KpiRow extends StatelessWidget {
  final DashboardSummary summary;
  final bool loading;
  const KpiRow({super.key, required this.summary, required this.loading});

  @override
  Widget build(BuildContext context) {
    // Modern gradient KPI card builder
    Widget buildModernKpiCard({
      required IconData icon,
      required String label,
      required String value,
      required Gradient gradient,
      String? subtitle,
    }) {
      return Container(
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () {}, // Future: Navigate to details
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icon in circular badge
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Label
                  Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.5,
                    ),
                  ),
                  
                  const SizedBox(height: 8),
                  
                  // Value - large and bold
                  Text(
                    value,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      height: 1.0,
                    ),
                  ),
                  
                  if (subtitle != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    }

    // Build all KPI cards
    final cards = [
      buildModernKpiCard(
        icon: Icons.people_rounded,
        label: 'TOTAL USERS',
        value: '${summary.totalUsers}',
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF667eea), Color(0xFF764ba2)],
        ),
        subtitle: 'Active accounts',
      ),
      buildModernKpiCard(
        icon: Icons.meeting_room_rounded,
        label: 'TOTAL ROOMS',
        value: '${summary.totalRooms}',
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFf093fb), Color(0xFFf5576c)],
        ),
        subtitle: 'All registered rooms',
      ),
      buildModernKpiCard(
        icon: Icons.notifications_active_rounded,
        label: 'ACTIVE ALERTS',
        value: '${summary.activeCriticalAlerts + summary.activeWarningAlerts}',
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFfa709a), Color(0xFFfee140)],
        ),
        subtitle: (summary.activeCriticalAlerts + summary.activeWarningAlerts) > 0 ? 'Needs attention' : 'All clear',
      ),
      buildModernKpiCard(
        icon: Icons.chat_bubble_rounded,
        label: 'OPEN CHATS',
        value: '${summary.openChats}',
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF30cfd0), Color(0xFF330867)],
        ),
        subtitle: 'Active conversations',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        // Responsive grid layout
        if (width < 600) {
          // Mobile: 1 column
          return Column(
            children: cards
                .map((card) => Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: card,
                    ))
                .toList(),
          );
        } else if (width < 900) {
          // Tablet: 2 columns
          return Column(
            children: [
              Row(
                children: [
                  Expanded(child: cards[0]),
                  const SizedBox(width: 16),
                  Expanded(child: cards[1]),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: cards[2]),
                  const SizedBox(width: 16),
                  Expanded(child: cards[3]),
                ],
              ),
            ],
          );
        } else {
          // Desktop: 4 columns
          return Row(
            children: [
              Expanded(child: cards[0]),
              const SizedBox(width: 16),
              Expanded(child: cards[1]),
              const SizedBox(width: 16),
              Expanded(child: cards[2]),
              const SizedBox(width: 16),
              Expanded(child: cards[3]),
            ],
          );
        }
      },
    );
  }
}
