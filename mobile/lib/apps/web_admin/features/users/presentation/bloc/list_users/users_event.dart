part of 'users_bloc.dart';

abstract class UsersEvent {}

class UsersFetchRequested extends UsersEvent {}

class UserDeleteRequested extends UsersEvent {
  final String userId;
  UserDeleteRequested(this.userId);
}

class UsersSearchQueryChanged extends UsersEvent {
  final String query;
  UsersSearchQueryChanged(this.query);
}
