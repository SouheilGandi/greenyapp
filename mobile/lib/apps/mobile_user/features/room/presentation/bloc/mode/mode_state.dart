part of 'mode_bloc.dart';

abstract class ModeState extends Equatable {
  const ModeState();
  @override
  List<Object?> get props => [];
}

class ModeIdle extends ModeState {}

class ModeChanging extends ModeState {}

class ModeFailed extends ModeState {
  const ModeFailed(this.msg);
  final String msg;
  @override
  List<Object?> get props => [msg];
}

class ModeChangedSuccess extends ModeState {
  const ModeChangedSuccess();
}
