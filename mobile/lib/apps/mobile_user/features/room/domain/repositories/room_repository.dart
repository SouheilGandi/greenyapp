import 'package:greenyapp/apps/mobile_user/features/room/data/models/room.dart';

abstract class RoomRepository {
  Future<List<Room>> getAllRooms();
  Future<Room> getRoomById(String id);
  Stream<Room> watchRoom(
    String userId,
    String roomId,
  ); //get live data from rtdb
  Future<void> changeRoomMode(String roomId, String mode);
}
