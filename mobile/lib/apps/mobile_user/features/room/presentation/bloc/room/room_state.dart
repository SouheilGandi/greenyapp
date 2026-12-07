import 'package:equatable/equatable.dart';
import 'package:greenyapp/apps/mobile_user/features/room/data/models/room.dart';

abstract class RoomState extends Equatable {
  const RoomState();

  @override
  List<Object?> get props => [];
}

/// Initial / idle state
class RoomInitial extends RoomState {}

/// Loading indicator (either list or detail)
class RoomLoading extends RoomState {}

/// Successfully loaded list of rooms
class RoomLoadSuccess extends RoomState {
  final List<Room> rooms;
  const RoomLoadSuccess(this.rooms);

  @override
  List<Object?> get props => [rooms];
}

/// Successfully loaded a single room’s details
class RoomDetailSuccess extends RoomState {
  final Room room;
  const RoomDetailSuccess(this.room);

  @override
  List<Object?> get props => [room];
}

/// Error state
class RoomLoadFailure extends RoomState {
  final String message;
  const RoomLoadFailure(this.message);

  @override
  List<Object?> get props => [message];
}
