import 'package:bloc/bloc.dart';
import 'package:greenyapp/apps/web_admin/features/users/domain/repositories/admin_user_repository.dart';

part 'create_user_event.dart';
part 'create_user_state.dart';


class CreateUserBloc extends Bloc<CreateUserEvent, CreateUserState> {
  final AdminUserRepository _repo;
  CreateUserBloc(this._repo) : super(const CreateUserState()) {
    on<UserInfoChanged>((event, emit) {
      emit(
        state.copyWith(
          email: event.email,
          password: event.password,

          firstName: event.firstName,
          lastName: event.lastName,
          phoneNumber: event.phoneNumber,
          avatar: event.avatar,
        ),
      );
    });

    on<RoomsChanged>((event, emit) {
      emit(state.copyWith(rooms: event.rooms));
    });

    on<SensorsActionsChanged>((event, emit) {
      emit(
        state.copyWith(
          sensorsByIndex: event.sensorsByIndex,
          actionsByIndex: event.actionsByIndex,
        ),
      );
    });

    on<Submitted>((_, emit) async {
      if (state.submitting) return;

      if (state.email.isEmpty || state.password.isEmpty) {
        emit(state.copyWith(error: "Email and password are required"));
        return;
      }
      if (state.rooms.isEmpty) {
        emit(state.copyWith(error: "At least one room"));
        return;
      }
      // Extra guard – no blank room names
      final hasBlank = state.rooms.any((r) => r.name.trim().isEmpty);
      if (hasBlank) {
        emit(state.copyWith(error: "Please fill all room names"));
        return;
      }

      emit(state.copyWith(submitting: true, error: null));
      try {
        // 1) create user
        final createdUser = await _repo.createUser(
          email: state.email,
          password: state.password,
          firstName: state.firstName,
          lastName: state.lastName,
          phoneNumber: state.phoneNumber,
          avatar: state.avatar,
        );
        final userId = createdUser.id;

        // 2) create rooms + configs
        for (var i = 0; i < state.rooms.length; i++) {
          final r = state.rooms[i];
          final createdRoom = await _repo.createRoom(
            userId: userId,
            name: r.name,
            mode: r.mode,
          );
          final roomId = createdRoom.id;

          final sensors = state.sensorsByIndex[i] ?? const <String>[];
          final actions = state.actionsByIndex[i] ?? const <String>[];

          if (sensors.isNotEmpty) {
            await _repo.setRoomSensors(
              userId: userId,
              roomId: roomId,
              enabledSensors: sensors,
            );
          }
          if (actions.isNotEmpty) {
            await _repo.setRoomActions(
              userId: userId,
              roomId: roomId,
              enabledActions: actions,
            );
          }
        }

        emit(state.copyWith(submitting: false, done: true));
      } catch (e) {
        emit(state.copyWith(submitting: false, error: e.toString()));
      }
    });
  }
}
