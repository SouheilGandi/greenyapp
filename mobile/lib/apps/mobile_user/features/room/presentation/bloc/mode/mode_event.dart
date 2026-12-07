part of 'mode_bloc.dart';

abstract class ModeEvent extends Equatable {
  const ModeEvent();
  @override
  List<Object?> get props => [];
}

/// user tapped Auto or Manual
class ModeToggleRequested extends ModeEvent {
  const ModeToggleRequested(this.roomId, this.mode);
  final String roomId;
  final String mode;
  @override
  List<Object?> get props => [roomId, mode];
}
