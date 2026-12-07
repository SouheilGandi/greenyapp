import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStore {
  static final _storage = const FlutterSecureStorage();
  static const _kAccess = 'accessToken';
  static const _kRefresh = 'refreshToken';
  static const _kRowId = 'refreshRowId';

  Future<void> save({
    required String access,
    required String refresh,
    required String rowId,
  }) async {
    await _storage.write(key: _kAccess, value: access);
    if (!kIsWeb) {
      await _storage.write(key: _kRefresh, value: refresh);
      await _storage.write(key: _kRowId, value: rowId);
    }
  }

  Future<String?> get access => _storage.read(key: _kAccess);

  Future<String?> get refresh async =>
      kIsWeb ? null : _storage.read(key: _kRefresh);
  Future<String?> get rowId async =>
      kIsWeb ? null : _storage.read(key: _kRowId);

  Future<void> clear() async => _storage.deleteAll();
}

const kUserKey = 'userProfile';
const kRememberKey = 'rememberedEmail';
