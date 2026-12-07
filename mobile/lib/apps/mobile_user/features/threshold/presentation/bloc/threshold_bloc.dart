import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenyapp/shared/core/types/result.dart';
import 'package:greenyapp/apps/mobile_user/features/threshold/domain/usecases/get_thresholds.dart';
import 'package:greenyapp/apps/mobile_user/features/threshold/domain/usecases/save_threshold.dart';
import 'package:greenyapp/apps/mobile_user/features/threshold/domain/usecases/delete_one_threshold.dart';
import 'package:greenyapp/apps/mobile_user/features/threshold/domain/usecases/delete_all_thresholds.dart';
import 'threshold_event.dart';
import 'threshold_state.dart';

class ThresholdBloc extends Bloc<ThresholdEvent, ThresholdState> {
  ThresholdBloc({
    required GetThresholds getThresholds,
    required SaveThreshold saveThreshold,
    required DeleteOneThreshold deleteOne,
    required DeleteAllThresholds deleteAll,
  }) : _get = getThresholds,
       _save = saveThreshold,
       _deleteOne = deleteOne,
       _deleteAll = deleteAll,
       super(ThresholdInitial()) {
    on<ThresholdsStarted>(_onStarted);
    on<ThresholdSubmitted>(_onSubmitted);
    on<ThresholdDeleted>(_onDeleted);
    on<ThresholdDeleteAllPressed>(_onDeletedAll);
  }

  final GetThresholds _get;
  final SaveThreshold _save;
  final DeleteOneThreshold _deleteOne;
  final DeleteAllThresholds _deleteAll;

  // ---------------- handlers ----------------
  Future<void> _onStarted(
    ThresholdsStarted e,
    Emitter<ThresholdState> emit,
  ) async {
    emit(ThresholdLoading());
    final res = await _get(e.roomId);
    res.fold(
      (failure) => emit(ThresholdError((failure).message)),
      (list) => emit(ThresholdLoaded(list)),
    );
  }

  Future<void> _onSubmitted(
    ThresholdSubmitted e,
    Emitter<ThresholdState> emit,
  ) async {
    emit(ThresholdLoading());
    final res = await _save(e.roomId, e.threshold);
    if (res.isError) {
      emit(ThresholdError(res.failure!.message));
    } else {
      add(ThresholdsStarted(e.roomId));
    }
  }

  Future<void> _onDeleted(
    ThresholdDeleted e,
    Emitter<ThresholdState> emit,
  ) async {
    final res = await _deleteOne(e.roomId, e.thresholdId);
    if (res.isError) {
      emit(ThresholdError(res.failure!.message));
    } else {
      add(ThresholdsStarted(e.roomId));
    }
  }

  Future<void> _onDeletedAll(
    ThresholdDeleteAllPressed e,
    Emitter<ThresholdState> emit,
  ) async {
    final res = await _deleteAll(e.roomId);
    if (res.isError) {
      emit(ThresholdError(res.failure!.message));
    } else {
      add(ThresholdsStarted(e.roomId));
    }
  }
}
