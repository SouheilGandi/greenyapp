// lib/features/notifications/data/models/notification_model.dart

enum NotificationTypeModel { critical, warning, message }

class NotificationModel {
  final String id;
  final NotificationTypeModel type;
  final String title;
  final String body;
  final DateTime createdAt;
  final String roomId;
  final bool resolved;
  final num? measuredValue;
  final num? thresholdValue;
  final DateTime? resolvedAt;

  NotificationModel({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.roomId,
    required this.resolved,
    this.measuredValue,
    this.thresholdValue,
    this.resolvedAt,
  });

  factory NotificationModel.fromRtdb(Map<String, dynamic> map, String id) {
    // map shape depends on your rtdb. adapt if different.
    final typeStr = (map['type'] ?? 'warning').toString();
    return NotificationModel(
      id: id,
      type:
          typeStr == 'critical'
              ? NotificationTypeModel.critical
              : (typeStr == 'message'
                  ? NotificationTypeModel.message
                  : NotificationTypeModel.warning),
      title: map['message'] ?? (map['type'] ?? 'Alert'),
      body: map['message'] ?? '',
      createdAt:
          DateTime.tryParse(map['firstDetectedAt']?.toString() ?? '') ??
          DateTime.now(),
      roomId: map['roomId']?.toString() ?? 'unknown',
      resolved:
          (map['status']?.toString() == 'resolved') ||
          (map['resolvedAt'] != null),
      measuredValue:
          map['measuredValue'] != null
              ? num.tryParse(map['measuredValue'].toString())
              : null,
      thresholdValue:
          map['thresholdValue'] != null
              ? num.tryParse(map['thresholdValue'].toString())
              : null,
      resolvedAt:
          map['resolvedAt'] != null
              ? DateTime.tryParse(map['resolvedAt'].toString())
              : null,
    );
  }

  factory NotificationModel.fromApi(Map<String, dynamic> map) {
    final typeStr = (map['type'] ?? 'warning').toString();
    return NotificationModel(
      id: map['_id']?.toString() ?? map['id']?.toString() ?? '',
      type:
          typeStr == 'critical'
              ? NotificationTypeModel.critical
              : (typeStr == 'message'
                  ? NotificationTypeModel.message
                  : NotificationTypeModel.warning),
      title: map['message'] ?? (map['type'] ?? 'Alert'),
      body: map['message'] ?? '',
      createdAt:
          DateTime.tryParse(map['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      roomId: map['roomId']?.toString() ?? 'unknown',
      resolved: (map['status']?.toString() == 'resolved'),
      measuredValue:
          map['measuredValue'] != null
              ? num.tryParse(map['measuredValue'].toString())
              : null,
      thresholdValue:
          map['thresholdValue'] != null
              ? num.tryParse(map['thresholdValue'].toString())
              : null,
      resolvedAt:
          map['resolvedAt'] != null
              ? DateTime.tryParse(map['resolvedAt']?.toString() ?? '')
              : null,
    );
  }
}
