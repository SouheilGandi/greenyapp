import 'package:greenyapp/apps/web_admin/features/users/data/models/admin_room.dart';
import 'package:greenyapp/apps/web_admin/features/users/data/models/admin_user.dart';

abstract class AdminUserRepository {
  Future<AdminUser> createUser({
    required String email,
    required String password,
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? avatar,
  });

  Future<AdminRoom> createRoom({
    required String userId,
    required String name,
    required String mode,
  });

  Future<List<String>> setRoomSensors({
    required String userId,
    required String roomId,
    required List<String> enabledSensors,
  });

  Future<List<String>> setRoomActions({
    required String userId,
    required String roomId,
    required List<String> enabledActions,
  });

  Future<List<AdminUser>> getAllUsers();
  Future<AdminUser> updateUser({
    required String userId,
    String? email,
    String? password,
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? avatar,
  });

  Future<AdminRoom> updateRoom({
    required String userId,
    required String roomId,
    String? name,
    String? mode,
  });

  Future<void> deleteUser(String userId);
  Future<List<String>> getRoomSensors({
    required String userId,
    required String roomId,
  });
  Future<List<String>> getRoomActions({
    required String userId,
    required String roomId,
  });
  Future<List<AdminRoom>> getUserRooms(String userId);
}
