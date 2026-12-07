import '../../data/models/user_model.dart';

/// Light aggregate of everything the app needs after auth
class AuthSession {
  final User user;
  final String accessToken;
  final String refreshToken;
  final String refreshRowId;
  AuthSession(
    this.user,
    this.accessToken,
    this.refreshToken,
    this.refreshRowId,
  );
}

abstract class AuthRepository {
  Future<AuthSession> login(
    String email,
    String password, {
    bool stayLoggedIn = false,
  });
  Future<void> logout(); // local + backend revoke
  Future<bool> refreshTokens(); // single refresh call
  Future<bool> isLoggedIn(); // user + accessToken exist
  Future<User?> getCurrentUser(); // from secure storage
  Future<void> saveRememberedEmail(String e);
  Future<void> clearRememberedEmail();
  Future<String?> getRememberedEmail();
  Future<void> requestPasswordReset(String email);
  Future<void> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  });
  Future<void> saveLocalUser(User user); // saver user locally (secure storage)
  Future<User> updateProfile({
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? imagePath,
  });
}
