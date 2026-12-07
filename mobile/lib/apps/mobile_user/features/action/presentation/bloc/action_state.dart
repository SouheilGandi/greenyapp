import 'package:equatable/equatable.dart';
import 'package:greenyapp/apps/mobile_user/features/action/data/models/action.dart';

abstract class ActionState extends Equatable {
  const ActionState();
  @override
  List<Object?> get props => [];
}

class ActionInitial extends ActionState {
  const ActionInitial();
}

class ActionsLoading extends ActionState {
  const ActionsLoading();
}

class ActionsLoaded extends ActionState {
  final List<ActionItem> list;
  const ActionsLoaded(this.list);
  @override
  List<Object?> get props => [list];
}

class ActionsEmpty extends ActionState {
  const ActionsEmpty();
}

class ActionsError extends ActionState {
  final String message;
  const ActionsError(this.message);
  @override
  List<Object?> get props => [message];
}
