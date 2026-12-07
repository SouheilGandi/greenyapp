import 'package:bloc/bloc.dart';
import 'package:greenyapp/apps/web_admin/features/users/data/models/admin_room.dart';
import 'package:greenyapp/apps/web_admin/features/users/data/models/admin_user.dart';
import 'package:greenyapp/apps/web_admin/features/users/domain/repositories/admin_user_repository.dart';

part 'edit_user_event.dart';
part 'edit_user_state.dart';

class EditUserBloc extends Bloc<EditUserEvent, EditUserState> {
  final AdminUserRepository _repo;
  AdminUser? _initialUser;

  EditUserBloc(this._repo) : super(const EditUserState()) {
    on<EditUserStarted>(_onStarted);
    on<EditUserInfoChanged>(_onInfoChanged);
    on<EditRoomsChanged>(_onRoomsChanged);
    on<EditSelectionsChanged>(_onSelectionsChanged);
    on<EditUserSubmitted>(_onSubmitted);
  }
  //bootstrap
  Future<void> _onStarted(
    EditUserStarted event,
    Emitter<EditUserState> emit,
  ) async {
    _initialUser = event.user;
    final initRooms = await _repo.getUserRooms(event.user.id);
    final drafts = initRooms
        .map((r) => {'name': r.name, 'mode': r.mode})
        .toList(growable: false);

    emit(
      state.copyWith(
        userId: event.user.id,
        email: event.user.email,
        firstName: event.user.firstName,
        lastName: event.user.lastName,
        phoneNumber: event.user.phoneNumber,
        avatar: event.user.avatar,
        initialRooms: initRooms,
        draftRooms: drafts,
        roomsValid: _validateRooms(drafts),
        selectionsLoading: true,
        selectionsReady: false,
        submitting: false,
        done: false,
        error: null,
      ),
    );

    try {
      final origS = <String, List<String>>{};
      final origA = <String, List<String>>{};
      final futures = <Future<void>>[];
      for (final r in initRooms) {
        futures.add(
          _repo.getRoomSensors(userId: event.user.id, roomId: r.id).then((
            list,
          ) {
            origS[r.id] = List<String>.from(list);
          }),
        );
        futures.add(
          _repo.getRoomActions(userId: event.user.id, roomId: r.id).then((
            list,
          ) {
            origA[r.id] = List<String>.from(list);
          }),
        );
      }
      await Future.wait(futures);

      final draftS = <int, List<String>>{};
      final draftA = <int, List<String>>{};
      for (var i = 0; i < initRooms.length; i++) {
        final id = initRooms[i].id;
        draftS[i] = origS[id] ?? const <String>[];
        draftA[i] = origA[id] ?? const <String>[];
      }
      emit(
        state.copyWith(
          origSensorsByRoomId: origS,
          origActionsByRoomId: origA,
          draftActionsByIndex: draftA,
          draftSensorsByIndex: draftS,
          selectionsLoading: false,
          selectionsReady: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          selectionsLoading: false,
          selectionsReady: false,
          error: e.toString(),
        ),
      );
    }
  }

  //users infos
  void _onInfoChanged(EditUserInfoChanged event, Emitter<EditUserState> emit) {
    emit(
      state.copyWith(
        email: event.email ?? state.email,
        password: event.password ?? state.password,
        firstName: event.firstName ?? state.firstName,
        lastName: event.lastName ?? state.lastName,
        phoneNumber: event.phoneNumber ?? state.phoneNumber,
        avatar: event.avatar ?? state.avatar,
      ),
    );
  }

  //rooms
  void _onRoomsChanged(EditRoomsChanged event, Emitter<EditUserState> emit) {
    emit(
      state.copyWith(
        draftRooms: event.rooms,
        roomsValid: _validateRooms(event.rooms),
      ),
    );
  }

  //selections changes
  void _onSelectionsChanged(
    EditSelectionsChanged event,
    Emitter<EditUserState> emit,
  ) {
    emit(
      state.copyWith(
        draftSensorsByIndex: event.sensorsByIndex,
        draftActionsByIndex: event.actionsByIndex,
      ),
    );
  }

  Future<void> _onSubmitted(
    EditUserSubmitted event,
    Emitter<EditUserState> emit,
  ) async {
    final init = _initialUser;
    if (init == null || state.userId == null) return;

    if (!state.roomsValid) {
      emit(state.copyWith(error: 'Please fill all room names.'));
      return;
    }

    emit(state.copyWith(submitting: true, error: null, done: false));

    try {
      String? diffOrNull(String? next, String? prev) {
        final a = (next ?? '').trim();
        final b = (prev ?? '').trim();
        return a.isEmpty || a == b ? null : a;
      }

      // user info (email locked)
      await _repo.updateUser(
        userId: state.userId!,
        email: null,
        password:
            (state.password ?? '').trim().isEmpty
                ? null
                : state.password!.trim(),
        firstName: diffOrNull(state.firstName, init.firstName),
        lastName: diffOrNull(state.lastName, init.lastName),
        phoneNumber: diffOrNull(state.phoneNumber, init.phoneNumber),
        avatar: diffOrNull(state.avatar, init.avatar),
      );

      // 2) rooms name/mode
      final initial = state.initialRooms;
      final drafts = state.draftRooms;
      for (var i = 0; i < initial.length; i++) {
        final room = initial[i];
        final newName = (drafts[i]['name'] ?? '').trim();
        final newMode = (drafts[i]['mode'] ?? '').trim();

        final nameDiff = diffOrNull(newName, room.name);
        final modeDiff = diffOrNull(newMode, room.mode);

        if (nameDiff != null || modeDiff != null) {
          await _repo.updateRoom(
            userId: state.userId!,
            roomId: room.id,
            name: nameDiff,
            mode: modeDiff,
          );
        }
      }

      // 3) sensors/actions
      bool changed(List<String> a, List<String> b) {
        if (a.length != b.length) return true;
        final sa = a.toSet(), sb = b.toSet();
        return sa.length != sb.length || sa.difference(sb).isNotEmpty;
      }

      final draftS = state.draftSensorsByIndex;
      final draftA = state.draftActionsByIndex;
      final origS = state.origSensorsByRoomId;
      final origA = state.origActionsByRoomId;

      for (var i = 0; i < initial.length; i++) {
        final room = initial[i];
        final newSensors = draftS[i] ?? const <String>[];
        final newActions = draftA[i] ?? const <String>[];
        final oldSensors = origS[room.id] ?? const <String>[];
        final oldActions = origA[room.id] ?? const <String>[];

        if (changed(newSensors, oldSensors)) {
          await _repo.setRoomSensors(
            userId: state.userId!,
            roomId: room.id,
            enabledSensors: newSensors,
          );
        }
        if (changed(newActions, oldActions)) {
          await _repo.setRoomActions(
            userId: state.userId!,
            roomId: room.id,
            enabledActions: newActions,
          );
        }
      }

      emit(state.copyWith(submitting: false, done: true));
    } catch (e) {
      emit(state.copyWith(submitting: false, error: e.toString(), done: false));
    }
  }

  static bool _validateRooms(List<Map<String, String>> rooms) {
    for (final r in rooms) {
      final n = (r['name'] ?? '').trim();
      if (n.isEmpty) return false;
    }
    return true;
  }
}
