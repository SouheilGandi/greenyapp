import 'dart:async';
import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenyapp/shared/core/di/service_locator.dart';
import 'package:greenyapp/shared/core/network/notification_repository.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../../domain/repositories/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _repo;
  final NotificationRepository _notifRepo;

  AuthBloc({required AuthRepository authRepository})
    : _repo = authRepository,
      _notifRepo = sl<NotificationRepository>(),

      super(AuthInitial()) {
    on<CheckAuthStatusEvent>(_onCheckStatus);
    on<LoginEvent>(_onLogin);
    on<LogoutEvent>(_onLogout);
    on<ProfileUpdatedEvent>(_onProfileUpdated);
  }

  // register or unregister device for push notifications
  Future<void> _maybeRegisterDevice() async {
    try {
      // Only register if token exists
      final token = await FirebaseMessaging.instance.getToken();
      if (token == null) return;
      final packageInfo = await PackageInfo.fromPlatform();
      final platform =
          Platform.isAndroid ? 'android' : (Platform.isIOS ? 'ios' : 'unknown');

      await _notifRepo.registerDevice(token, platform, packageInfo.version);
      print('[AuthBloc] device token registered');
    } catch (e) {
      print('[AuthBloc] register device failed: $e');
    }
  }

  Future<void> _maybeUnregisterDevice() async {
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token == null) return;
      await _notifRepo.unregisterDevice(token);
      print('[AuthBloc] device token unregistered');
    } catch (e) {
      print('[AuthBloc] unregister device failed: $e');
    }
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

      if (user != null) {
        emit(AuthAuthenticated(user: user));
        _maybeRegisterDevice();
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
      //register device after login
      _maybeRegisterDevice();
    } catch (err) {
      emit(AuthError(message: err.toString()));
      await Future.delayed(const Duration(seconds: 1));
      if (state is AuthError) emit(AuthUnauthenticated());
    }
  }

  /* ───────── Manual logout (menu button) ───────── */
  Future<void> _onLogout(LogoutEvent _, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    await _maybeUnregisterDevice();
    await _repo.clearRememberedEmail();

    await _repo.logout();
    emit(AuthUnauthenticated());
  }

  /* ───────── Profile updated (from profile screen) ───────── */
  Future<void> _onProfileUpdated(
    ProfileUpdatedEvent e,
    Emitter<AuthState> emit,
  ) async {
    try {
      await _repo.saveLocalUser(e.user);
      emit(AuthAuthenticated(user: e.user));
    } catch (e) {
      print('[AuthBloc] Failed to save updated profile: $e');
    }
  }
}
