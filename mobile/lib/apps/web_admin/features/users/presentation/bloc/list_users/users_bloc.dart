import 'package:bloc/bloc.dart';
import 'package:greenyapp/apps/web_admin/features/users/data/models/admin_user.dart';
import 'package:greenyapp/apps/web_admin/features/users/domain/repositories/admin_user_repository.dart';

part 'users_event.dart';
part 'users_state.dart';

class UsersBloc extends Bloc<UsersEvent, UsersState> {
  final AdminUserRepository _repo;

  UsersBloc(this._repo) : super(UsersInitial()) {
    on<UsersFetchRequested>((event, emit) async {
      emit(UsersLoading());
      try {
        final users = await _repo.getAllUsers();
        emit(UsersLoaded(allUsers: users, users: users));
      } catch (e) {
        emit(UsersError(e.toString()));
      }
    });

    on<UserDeleteRequested>((event, emit) async {
      final current = state;
      if (current is! UsersLoaded) return;

      final prev = current;

      // Optimistic delete
      final updatedAll = List<AdminUser>.from(prev.allUsers)
        ..removeWhere((u) => u.id == event.userId);

      final filteredAfterDelete = _filterUsers(updatedAll, prev.searchQuery);

      emit(prev.copyWith(allUsers: updatedAll, users: filteredAfterDelete));

      try {
        await _repo.deleteUser(event.userId);
        final fresh = await _repo.getAllUsers();
        final freshFiltered = _filterUsers(fresh, prev.searchQuery);

        emit(prev.copyWith(allUsers: fresh, users: freshFiltered));
      } catch (e) {
        // revert to previous list and show error
        emit(prev);
        emit(UsersError(e.toString()));
      }
    });

    on<UsersSearchQueryChanged>((event, emit) {
      final current = state;
      if (current is! UsersLoaded) return;

      final filtered = _filterUsers(current.allUsers, event.query);

      emit(current.copyWith(searchQuery: event.query, users: filtered));
    });
  }

  List<AdminUser> _filterUsers(List<AdminUser> source, String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return List<AdminUser>.from(source);

    return source.where((user) {
      final email = (user.email).toLowerCase();
      final firstName = (user.firstName ?? '').toLowerCase();
      final lastName = (user.lastName ?? '').toLowerCase();

      return email.contains(q) || firstName.contains(q) || lastName.contains(q);
    }).toList();
  }
}
