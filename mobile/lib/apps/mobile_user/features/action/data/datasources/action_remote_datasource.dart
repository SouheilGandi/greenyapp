import 'package:greenyapp/shared/core/network/dio/dio_client.dart';
import 'package:greenyapp/apps/mobile_user/features/action/data/models/action.dart';

class ActionRemoteDatasource {
  ActionRemoteDatasource(this._dio);
  final DioClient _dio;

  Future<List<ActionItem>> fetch(String roomId) async {
    final res = await _dio.get('/actions/$roomId');
    final list = (res.data['data']['actions'] as List<dynamic>);
    return list
        .map((e) => ActionItem.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
  }

  Future<void> toggle(String roomId, String name, bool state) async {
    await _dio.put(
      '/actions/$roomId/$name',
      data: {'state': state ? 'on' : 'off'},
    );
  }
}
