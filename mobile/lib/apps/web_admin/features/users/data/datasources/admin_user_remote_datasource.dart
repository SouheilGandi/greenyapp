import 'package:dio/dio.dart';
import 'package:greenyapp/apps/web_admin/features/users/data/models/admin_room.dart';
import 'package:greenyapp/apps/web_admin/features/users/data/models/admin_user.dart';
import 'package:greenyapp/shared/core/network/dio/dio_client.dart';

abstract class AdminUserRemoteDatasource {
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
  Future<List<AdminUser>> fetchAllUsers();
  Future<List<AdminRoom>> fetchAllUserRooms(String userId);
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
}

class AdminUserRemoteDatasourceImpl implements AdminUserRemoteDatasource {
  final DioClient _dio;
  AdminUserRemoteDatasourceImpl(this._dio);

  @override
  Future<AdminUser> createUser({
    required String email,
    required String password,
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? avatar,
  }) async {
    final Response res = await _dio.post(
      '/admin/users',
      data: {
        'email': email,
        'password': password,
        if (firstName != null) 'firstName': firstName,
        if (lastName != null) 'lastName': lastName,
        if (phoneNumber != null) 'phoneNumber': phoneNumber,
        if (avatar != null) 'avatar': avatar,
      },
    );

    final data = res.data['data']['user'] as Map<String, dynamic>;
    return AdminUser.fromJson(data);
  }

  @override
  Future<AdminUser> updateUser({
    required String userId,
    String? email,
    String? password,
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? avatar,
  }) async {
    final Response res = await _dio.put(
      '/admin/users/$userId',
      data: {
        'email': email,
        if (password != null) 'password': password,
        if (firstName != null) 'firstName': firstName,
        if (lastName != null) 'lastName': lastName,
        if (phoneNumber != null) 'phoneNumber': phoneNumber,
        if (avatar != null) 'avatar': avatar,
      },
    );
    final data = res.data['data'] as Map<String, dynamic>;
    return AdminUser.fromJson(data);
  }

  @override
  Future<AdminRoom> createRoom({
    required String userId,
    required String name,
    required String mode,
  }) async {
    final Response res = await _dio.post(
      '/admin/users/$userId/rooms',
      data: {'name': name, 'mode': mode},
    );

    final raw = Map<String, dynamic>.from(res.data['data'] as Map);
    final json = {
      '_id': (raw['_id'] ?? raw['roomId']).toString(),
      'name': (raw['name'] ?? name).toString(),
      'mode': (raw['mode'] ?? mode).toString(),
    };
    return AdminRoom.fromJson(json);
  }

  @override
  Future<List<String>> setRoomSensors({
    required String userId,
    required String roomId,
    required List<String> enabledSensors,
  }) async {
    final Response res = await _dio.post(
      '/admin/users/$userId/rooms/$roomId/sensors',
      data: {'enabledSensors': enabledSensors},
    );

    final list = (res.data['data']['enabledSensors'] as List?) ?? const [];
    return list.map((e) => e.toString()).toList(growable: false);
  }

  @override
  Future<List<String>> setRoomActions({
    required String userId,
    required String roomId,
    required List<String> enabledActions,
  }) async {
    final Response res = await _dio.post(
      '/admin/users/$userId/rooms/$roomId/actions',
      data: {'enabledActions': enabledActions},
    );

    final list = (res.data['data']['enabledActions'] as List?) ?? const [];
    return list.map((e) => e.toString()).toList(growable: false);
  }

  @override
  Future<List<AdminUser>> fetchAllUsers() async {
    final Response res = await _dio.get('/admin/users');

    final body = res.data as Map<String, dynamic>;
    final data = (body['data'] ?? {}) as Map<String, dynamic>;
    final list = (data['users'] as List<dynamic>? ?? const []);

    return list
        .map((e) => AdminUser.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
  }

  @override
  Future<void> deleteUser(String userId) async {
    await _dio.delete("/admin/users/$userId");
  }

  @override
  Future<AdminRoom> updateRoom({
    required String userId,
    required String roomId,
    String? name,
    String? mode,
  }) async {
    final payload = <String, dynamic>{};
    if (name != null) payload['name'] = name;
    if (mode != null) payload['mode'] = mode;

    final res = await _dio.put(
      '/admin/users/$userId/rooms/$roomId',
      data: payload,
    );
    final raw = Map<String, dynamic>.from(res.data['data'] as Map);
    final json = {
      '_id': (raw['_id'] ?? raw['roomId']).toString(),
      'name': (raw['name']).toString(),
      'mode': (raw['mode']).toString(),
    };
    return AdminRoom.fromJson(json);
  }

  @override
  Future<List<String>> getRoomActions({
    required String userId,
    required String roomId,
  }) async {
    final res = await _dio.get('/admin/users/$userId/rooms/$roomId/actions');
    final data = (res.data['data'] ?? {}) as Map<String, dynamic>;
    final list = (data['enabledActions'] as List?) ?? const [];
    return list.map((e) => e.toString()).toList(growable: false);
  }

  @override
  Future<List<String>> getRoomSensors({
    required String userId,
    required String roomId,
  }) async {
    final res = await _dio.get('/admin/users/$userId/rooms/$roomId/sensors');
    final data = (res.data['data'] ?? {}) as Map<String, dynamic>;
    final list = (data['enabledSensors'] as List?) ?? const [];
    return list.map((e) => e.toString()).toList(growable: false);
  }

  @override
  Future<List<AdminRoom>> fetchAllUserRooms(String userId) async {
    final res = await _dio.get('/admin/users/$userId/rooms');

    final body = res.data as Map<String, dynamic>;
    final data = (body['data'] ?? {}) as Map<String, dynamic>;
    final list = (data['rooms'] as List<dynamic>? ?? const []);

    return list
        .map((e) => AdminRoom.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
  }
}
