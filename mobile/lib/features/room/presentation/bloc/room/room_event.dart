import 'package:equatable/equatable.dart';
import 'package:greenyapp/features/room/data/models/room.dart';

abstract class RoomEvent extends Equatable {
  const RoomEvent();

  @override
  List<Object?> get props => [];
}

/// Load the list of all rooms
class LoadRooms extends RoomEvent {}

/// Load details for a single room
class LoadRoomById extends RoomEvent {
  final String roomId;
  const LoadRoomById(this.roomId);

  @override
  List<Object?> get props => [roomId];
}

class RoomConnectionUpdated extends RoomEvent {
  final List<Room> updatedRooms;
  const RoomConnectionUpdated(this.updatedRooms);

  @override
  List<Object?> get props => [updatedRooms];
}
