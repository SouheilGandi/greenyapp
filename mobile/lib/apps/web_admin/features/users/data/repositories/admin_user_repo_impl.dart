import 'package:greenyapp/apps/web_admin/features/users/data/datasources/admin_user_remote_datasource.dart';
import 'package:greenyapp/apps/web_admin/features/users/data/models/admin_room.dart';
import 'package:greenyapp/apps/web_admin/features/users/data/models/admin_user.dart';
import 'package:greenyapp/apps/web_admin/features/users/domain/repositories/admin_user_repository.dart';

class AdminUserRepoImpl implements AdminUserRepository {
  final AdminUserRemoteDatasource _remote;
  AdminUserRepoImpl(this._remote);

  @override
  Future<AdminRoom> createRoom({
    required String userId,
    required String name,
    required String mode,
  }) => _remote.createRoom(userId: userId, name: name, mode: mode);

  @override
  Future<AdminUser> createUser({
    required String email,
    required String password,
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? avatar,
  }) => _remote.createUser(
    email: email,
    password: password,
    firstName: firstName,
    lastName: lastName,
    phoneNumber: phoneNumber,
    avatar: avatar,
  );

  @override
  Future<List<String>> setRoomActions({
    required String userId,
    required String roomId,
    required List<String> enabledActions,
  }) => _remote.setRoomActions(
    userId: userId,
    roomId: roomId,
    enabledActions: enabledActions,
  );

  @override
  Future<List<String>> setRoomSensors({
    required String userId,
    required String roomId,
    required List<String> enabledSensors,
  }) => _remote.setRoomSensors(
    userId: userId,
    roomId: roomId,
    enabledSensors: enabledSensors,
  );

  @override
  Future<List<AdminUser>> getAllUsers() => _remote.fetchAllUsers();

  @override
  Future<void> deleteUser(String userId) => _remote.deleteUser(userId);

  @override
  Future<List<String>> getRoomActions({
    required String userId,
    required String roomId,
  }) => _remote.getRoomActions(userId: userId, roomId: roomId);

  @override
  Future<List<String>> getRoomSensors({
    required String userId,
    required String roomId,
  }) => _remote.getRoomSensors(userId: userId, roomId: roomId);

  @override
  Future<AdminRoom> updateRoom({
    required String userId,
    required String roomId,
    String? name,
    String? mode,
  }) => _remote.updateRoom(
    userId: userId,
    roomId: roomId,
    name: name,
    mode: mode,
  );

  @override
  Future<AdminUser> updateUser({
    required String userId,
    String? email,
    String? password,
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? avatar,
  }) => _remote.updateUser(
    userId: userId,
    email: email,
    password: password,
    firstName: firstName,
    lastName: lastName,
    phoneNumber: phoneNumber,
    avatar: avatar,
  );

  @override
  Future<List<AdminRoom>> getUserRooms(String userId) =>
      _remote.fetchAllUserRooms(userId);
}
