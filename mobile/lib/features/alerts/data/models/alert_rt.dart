import 'package:equatable/equatable.dart';

enum AlertRtLevel { warning, critical }

enum AlertRtStatus { pending, active, resolved }

class AlertRt extends Equatable {
  final String id;
  final String sensorName;
  final AlertRtLevel type;
  final String message;
  final num measuredValue;
  final num thresholdValue;
  final AlertRtStatus status;
  final DateTime firstDetectedAt;
  final DateTime lastBreachAt;
  final DateTime? resolvedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  const AlertRt({
    required this.id,
    required this.sensorName,
    required this.type,
    required this.message,
    required this.measuredValue,
    required this.thresholdValue,
    required this.status,
    required this.firstDetectedAt,
    required this.lastBreachAt,
    this.resolvedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AlertRt.fromJson(Map<String, dynamic> json) {
    return AlertRt(
      id: json['_id'] as String,
      sensorName: json['sensorName'] as String,
      type: AlertRtLevel.values.byName(json['type'] as String),
      message: json['message'] as String,
      measuredValue: json['measuredValue'] as num,
      thresholdValue: json['thresholdValue'] as num,
      status: AlertRtStatus.values.byName(json['status'] as String),
      firstDetectedAt: DateTime.fromMillisecondsSinceEpoch(
        json['firstDetectedAt'] as int,
      ),
      lastBreachAt: DateTime.fromMillisecondsSinceEpoch(
        json['lastBreachAt'] as int,
      ),
      resolvedAt:
          json['resolvedAt'] != null
              ? DateTime.fromMillisecondsSinceEpoch(json['resolvedAt'] as int)
              : null,
      createdAt: DateTime.fromMillisecondsSinceEpoch(json['createdAt'] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(json['updatedAt'] as int),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'sensorName': sensorName,
      'type': type.name,
      'message': message,
      'measuredValue': measuredValue,
      'thresholdValue': thresholdValue,
      'status': status,
      'firstDetectedAt': firstDetectedAt.millisecondsSinceEpoch,
      'lastBreachAt': lastBreachAt.millisecondsSinceEpoch,
      'resolvedAt': resolvedAt?.millisecondsSinceEpoch,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
    };
  }

  @override
  List<Object?> get props => [
    id,
    sensorName,
    type,
    message,
    measuredValue,
    thresholdValue,
    status,
    firstDetectedAt,
    lastBreachAt,
    resolvedAt,
    createdAt,
    updatedAt,
  ];
}
