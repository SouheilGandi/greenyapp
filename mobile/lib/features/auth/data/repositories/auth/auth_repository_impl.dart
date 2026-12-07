import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:greenyapp/core/constants/secure_storage_keys.dart';
import 'package:greenyapp/features/auth/domain/repositories/auth/auth_repository.dart';
import 'package:greenyapp/features/auth/data/datasources/auth_data_source.dart';
import 'package:greenyapp/features/auth/data/models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthDataSource _remote;

  // keep secure storage for user/remember keys
  final FlutterSecureStorage _secure = const FlutterSecureStorage();

  // new token helper
  final TokenStore _tokens = TokenStore();

  AuthRepositoryImpl(this._remote);

  /* ───────── LOGIN ───────── */
  @override
  Future<AuthSession> login(String email, String pwd) async {
    try {
      final map = await _remote.login(email, pwd);

      await fb.FirebaseAuth.instance.signOut();

      await fb.FirebaseAuth.instance.signInWithCustomToken(
        map['firebaseToken'] as String,
      );
      debugPrint(
        '2/Firebase user → ${fb.FirebaseAuth.instance.currentUser?.uid}',
      );

      // save tokens via TokenStore
      await _tokens.save(
        access: map['accessToken'] as String,
        refresh: map['refreshToken'] as String,
        rowId: map['refreshRowId'] as String,
      );

      // persist user profile
      await _secure.write(
        key: kUserKey,
        value: jsonEncode((map['user'] as User).toJson()),
      );

      return AuthSession(
        map['user'] as User,
        map['accessToken'] as String,
        map['refreshToken'] as String,
        map['refreshRowId'] as String,
      );
    } catch (_) {
      await _clearLocal();
      rethrow;
    }
  }

  /* ───────── REFRESH ───────── */
  @override
  Future<bool> refreshTokens() async {
    try {
      final refresh = await _tokens.refresh;
      final rowId = await _tokens.rowId;
      if (refresh == null || rowId == null) {
        await _clearLocal();
        return false;
      }

      final map = await _remote.refreshTokens(refresh, rowId);

      await _tokens.save(
        access: map['accessToken'] as String,
        refresh: map['refreshToken'] as String,
        rowId: map['refreshRowId'] as String,
      );
      return true;
    } catch (_) {
      await _clearLocal();
      return false;
    }
  }

  /* ───────── LOGOUT ───────── */
  @override
  Future<void> logout() async {
    final rowId = await _tokens.rowId;
    try {
      if (rowId != null) await _remote.logout(rowId);
    } finally {
      await _clearLocal();
    }
  }

  /* ───────── HELPERS ───────── */
  Future<void> _clearLocal() async {
    await _tokens.clear(); // wipes access/refresh/rowId
    await _secure.delete(key: kUserKey);
    await _secure.delete(key: kRememberKey);
  }

  /* ───────── GETTERS ───────── */
  @override
  Future<User?> getCurrentUser() async {
    final json = await _secure.read(key: kUserKey);
    return json == null ? null : User.fromJson(jsonDecode(json));
  }

  @override
  Future<bool> isLoggedIn() async =>
      (await _tokens.access) != null &&
      (await _secure.read(key: kUserKey)) != null;

  /* ───────── remembered email ───────── */
  @override
  Future<void> saveRememberedEmail(String email) =>
      _secure.write(key: kRememberKey, value: email);

  @override
  Future<void> clearRememberedEmail() => _secure.delete(key: kRememberKey);

  @override
  Future<String?> getRememberedEmail() => _secure.read(key: kRememberKey);
}
