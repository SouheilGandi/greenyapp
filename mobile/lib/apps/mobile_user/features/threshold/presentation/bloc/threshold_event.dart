import 'package:equatable/equatable.dart';
import 'package:greenyapp/apps/mobile_user/features/threshold/data/models/threshold.dart';

sealed class ThresholdEvent extends Equatable {
  const ThresholdEvent();
  @override
  List<Object?> get props => [];
}

class ThresholdsStarted extends ThresholdEvent {
  const ThresholdsStarted(this.roomId);
  final String roomId;
  @override
  List<Object?> get props => [roomId];
}

class ThresholdSubmitted extends ThresholdEvent {
  const ThresholdSubmitted(this.roomId, this.threshold);
  final String roomId;
  final Threshold threshold;
  @override
  List<Object?> get props => [roomId, threshold];
}

class ThresholdDeleted extends ThresholdEvent {
  const ThresholdDeleted(this.roomId, this.thresholdId);
  final String roomId;
  final String thresholdId;
  @override
  List<Object?> get props => [roomId, thresholdId];
}

class ThresholdDeleteAllPressed extends ThresholdEvent {
  const ThresholdDeleteAllPressed(this.roomId);
  final String roomId;
  @override
  List<Object?> get props => [roomId];
}
