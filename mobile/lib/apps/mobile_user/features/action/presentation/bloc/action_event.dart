import 'package:equatable/equatable.dart';
import 'package:greenyapp/apps/mobile_user/features/action/data/models/action.dart';

abstract class ActionEvent extends Equatable {
  const ActionEvent();
  @override
  List<Object?> get props => [];
}

///  User opened the “Actions” tab – start streaming.
class ActionsStarted extends ActionEvent {
  final String roomId;
  const ActionsStarted(this.roomId);
  @override
  List<Object?> get props => [roomId];
}

///  User toggled a switch.
class ToggleAction extends ActionEvent {
  final String roomId;
  final String name; // e.g. "water_flow"
  final bool state; // true = on
  const ToggleAction({
    required this.roomId,
    required this.name,
    required this.state,
  });
  @override
  List<Object?> get props => [roomId, name, state];
}

///  INTERNAL – a new list has arrived from the stream.
class StreamArrived extends ActionEvent {
  final List<ActionItem> list;
  const StreamArrived(this.list);
  @override
  List<Object?> get props => [list];
}

///  INTERNAL – stream threw an error.
class StreamFailed extends ActionEvent {
  final String message;
  const StreamFailed(this.message);
  @override
  List<Object?> get props => [message];
}
