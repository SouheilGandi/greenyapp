import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:greenyapp/shared/core/constants/secure_storage_keys.dart';
import 'package:greenyapp/shared/auth/domain/repositories/auth_repository.dart';
import 'package:greenyapp/shared/auth/data/datasources/auth_data_source.dart';
import 'package:greenyapp/shared/auth/data/models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthDataSource _remote;

  // keep secure storage for user/remember keys
  final FlutterSecureStorage _secure = const FlutterSecureStorage();

  // new token helper
  final TokenStore _tokens = TokenStore();

  AuthRepositoryImpl(this._remote);

  /* ───────── LOGIN ───────── */
  @override
  Future<AuthSession> login(
    String email,
    String pwd, {
    bool stayLoggedIn = false,
  }) async {
    try {
      final map = await _remote.login(email, pwd, stayLoggedIn: stayLoggedIn);

      /*await fb.FirebaseAuth.instance.signOut();

      await fb.FirebaseAuth.instance.signInWithCustomToken(
        map['firebaseToken'] as String,
      );
      debugPrint(
        '2/Firebase user → ${fb.FirebaseAuth.instance.currentUser?.uid}',
      );
      */

      if (!kIsWeb) {
        await fb.FirebaseAuth.instance.signOut();

        await fb.FirebaseAuth.instance.signInWithCustomToken(
          map['firebaseToken'] as String,
        );
        debugPrint(
          '2/Firebase user → ${fb.FirebaseAuth.instance.currentUser?.uid}',
        );
      }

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
      if (kIsWeb) {
        // ✅ web: cookies path
        final map = await _remote.refreshTokens();
        await _tokens.save(
          access: map['accessToken'] as String,
          refresh: map['refreshToken'] as String,
          rowId: map['refreshRowId'] as String,
        );
        return true;
      }

      // ✅ mobile: unchanged
      final refresh = await _tokens.refresh;
      final rowId = await _tokens.rowId;
      if (refresh == null || rowId == null) {
        await _clearLocal();
        return false;
      }
      final map = await _remote.refreshTokens(
        refreshToken: refresh,
        refreshRowId: rowId,
      );
      await _tokens.save(
        access: map['accessToken'] as String,
        refresh: map['refreshToken'] as String,
        rowId: map['refreshRowId'] as String,
      );
      return true;
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      final msg = e.response?.data?['message']?.toString().toLowerCase() ?? '';
      final fatal =
          (code == 400 || code == 401) &&
          (msg.contains('invalid refresh') ||
              msg.contains('refresh token required') ||
              msg.contains('unknown refresh') ||
              msg.contains('revoked'));
      if (fatal) {
        await _clearLocal();
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  /* ───────── LOGOUT ───────── */
  @override
  Future<void> logout() async {
    final rowId = await _tokens.rowId;
    try {
      if (kIsWeb) {
        await _remote.logout();
      } else {
        if (rowId != null) await _remote.logout(rowId);
      }
    } finally {
      await _clearLocal();
    }
  }

  /* ───────── HELPERS ───────── */
  Future<void> _clearLocal() async {
    await _tokens.clear();
    await _secure.delete(key: kUserKey);
    await _secure.delete(key: kRememberKey);
    try {
      await fb.FirebaseAuth.instance.signOut();
    } catch (_) {}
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

  /* ───────── Forget/Reset Password ───────── */
  @override
  Future<void> requestPasswordReset(String email) async {
    await _remote.requestPasswordReset(email);
  }

  @override
  Future<void> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    await _remote.resetPassword(
      email: email,
      otp: otp,
      newPassword: newPassword,
    );
  }

  /* ───────── Update profile ───────── */
  @override
  Future<User> updateProfile({
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? imagePath,
  }) async {
    final res = await _remote.updateProfile(
      firstName: firstName,
      lastName: lastName,
      phoneNumber: phoneNumber,
      imagePath: imagePath,
    );

    final userJson = res['user'] as Map<String, dynamic>;
    final user = User.fromJson(userJson);
    await saveLocalUser(user);
    return user;
  }

  /* ───────── Local user save ───────── */
  @override
  Future<void> saveLocalUser(User user) async {
    await _secure.write(key: kUserKey, value: jsonEncode(user.toJson()));
  }
}
