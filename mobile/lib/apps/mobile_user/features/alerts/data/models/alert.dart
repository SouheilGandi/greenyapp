import 'package:equatable/equatable.dart';

enum AlertLevel { warning, critical }

enum AlertStatus { pending, active, resolved }

class Alert extends Equatable {
  final String id;
  final String roomId;
  final String sensorName;
  final AlertLevel type;
  final String message;
  final num measuredValue;
  final num thresholdValue;
  final AlertStatus status;
  final DateTime firstDetectedAt;
  final DateTime lastBreachAt;
  final DateTime? resolvedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Alert({
    required this.id,
    required this.roomId,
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

  factory Alert.fromJson(Map<String, dynamic> json) {
    return Alert(
      id: json['_id'] as String,
      roomId: json['roomId'] as String,
      sensorName: json['sensorName'] as String,
      type: AlertLevel.values.byName(json['type'] as String),
      message: json['message'] as String,
      measuredValue: json['measuredValue'] as num,
      thresholdValue: json['thresholdValue'] as num,
      status: AlertStatus.values.byName(json['status'] as String),
      firstDetectedAt: DateTime.parse(json['firstDetectedAt'] as String),
      lastBreachAt: DateTime.parse(json['lastBreachAt'] as String),
      resolvedAt:
          json['resolvedAt'] != null
              ? DateTime.tryParse(json['resolvedAt'] as String)
              : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'roomId': roomId,
      'sensorName': sensorName,
      'type': type,
      'message': message,
      'measuredValue': measuredValue,
      'thresholdValue': thresholdValue,
      'status': status,
      'firstDetectedAt': firstDetectedAt.toIso8601String(),
      'lastBreachAt': lastBreachAt.toIso8601String(),
      'resolvedAt': resolvedAt?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
    id,
    roomId,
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
