import 'package:equatable/equatable.dart';
import 'monitoring.dart';
import '../../../alerts/data/models/alert.dart';

class Room extends Equatable {
  final String roomId;
  final String name;
  final String mode;
  final Monitoring monitoring;
  final String lastUpdated;
  final bool connected;
  final int warnings;
  final int criticalAlerts;
  final List<Alert> alerts;
  final List<String> visibleSensors;
  final List<String> availableActions;
  const Room({
    required this.roomId,
    required this.name,
    required this.mode,
    this.monitoring = const Monitoring.empty(),
    this.lastUpdated = '',
    this.connected = false,
    this.warnings = 0,
    this.criticalAlerts = 0,
    this.alerts = const <Alert>[],
    this.visibleSensors = const <String>[],
    this.availableActions = const <String>[],
  });

  factory Room.fromJson(Map<String, dynamic> json) {
    final rawAlerts = (json['alerts'] as List?) ?? const [];

    return Room(
      roomId: json['roomId'] as String,
      name: json['name'] as String,
      mode: (json['mode'] as String).toLowerCase(),

      monitoring:
          (json['monitoring'] is Map<String, dynamic>)
              ? Monitoring.fromJson(json['monitoring'] as Map<String, dynamic>)
              : const Monitoring.empty(),
      lastUpdated: (json['last_updated'] as String?) ?? '',
      connected: (json['connected'] as bool?) ?? false,
      warnings: (json['warnings'] as int?) ?? 0,
      criticalAlerts: (json['criticalAlerts'] as int?) ?? 0,
      alerts: rawAlerts
          .whereType<Map<String, dynamic>>()
          .map((e) => Alert.fromJson(e))
          .toList(growable: false),
      visibleSensors: const <String>[],
      availableActions: const <String>[],
    );
  }

  Map<String, dynamic> toJson() => {
    'roomId': roomId,
    'name': name,
    'mode': mode,
    'monitoring': monitoring.toJson(),
    'last_updated': lastUpdated,
    'connected': connected,
    'warnings': warnings,
    'criticalAlerts': criticalAlerts,
    'alerts': alerts.map((l) => l.toJson()).toList(),
    'visibleSensors': visibleSensors,
    'availableActions': availableActions,
  };

  Room copyWith({
    String? roomId,
    String? name,
    String? mode,
    Monitoring? monitoring,
    String? lastUpdated,
    bool? connected,
    int? warnings,
    int? criticalAlerts,
    List<Alert>? alerts,
    List<String>? visibleSensors,
    List<String>? availableActions,
  }) {
    return Room(
      roomId: roomId ?? this.roomId,
      name: name ?? this.name,
      mode: mode ?? this.mode,
      monitoring: monitoring ?? this.monitoring,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      connected: connected ?? this.connected,
      warnings: warnings ?? this.warnings,
      criticalAlerts: criticalAlerts ?? this.criticalAlerts,
      alerts: alerts ?? this.alerts,
      visibleSensors: visibleSensors ?? this.visibleSensors,
      availableActions: availableActions ?? this.availableActions,
    );
  }

  @override
  List<Object> get props => [
    roomId,
    name,
    mode,
    monitoring,
    lastUpdated,
    connected,
    warnings,
    criticalAlerts,
    alerts,
    visibleSensors,
    availableActions,
  ];
}
