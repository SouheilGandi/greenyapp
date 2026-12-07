import 'package:greenyapp/shared/auth/domain/repositories/auth_repository.dart';
import 'package:greenyapp/shared/auth/domain/usecases/get_remembered_email_usecase.dart';

class GetRememberedEmailUseCaseImpl implements GetRememberedEmailUsecase {
  final AuthRepository repository;

  GetRememberedEmailUseCaseImpl(this.repository);

  @override
  Future<String?> call() async {
    return await repository.getRememberedEmail();
  }
}
