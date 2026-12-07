import 'package:greenyapp/shared/auth/domain/repositories/auth_repository.dart';

class RequestPasswordResetUseCase {
  final AuthRepository repo;
  RequestPasswordResetUseCase(this.repo);

  Future<void> call(String email) async {
    if (email.trim().isEmpty) throw ArgumentError('Email is required');
    await repo.requestPasswordReset(email);
  }
}
