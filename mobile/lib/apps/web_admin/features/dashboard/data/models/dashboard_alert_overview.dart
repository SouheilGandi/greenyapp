class DashboardAlertOverview {
  final String alertId;
  final String severity; // 'critical' or 'warning'
  final String parameter;
  final String message;
  final String roomName;
  final String userName;
  final String userEmail;
  final DateTime since;

  const DashboardAlertOverview({
    required this.alertId,
    required this.severity,
    required this.parameter,
    required this.message,
    required this.roomName,
    required this.userName,
    required this.userEmail,
    required this.since,
  });

  factory DashboardAlertOverview.fromJson(Map<String, dynamic> json) {
    return DashboardAlertOverview(
      alertId: json['alertId'] as String,
      severity: (json['severity'] ?? 'warning') as String,
      parameter: (json['parameter'] ?? '') as String,
      message: (json['message'] ?? '') as String,
      roomName: (json['roomName'] ?? '') as String,
      userName: (json['userName'] ?? '') as String,
      userEmail: (json['userEmail'] ?? '') as String,
      since: DateTime.parse(json['since'] as String),
    );
  }
}
