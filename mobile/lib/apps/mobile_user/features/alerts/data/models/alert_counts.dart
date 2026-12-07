import 'package:equatable/equatable.dart';

class AlertCounts extends Equatable {
  final int warnings;
  final int critical;

  const AlertCounts({required this.warnings, required this.critical});

  int get total => warnings + critical;

  AlertCounts copyWith({int? warnings, int? critical}) {
    return AlertCounts(
      warnings: warnings ?? this.warnings,
      critical: critical ?? this.critical,
    );
  }

  @override
  List<Object?> get props => [warnings, critical];
}
