part of 'web_auth_cubit.dart';

abstract class WebAuthState extends Equatable {
  const WebAuthState();

  @override
  List<Object?> get props => [];
}

//Initial/Unknown before bootstrap
class WebAuthUnknown extends WebAuthState {
  const WebAuthUnknown();
}

//UI loading
class WebAuthLoading extends WebAuthState {
  const WebAuthLoading();
}

//Authenticated admin
class WebAuthAuthenticated extends WebAuthState {
  final User user;
  const WebAuthAuthenticated(this.user);

  @override
  List<Object?> get props => [user];
}

/// Not authenticated or blocked by role
class WebAuthUnauthenticated extends WebAuthState {
  final String? message;
  const WebAuthUnauthenticated([this.message]);

  @override
  List<Object?> get props => [message];
}
