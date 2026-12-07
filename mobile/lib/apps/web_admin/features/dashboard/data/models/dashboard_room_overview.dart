class DashboardRoomOverview {
  final String roomId;
  final String roomName;
  final String mode;
  final String? userId;
  final String userName;
  final String userEmail;
  final int activeCriticalAlerts;
  final int activeWarningAlerts;

  const DashboardRoomOverview({
    required this.roomId,
    required this.roomName,
    required this.mode,
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.activeCriticalAlerts,
    required this.activeWarningAlerts,
  });

  factory DashboardRoomOverview.fromJson(Map<String, dynamic> json) {
    return DashboardRoomOverview(
      roomId: json['roomId'] as String,
      roomName: (json['roomName'] ?? '') as String,
      mode: (json['mode'] ?? 'manual') as String,
      userId: json['userId'] as String?,
      userName: (json['userName'] ?? '') as String,
      userEmail: (json['userEmail'] ?? '') as String,
      activeCriticalAlerts: (json['activeCriticalAlerts'] ?? 0) as int,
      activeWarningAlerts: (json['activeWarningAlerts'] ?? 0) as int,
    );
  }
}
