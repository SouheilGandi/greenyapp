import 'package:greenyapp/apps/mobile_user/features/alerts/data/models/alert.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/data/models/alert_rt.dart';

enum AlertDtoLevel { warning, critical }

class AlertDto {
  final String id;
  final String sensorName;
  final AlertDtoLevel level;
  final String message;
  final num measuredValue;
  final num thresholdValue;
  final String status;
  final DateTime firstDetectedAt;
  final DateTime lastBreachAt;
  final DateTime? resolvedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String roomId;
  final bool seen;

  const AlertDto({
    required this.id,
    required this.sensorName,
    required this.level,
    required this.message,
    required this.measuredValue,
    required this.thresholdValue,
    required this.status,
    required this.firstDetectedAt,
    required this.lastBreachAt,
    this.resolvedAt,
    required this.createdAt,
    required this.updatedAt,
    required this.roomId,
    this.seen = false,
  });

  factory AlertDto.fromApi(
    Alert a, {
    required bool seen,
    String? roomIdFromContext, // pass event.roomId for single-room history
  }) {
    final level =
        (a.type.name == 'critical')
            ? AlertDtoLevel.critical
            : AlertDtoLevel.warning;

    final id = (a.sensorName.isNotEmpty) ? a.sensorName : a.id;
    final roomId = roomIdFromContext ?? a.roomId;

    return AlertDto(
      id: id,
      sensorName: a.sensorName,
      level: level,
      message: a.message,
      measuredValue: a.measuredValue,
      thresholdValue: a.thresholdValue,
      status: a.status.name,
      firstDetectedAt: a.firstDetectedAt,
      lastBreachAt: a.lastBreachAt,
      resolvedAt: a.resolvedAt,
      createdAt: a.createdAt,
      updatedAt: a.updatedAt,
      roomId: roomId,
      seen: seen,
    );
  }

  factory AlertDto.fromRt(AlertRt rt, String roomId, {bool seen = false}) {
    final level =
        (rt.type.name == 'critical')
            ? AlertDtoLevel.critical
            : AlertDtoLevel.warning;

    final id = (rt.sensorName.isNotEmpty) ? rt.sensorName : rt.id;

    return AlertDto(
      id: id,
      sensorName: rt.sensorName,
      level: level,
      message: rt.message,
      measuredValue: rt.measuredValue,
      thresholdValue: rt.thresholdValue,
      status: rt.status.name,
      firstDetectedAt: rt.firstDetectedAt,
      lastBreachAt: rt.lastBreachAt,
      resolvedAt: rt.resolvedAt,
      createdAt: rt.createdAt,
      updatedAt: rt.updatedAt,
      roomId: roomId,
      seen: seen,
    );
  }

  AlertDto copyWith({bool? seen}) => AlertDto(
    id: id,
    sensorName: sensorName,
    level: level,
    message: message,
    measuredValue: measuredValue,
    thresholdValue: thresholdValue,
    status: status,
    firstDetectedAt: firstDetectedAt,
    lastBreachAt: lastBreachAt,
    resolvedAt: resolvedAt,
    createdAt: createdAt,
    updatedAt: updatedAt,
    roomId: roomId,
    seen: seen ?? this.seen,
  );
}
