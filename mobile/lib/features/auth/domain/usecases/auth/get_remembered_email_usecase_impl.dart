import 'package:greenyapp/features/auth/domain/repositories/auth/auth_repository.dart';
import 'package:greenyapp/features/auth/domain/usecases/auth/get_remembered_email_usecase.dart';

class GetRememberedEmailUseCaseImpl implements GetRememberedEmailUsecase {
  final AuthRepository repository;

  GetRememberedEmailUseCaseImpl(this.repository);

  @override
  Future<String?> call() async {
    return await repository.getRememberedEmail();
  }
}
