import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenyapp/apps/mobile_user/features/room/data/models/room.dart';
import 'package:greenyapp/apps/mobile_user/features/room/domain/repositories/room_repository.dart';

part 'monitoring_event.dart';
part 'monitoring_state.dart';

class MonitoringBloc extends Bloc<MonitoringEvent, MonitoringState> {
  final RoomRepository _repo;
  StreamSubscription<Room>? _sub;

  MonitoringBloc(this._repo) : super(MonitoringInitial()) {
    on<StartMonitoring>(_onStart);
    on<StopMonitoring>(_onStop);
    on<RefreshMonitoring>(_onRefreshMonitoring);
    on<_RoomArrived>((e, emit) => emit(MonitoringLoaded(e.room)));
    on<_RoomError>((e, emit) => emit(MonitoringError(e.msg)));
  }
  /* ───────── start listening ───────── */
  Future<void> _onStart(
    StartMonitoring e,
    Emitter<MonitoringState> emit,
  ) async {
    emit(MonitoringLoading());

    // 1️⃣ wait until Firebase delivers the (non-null) user
    final fbUser = await fb.FirebaseAuth.instance.authStateChanges().firstWhere(
      (u) => u != null,
    );
    final uid = fbUser!.uid;
    final path = 'users/$uid/rooms/${e.roomId}/monitoring';
    try {
      final snap = await FirebaseDatabase.instance.ref(path).get();
      debugPrint('✅ One-shot read succeeded → ${snap.value}');
    } on fb.FirebaseException catch (err) {
      debugPrint('❌ READ FAILED at $path → ${err.message}');
    }
    // 2️⃣ NOW we can safely subscribe with a proper uid
    _sub?.cancel();
    _sub = _repo
        .watchRoom(
          fbUser.uid,
          e.roomId,
        ) // ← uid comes from Firebase, never null
        .listen(
          (room) => add(_RoomArrived(room)),
          onError: (err) => add(_RoomError(err.toString())),
        );
  }

  /* ───────── stop listening ───────── */
  void _onStop(StopMonitoring e, Emitter<MonitoringState> emit) {
    _sub?.cancel();
    _sub = null;
    emit(MonitoringInitial());
  }

  /* ───────── refresh monitoring ───────── */
  Future<void> _onRefreshMonitoring(
    RefreshMonitoring e,
    Emitter<MonitoringState> emit,
  ) async {
    emit(MonitoringLoading());

    final fbUser = await fb.FirebaseAuth.instance.authStateChanges().firstWhere(
      (u) => u != null,
    );
    final uid = fbUser!.uid;

    _sub?.cancel();
    _sub = _repo
        .watchRoom(uid, e.roomId)
        .listen(
          (room) => add(_RoomArrived(room)),
          onError: (err) => add(_RoomError(err.toString())),
        );
  }

  /* ───────── clean up ───────── */
  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}

/* ───────────────────────── internal events (not exported) ─────────────── */

class _RoomArrived extends MonitoringEvent {
  final Room room;
  const _RoomArrived(this.room);
  @override
  List<Object> get props => [room];
}

class _RoomError extends MonitoringEvent {
  final String msg;
  const _RoomError(this.msg);
  @override
  List<Object> get props => [msg];
}
