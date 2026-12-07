class DashboardSummary {
  final int totalUsers;
  final int totalRooms;
  final int activeCriticalAlerts;
  final int activeWarningAlerts;
  final int alertsLast24h;
  final int openChats;

  const DashboardSummary({
    required this.totalUsers,
    required this.totalRooms,
    required this.activeCriticalAlerts,
    required this.activeWarningAlerts,
    required this.alertsLast24h,
    required this.openChats,
  });

  factory DashboardSummary.fromJson(Map<String, dynamic> json) {
    return DashboardSummary(
      totalUsers: (json['totalUsers'] ?? 0) as int,
      totalRooms: (json['totalRooms'] ?? 0) as int,
      activeCriticalAlerts: (json['activeCriticalAlerts'] ?? 0) as int,
      activeWarningAlerts: (json['activeWarningAlerts'] ?? 0) as int,
      alertsLast24h: (json['alertsLast24h'] ?? 0) as int,
      openChats: (json['openChats'] ?? 0) as int,
    );
  }
}
