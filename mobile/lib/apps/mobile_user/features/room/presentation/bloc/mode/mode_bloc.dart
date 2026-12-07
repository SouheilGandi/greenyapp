import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:greenyapp/apps/mobile_user/features/room/domain/repositories/room_repository.dart';

part 'mode_event.dart';
part 'mode_state.dart';

class ModeBloc extends Bloc<ModeEvent, ModeState> {
  ModeBloc(this._repo) : super(ModeIdle()) {
    on<ModeToggleRequested>(_onToggle);
  }

  final RoomRepository _repo;

  Future<void> _onToggle(ModeToggleRequested e, Emitter<ModeState> emit) async {
    emit(ModeChanging());
    try {
      await _repo.changeRoomMode(e.roomId, e.mode);
      emit(const ModeChangedSuccess());
    } catch (err) {
      emit(ModeFailed(err.toString()));
    }
  }
}
