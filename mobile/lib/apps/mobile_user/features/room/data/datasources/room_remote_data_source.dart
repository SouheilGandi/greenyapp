import 'package:dio/dio.dart';
import 'package:greenyapp/shared/core/network/dio/dio_client.dart';

abstract class RoomRemoteDataSource {
  Future<Response> fetchAllRooms();
  Future<Response> fetchRoomById(String id);
  Future<Response> changeMode({required String id, required String mode});
}

class RoomRemoteDataSourceImpl implements RoomRemoteDataSource {
  final DioClient dioClient;

  RoomRemoteDataSourceImpl(this.dioClient);

  @override
  Future<Response> fetchAllRooms() {
    print('📡 [RoomRemoteDataSource] fetchAllRooms() called');
    return dioClient.get(
      '/rooms',
      options: Options(headers: {"requiresToken": true}),
    );
  }

  @override
  Future<Response> fetchRoomById(String id) {
    return dioClient.get(
      '/rooms/$id',
      options: Options(headers: {"requiresToken": true}),
    );
  }

  @override
  Future<Response> changeMode({required String id, required String mode}) {
    return dioClient.patch(
      '/rooms/$id/mode',
      data: {'mode': mode},
      options: Options(headers: {"requiresToken": true}),
    );
  }
}
