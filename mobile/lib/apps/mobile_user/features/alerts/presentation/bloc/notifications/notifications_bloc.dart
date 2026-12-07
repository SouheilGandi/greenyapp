import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/data/datasources/alerts_rtdb_aggregator.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/data/repositories/seen_repository.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/domain/entities/alert_dto.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/domain/repositories/alert_repository.dart';

part 'notifications_event.dart';
part 'notifications_state.dart';

class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  final AlertRepository alertRepository;
  final SeenRepository seenRepository;
  final AlertsRtdbAggregator aggregator;

  StreamSubscription<List<AlertDto>>? _rtdbSub;
  List<String> _rooms = [];

  NotificationsBloc({
    required this.alertRepository,
    required this.seenRepository,
    required this.aggregator,
  }) : super(NotificationsState()) {
    on<NotificationsStarted>(_onStarted);
    on<NotificationsActiveRtUpdated>(_onRtUpdated);
    on<NotificationsRoomFilterChanged>(_onRoomFilterChanged);
    on<NotificationsMainFilterChanged>(_onMainFilterChanged);
    on<NotificationsLoadHistory>(_onLoadHistory);
    on<NotificationsToggleSeen>(_onToggleSeen);
    on<NotificationsTimeFilterChanged>(_onTimeFilterChanged);
    on<NotificationsRefreshRequested>(_onRefresh);
    on<NotificationsOnlyUnseenChanged>((e, emit) {
      emit(state.copyWith(onlyUnseen: e.onlyUnseen));
    });
  }

  Future<void> _onStarted(
    NotificationsStarted event,
    Emitter<NotificationsState> emit,
  ) async {
    _rooms = List<String>.from(event.rooms);
    emit(state.copyWith(loading: true));
    _subscribeActive(roomId: state.roomFilter);
    await _onLoadHistory(NotificationsLoadHistory('all'), emit);
    emit(state.copyWith(loading: false));
  }

  void _subscribeActive({required String roomId}) {
    _rtdbSub?.cancel();
    if (roomId == 'all') {
      _rtdbSub = aggregator
          .subscribeAllRoomsAsDtos(_rooms, seenRepository)
          .listen((list) => add(NotificationsActiveRtUpdated(list)));
    } else {
      _rtdbSub = aggregator.subscribeRoomAsDtos(roomId, seenRepository).listen((
        list,
      ) {
        add(NotificationsActiveRtUpdated(list));
      });
    }
  }

  void _onRtUpdated(
    NotificationsActiveRtUpdated event,
    Emitter<NotificationsState> emit,
  ) {
    //replace with new snapshot ( sorted newest first in aggregator )
    emit(state.copyWith(activeAlerts: List<AlertDto>.from(event.items)));
  }

  void _onRoomFilterChanged(
    NotificationsRoomFilterChanged event,
    Emitter<NotificationsState> emit,
  ) {
    emit(state.copyWith(roomFilter: event.roomId));
    _subscribeActive(roomId: event.roomId);
    if (state.mainFilter == 'resolved') {
      add(NotificationsLoadHistory(event.roomId));
    }
  }

  void _onMainFilterChanged(
    NotificationsMainFilterChanged event,
    Emitter<NotificationsState> emit,
  ) {
    emit(state.copyWith(mainFilter: event.mainFilter));
    if (event.mainFilter == 'resolved') {
      add(NotificationsLoadHistory(state.roomFilter));
    }
  }

  Future<void> _onLoadHistory(
    NotificationsLoadHistory event,
    Emitter<NotificationsState> emit,
  ) async {
    emit(state.copyWith(loading: true, error: null));
    try {
      final List<AlertDto> mapped;
      if (event.roomId == 'all') {
        final list = await alertRepository.fetchAllAlertsHistory();
        //pull roomid from alert model dynamically
        mapped = list
            .map(
              (a) => AlertDto.fromApi(a, seen: false, roomIdFromContext: null),
            )
            .toList(growable: false);
      } else {
        final list = await alertRepository.fetchAlertHistory(event.roomId);
        mapped = list
            .map(
              (a) => AlertDto.fromApi(
                a,
                seen: false,
                roomIdFromContext: event.roomId,
              ),
            )
            .toList(growable: false);
      }
      // apply time filter (month/week/day)
      final filtered = _applyTimeFilterResolved(mapped, state.timeFilter);
      emit(
        state.copyWith(historyRaw: mapped, history: filtered, loading: false),
      );
    } catch (e) {
      emit(state.copyWith(error: e.toString(), loading: false));
    }
  }

  Future<void> _onToggleSeen(
    NotificationsToggleSeen event,
    Emitter<NotificationsState> emit,
  ) async {
    await seenRepository.setSeen(event.roomId, event.sensorName, event.seen);
    // update activeAlerts list state
    final updatedActive = state.activeAlerts
        .map(
          (a) =>
              (a.roomId == event.roomId && a.sensorName == event.sensorName)
                  ? a.copyWith(seen: event.seen)
                  : a,
        )
        .toList(growable: false);

    //update history view too
    final updatedHistory = state.history
        .map(
          (a) =>
              (a.roomId == event.roomId && a.sensorName == event.sensorName)
                  ? a.copyWith(seen: event.seen)
                  : a,
        )
        .toList(growable: false);

    emit(state.copyWith(activeAlerts: updatedActive, history: updatedHistory));
  }

  void _onTimeFilterChanged(
    NotificationsTimeFilterChanged event,
    Emitter<NotificationsState> emit,
  ) {
    // re-filter current history
    final filtered = _applyTimeFilterResolved(
      state.historyRaw,
      event.timeFilter,
    );
    emit(state.copyWith(timeFilter: event.timeFilter, history: filtered));
  }

  Future<void> _onRefresh(
    NotificationsRefreshRequested event,
    Emitter<NotificationsState> emit,
  ) async {
    if (state.mainFilter == 'resolved') {
      add(NotificationsLoadHistory(state.roomFilter));
    }
  }

  List<AlertDto> _applyTimeFilterResolved(
    List<AlertDto> list,
    String timeFilter,
  ) {
    final now = DateTime.now();

    bool inToday(AlertDto a) {
      final d = _resolvedRef(a);
      return d.year == now.year && d.month == now.month && d.day == now.day;
    }

    if (timeFilter == 'day') {
      return list.where(inToday).toList(growable: false);
    } else if (timeFilter == 'week') {
      // Monday start of week
      final startOfWeek = DateTime(
        now.year,
        now.month,
        now.day,
      ).subtract(Duration(days: now.weekday - 1));
      return list
          .where((a) => _resolvedRef(a).isAfter(startOfWeek))
          .toList(growable: false);
    } else {
      // month = last 30 days
      final cutoff = now.subtract(const Duration(days: 30));
      return list
          .where((a) => _resolvedRef(a).isAfter(cutoff))
          .toList(growable: false);
    }
  }

  DateTime _resolvedRef(AlertDto a) => a.resolvedAt ?? a.lastBreachAt;

  @override
  Future<void> close() {
    _rtdbSub?.cancel();
    return super.close();
  }
}
