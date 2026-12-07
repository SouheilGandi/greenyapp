import 'package:greenyapp/shared/auth/domain/repositories/auth_repository.dart';

class ResetPasswordUseCase {
  final AuthRepository repo;
  ResetPasswordUseCase(this.repo);

  Future<void> call({
    required String email,
    required String otp,
    required String password,
  }) async {
    if (email.isEmpty || otp.isEmpty || password.isEmpty) {
      throw ArgumentError('Missing fields');
    }
    if (password.length < 5) {
      throw ArgumentError('Password must be at least 5 characters');
    }
    await repo.resetPassword(email: email, otp: otp, newPassword: password);
  }
}
