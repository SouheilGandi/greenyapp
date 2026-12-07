import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenyapp/core/notifications/notification_service.dart';
import '../../../domain/repositories/auth/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _repo;

  AuthBloc({required AuthRepository authRepository})
    : _repo = authRepository,
      super(AuthInitial()) {
    on<CheckAuthStatusEvent>(_onCheckStatus);
    on<LoginEvent>(_onLogin);
    on<LogoutEvent>(_onLogout);
  }

  /* ───────── Check at app start ───────── */
  Future<void> _onCheckStatus(
    CheckAuthStatusEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      // quick local check
      if (!await _repo.isLoggedIn()) {
        emit(AuthUnauthenticated());
        return;
      }

      var user = await _repo.getCurrentUser();

      // if tokens expired, attempt silent refresh once
      if (await _repo.refreshTokens()) {
        user ??= await _repo.getCurrentUser();
      }

      if (user != null) {
        emit(AuthAuthenticated(user: user));
      } else {
        await _repo.logout(); // clean inconsistent state
        emit(AuthUnauthenticated());
      }
    } catch (e) {
      print('Auth check failed: $e ');
      await _repo.logout();
      emit(AuthUnauthenticated());
    }
  }

  /* ───────── Manual login ───────── */
  Future<void> _onLogin(LoginEvent e, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final session = await _repo.login(e.email, e.password);

      if (e.rememberMe) {
        await _repo.saveRememberedEmail(e.email);
      } else {
        await _repo.clearRememberedEmail();
      }

      emit(AuthAuthenticated(user: session.user));
      //await NotificationsService.registerDeviceAfterLogin(session.user.id);
    } catch (err) {
      emit(AuthError(message: err.toString()));
      await Future.delayed(const Duration(seconds: 1));
      if (state is AuthError) emit(AuthUnauthenticated());
    }
  }

  /* ───────── Manual logout (menu button) ───────── */
  Future<void> _onLogout(LogoutEvent _, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    await _repo.logout();
    await _repo.clearRememberedEmail();
    emit(AuthUnauthenticated());
  }
}
