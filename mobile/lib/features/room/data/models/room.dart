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

  const Room({
    required this.roomId,
    required this.name,
    required this.monitoring,
    required this.lastUpdated,
    required this.mode,
    required this.connected,
    required this.warnings,
    required this.criticalAlerts,
    required this.alerts,
  });

  factory Room.fromJson(Map<String, dynamic> json) {
    final rawAlerts = (json['alerts'] as List? ?? []);
    return Room(
      roomId: json['roomId'] as String,
      name: json['name'] as String,
      monitoring: Monitoring.fromJson(
        json['monitoring'] as Map<String, dynamic>,
      ),
      lastUpdated: json['last_updated'] as String,
      mode: json['mode'] as String,
      connected: json['connected'] as bool,
      warnings: json['warnings'] as int,
      criticalAlerts: json['criticalAlerts'] as int,
      alerts:
          rawAlerts
              .map((e) => Alert.fromJson(e as Map<String, dynamic>))
              .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'roomId': roomId,
    'name': name,
    'monitoring': monitoring.toJson(),
    'last_updated': lastUpdated,
    'mode': mode,
    'connected': connected,
    'warnings': warnings,
    'criticalAlerts': criticalAlerts,
    'alerts': alerts.map((l) => l.toJson()).toList(),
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
    );
  }

  @override
  List<Object> get props => [
    roomId,
    name,
    monitoring,
    lastUpdated,
    mode,
    connected,
    warnings,
    criticalAlerts,
    alerts,
  ];
}
