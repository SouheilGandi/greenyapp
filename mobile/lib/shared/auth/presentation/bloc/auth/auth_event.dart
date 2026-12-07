import 'package:equatable/equatable.dart';
import 'package:greenyapp/shared/auth/data/models/user_model.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class CheckAuthStatusEvent extends AuthEvent {}

class LoginEvent extends AuthEvent {
  final String email;
  final String password;
  final bool rememberMe;

  const LoginEvent(this.email, this.password, this.rememberMe);
  @override
  List<Object?> get props => [email, password, rememberMe];
}

class LogoutEvent extends AuthEvent {}

class ProfileUpdatedEvent extends AuthEvent {
  final User user;
  const ProfileUpdatedEvent({required this.user});
}
