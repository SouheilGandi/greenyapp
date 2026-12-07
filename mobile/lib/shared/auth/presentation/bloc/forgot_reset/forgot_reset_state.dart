part of 'forgot_reset_bloc.dart';

abstract class ForgotResetState {
  const ForgotResetState();
}

class ForgotResetInitial extends ForgotResetState {}

class ForgotResetLoading extends ForgotResetState {}

class ForgotResetEmailSent extends ForgotResetState {
  final String email;
  final String message;
  const ForgotResetEmailSent({required this.email, this.message = 'OTP sent to your email'});
}

class ForgotResetOTPVerified extends ForgotResetState {
  final String email;
  final String otp;
  const ForgotResetOTPVerified({required this.email, required this.otp});
}

class ForgotResetSuccess extends ForgotResetState {
  final String message;
  const ForgotResetSuccess({this.message = 'Password reset successfully'});
}

class ForgotResetFailure extends ForgotResetState {
  final String message;
  const ForgotResetFailure({required this.message});
}
