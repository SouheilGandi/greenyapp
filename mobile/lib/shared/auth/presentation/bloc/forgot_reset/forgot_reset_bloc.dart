import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:greenyapp/shared/auth/domain/usecases/request_password_reset_usecase.dart';
import 'package:greenyapp/shared/auth/domain/usecases/reset_password_usecase.dart';

part 'forgot_reset_event.dart';
part 'forgot_reset_state.dart';

class ForgotResetBloc extends Bloc<ForgotResetEvent, ForgotResetState> {
  final RequestPasswordResetUseCase requestUseCase;
  final ResetPasswordUseCase resetUseCase;

  ForgotResetBloc({required this.requestUseCase, required this.resetUseCase})
    : super(ForgotResetInitial()) {
    on<ForgotResetEvent>((event, emit) async {
      if (event is RequestPasswordResetEvent) {
        emit(ForgotResetLoading());
        try {
          await requestUseCase.call(event.email);
          emit(ForgotResetEmailSent(email: event.email));
        } catch (e, st) {
          debugPrint('RequestReset error: $e\n$st');
          final msg =
              (e is ArgumentError)
                  ? (e.message ?? 'Invalid input')
                  : (e.toString());
          emit(ForgotResetFailure(message: msg));
        }
      } else if (event is OTPVerifiedEvent) {
        // Just transition state - OTP verified, move to password screen
        emit(ForgotResetOTPVerified(email: event.email, otp: event.otp));
      } else if (event is SubmitNewPasswordEvent) {
        emit(ForgotResetLoading());
        try {
          await resetUseCase.call(
            email: event.email,
            otp: event.otp,
            password: event.password,
          );
          emit(const ForgotResetSuccess());
        } catch (e, st) {
          debugPrint('ResetPassword error: $e\n$st');
          final msg =
              (e is ArgumentError)
                  ? (e.message ?? 'Invalid input')
                  : (e.toString());
          emit(ForgotResetFailure(message: msg));
        }
      } else if (event is ForgotResetResetEvent) {
        emit(ForgotResetInitial());
      }
    });
  }
}
