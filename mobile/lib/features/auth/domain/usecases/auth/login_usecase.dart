import 'package:greenyapp/features/auth/domain/repositories/auth/auth_repository.dart';

class AuthUsecase {
  final AuthRepository repository;

  AuthUsecase(this.repository);

  Future<void> executeLogin(String email, String password) {
    return repository.login(email, password);
  }
}
