import 'package:equatable/equatable.dart';
import 'package:greenyapp/apps/mobile_user/features/threshold/data/models/threshold.dart';

sealed class ThresholdState extends Equatable {
  const ThresholdState();
  @override
  List<Object?> get props => [];
}

class ThresholdInitial extends ThresholdState {}

class ThresholdLoading extends ThresholdState {}

class ThresholdLoaded extends ThresholdState {
  const ThresholdLoaded(this.thresholds);
  final List<Threshold> thresholds;
  @override
  List<Object?> get props => [thresholds];
}

class ThresholdError extends ThresholdState {
  const ThresholdError(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
