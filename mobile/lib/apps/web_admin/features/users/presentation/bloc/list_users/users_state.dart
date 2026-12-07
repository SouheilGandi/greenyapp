part of 'users_bloc.dart';

abstract class UsersState {}

class UsersInitial extends UsersState {}

class UsersLoading extends UsersState {}

class UsersLoaded extends UsersState {
  final List<AdminUser> users;
  final List<AdminUser> allUsers;
  final String searchQuery;
  UsersLoaded({
    required this.users,
    required this.allUsers,
    this.searchQuery = '',
  });
  UsersLoaded copyWith({
    List<AdminUser>? users,
    List<AdminUser>? allUsers,
    String? searchQuery,
  }) {
    return UsersLoaded(
      users: users ?? this.users,
      allUsers: allUsers ?? this.allUsers,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class UsersError extends UsersState {
  final String message;
  UsersError(this.message);
}
