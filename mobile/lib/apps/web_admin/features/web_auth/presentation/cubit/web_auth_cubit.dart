import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:greenyapp/shared/auth/data/models/user_model.dart';
import 'package:greenyapp/shared/auth/domain/repositories/auth_repository.dart';

part 'web_auth_state.dart';

class WebAuthCubit extends Cubit<WebAuthState> {
  final AuthRepository _repo;
  WebAuthCubit(this._repo) : super(WebAuthUnknown());

  //Try auto login at app start using the browser cookies
  Future<void> bootstrap() async {
    emit(WebAuthLoading());
    try {
      final ok = await _repo.refreshTokens();
      if (!ok) {
        emit(const WebAuthUnauthenticated());
        return;
      }
      final user = await _repo.getCurrentUser();
      if (user == null || (user.role != 'admin')) {
        await _repo.logout();
        emit(const WebAuthUnauthenticated('No admin access.'));
        return;
      }
      emit(WebAuthAuthenticated(user));
    } catch (e) {
      emit(const WebAuthUnauthenticated());
    }
  }

  Future<void> login({
    required String email,
    required String password,
    required bool stayLoggedIn,
  }) async {
    emit(WebAuthLoading());
    try {
      final session = await _repo.login(
        email,
        password,
        stayLoggedIn: stayLoggedIn,
      );

      if (session.user.role != 'admin') {
        await _repo.logout();
        emit(const WebAuthUnauthenticated('No admin access.'));
        return;
      }

      emit(WebAuthAuthenticated(session.user));
    } catch (e) {
      emit(WebAuthUnauthenticated(e.toString()));
    }
  }

  /// Logout and clear local/session cookies
  Future<void> logout() async {
    try {
      await _repo.logout();
    } finally {
      emit(const WebAuthUnauthenticated());
    }
  }
}
