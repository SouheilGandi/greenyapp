// lib/features/alerts/presentation/bloc/alerts_bloc.dart
import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/domain/repositories/alert_repository.dart';
import '../../../data/models/alert_rt.dart';

part 'alerts_event.dart';
part 'alerts_state.dart';

class AlertsBloc extends Bloc<AlertsEvent, AlertsState> {
  final AlertRepository repository;
  StreamSubscription<List<AlertRt>>? _sub;

  AlertsBloc({required this.repository}) : super(const AlertsInitial()) {
    on<AlertsStarted>(_onStarted);
    on<_AlertsStreamUpdated>(_onStreamUpdated);
  }

  Future<void> _onStarted(
    AlertsStarted event,
    Emitter<AlertsState> emit,
  ) async {
    emit(const AlertsLoading());

    await _sub?.cancel();
    _sub = repository
        .watchActiveRTDB(event.roomId)
        .listen(
          (alerts) {
            if (!isClosed) add(_AlertsStreamUpdated(alerts));
          },
          onError: (e) {
            if (!isClosed) emit(AlertsError(e.toString()));
          },
        );
  }

  void _onStreamUpdated(_AlertsStreamUpdated event, Emitter<AlertsState> emit) {
    emit(
      event.alerts.isEmpty ? const AlertsEmpty() : AlertsLoaded(event.alerts),
    );
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
