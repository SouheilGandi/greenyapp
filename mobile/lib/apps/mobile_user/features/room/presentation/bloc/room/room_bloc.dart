import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'room_event.dart';
import 'room_state.dart';
import 'package:greenyapp/apps/mobile_user/features/room/domain/repositories/room_repository.dart';

import 'dart:async';

class RoomBloc extends Bloc<RoomEvent, RoomState> {
  final RoomRepository _repo = GetIt.instance<RoomRepository>();
  Timer? _connectionTimer;

  RoomBloc() : super(RoomInitial()) {
    on<LoadRooms>(_onLoadRooms);
    on<RoomConnectionUpdated>(_onRoomConnectionUpdated);
    on<ClearRooms>((event, emit) => emit(RoomInitial()));
  }

  Future<void> _onLoadRooms(LoadRooms event, Emitter<RoomState> emit) async {
    print('🔄 [RoomBloc] LoadRooms event received');
    emit(RoomLoading());
    try {
      final rooms = await _repo.getAllRooms();
      print('✅ [RoomBloc] Fetched ${rooms.length} rooms');
      emit(RoomLoadSuccess(rooms));

      //Start a periodic timer to check connection status
      _connectionTimer?.cancel();
      _connectionTimer = Timer.periodic(const Duration(seconds: 3), (_) {
        final currentState = state;
        if (currentState is RoomLoadSuccess) {
          final updatedRooms =
              currentState.rooms.map((room) {
                final lastUpdated = _parseLastUpdated(room.lastUpdated);
                final isConnected =
                    lastUpdated != null &&
                    DateTime.now().difference(lastUpdated).inSeconds <= 5;
                return room.copyWith(connected: isConnected);
              }).toList();

          add(RoomConnectionUpdated(updatedRooms));
        }
      });
    } catch (error) {
      print('❌ [RoomBloc] Error fetching rooms: $error');
      emit(RoomLoadFailure(error.toString()));
    }
  }

  void _onRoomConnectionUpdated(
    RoomConnectionUpdated event,
    Emitter<RoomState> emit,
  ) {
    final currentState = state;
    if (currentState is RoomLoadSuccess) {
      emit(RoomLoadSuccess(event.updatedRooms));
    }
  }

  DateTime? _parseLastUpdated(String? lastUpdated) {
    if (lastUpdated == null || lastUpdated.isEmpty) return null;
    try {
      return DateTime.parse(lastUpdated);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> close() {
    _connectionTimer?.cancel();
    return super.close();
  }
}
