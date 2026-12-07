import 'package:equatable/equatable.dart';

class Threshold extends Equatable {
  final String id;
  final String sensorName;
  final num? warningMin, warningMax, criticalMin, criticalMax;
  final DateTime createdAt, updatedAt;

  const Threshold({
    required this.id,
    required this.sensorName,
    this.warningMin,
    this.warningMax,
    this.criticalMin,
    this.criticalMax,
    required this.createdAt,
    required this.updatedAt,
  });
  factory Threshold.fromJson(Map<String, dynamic> json) {
    return Threshold(
      id: json['_id'] as String,
      sensorName: json['sensorName'] as String,
      warningMin: json['warningMin'] as num?,
      warningMax: json['warningMax'] as num?,
      criticalMin: json['criticalMin'] as num?,
      criticalMax: json['criticalMax'] as num?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }
  Map<String, dynamic> toJson() => {
    '_id': id,
    'sensorName': sensorName,
    'warningMin': warningMin,
    'warningMax': warningMax,
    'criticalMin': criticalMin,
    'criticalMax': criticalMax,
  };

  @override
  List<Object?> get props => [
    id,
    sensorName,
    warningMin,
    warningMax,
    criticalMin,
    criticalMax,
    createdAt,
    updatedAt,
  ];
}
