part of 'forgot_reset_bloc.dart';

abstract class ForgotResetEvent {
  const ForgotResetEvent();
}

class RequestPasswordResetEvent extends ForgotResetEvent {
  final String email;
  const RequestPasswordResetEvent({required this.email});
}

class OTPVerifiedEvent extends ForgotResetEvent {
  final String email;
  final String otp;
  const OTPVerifiedEvent({required this.email, required this.otp});
}

class SubmitNewPasswordEvent extends ForgotResetEvent {
  final String email;
  final String otp;
  final String password;
  const SubmitNewPasswordEvent({
    required this.email,
    required this.otp,
    required this.password,
  });
}

class ForgotResetResetEvent extends ForgotResetEvent {}
