import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:greenyapp/apps/mobile_user/features/action/data/models/action.dart';
import 'package:greenyapp/apps/mobile_user/features/action/domain/repositories/actions_repository.dart';
import 'package:greenyapp/apps/mobile_user/features/action/presentation/bloc/action_event.dart';
import 'package:greenyapp/apps/mobile_user/features/action/presentation/bloc/action_state.dart';

class ActionBloc extends Bloc<ActionEvent, ActionState> {
  static const _allKeys = ['waterflow', 'nutrientA', 'nutrientB', 'phDown'];
  ActionBloc(this._repo) : super(const ActionInitial()) {
    on<ActionsStarted>(_onStart);
    on<ToggleAction>(_onToggle);
    on<StreamArrived>((e, emit) {
      // 👉 build a *complete* list, falling back to OFF for missing keys
      final byName = {for (final a in e.list) a.name: a};
      final merged = [
        for (final k in _allKeys)
          byName[k] ?? ActionItem(name: k, state: false),
      ];

      emit(ActionsLoaded(merged));
    });
    on<StreamFailed>((e, emit) => emit(ActionsError(e.message)));
  }

  final ActionsRepository _repo;
  StreamSubscription<List<ActionItem>>? _sub;

  /* ── 1. begin stream ──────────────────────────────────────────────── */
  Future<void> _onStart(ActionsStarted e, Emitter<ActionState> emit) async {
    emit(const ActionsLoading());

    final uid = fb.FirebaseAuth.instance.currentUser!.uid;

    // cancel previous subscription (if any)
    await _sub?.cancel();
    _sub = _repo
        .watch(uid, e.roomId)
        .listen(
          (list) => add(StreamArrived(list)),
          onError:
              (err, _) => add(
                StreamFailed(
                  err is Exception ? err.toString() : 'Unknown error',
                ),
              ),
        );
  }

  /* ── 2. user toggled a switch ─────────────────────────────────────── */
  Future<void> _onToggle(ToggleAction e, Emitter<ActionState> emit) =>
      _repo.toggle(e.roomId, e.name, e.state);

  /* ── 3. dispose ───────────────────────────────────────────────────── */
  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
