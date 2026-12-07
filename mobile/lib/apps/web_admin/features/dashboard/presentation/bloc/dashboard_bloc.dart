import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:greenyapp/apps/web_admin/features/chat/data/models/admin_conversation_overview.dart';
import 'package:greenyapp/apps/web_admin/features/dashboard/data/models/dashboard_alert_overview.dart';
import 'package:greenyapp/apps/web_admin/features/dashboard/data/models/dashboard_room_overview.dart';
import 'package:greenyapp/apps/web_admin/features/dashboard/data/models/dashboard_summary.dart';
import 'package:greenyapp/apps/web_admin/features/dashboard/domain/repositories/dashboard_repository.dart';

part 'dashboard_event.dart';
part 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final DashboardRepository _repo;
  DashboardBloc(this._repo) : super(const DashboardState()) {
    on<DashboardStarted>(_onStarted);
    on<DashboardRefreshed>(_onRefreshed);
  }
  Future<void> _onStarted(
    DashboardStarted event,
    Emitter<DashboardState> emit,
  ) async {
    await _load(emit, showLoading: true);
  }

  Future<void> _onRefreshed(
    DashboardRefreshed event,
    Emitter<DashboardState> emit,
  ) async {
    await _load(emit, showLoading: false);
  }

  Future<void> _load(
    Emitter<DashboardState> emit, {
    required bool showLoading,
  }) async {
    if (showLoading) {
      emit(state.copyWith(loading: true, error: null));
    } else {
      emit(state.copyWith(error: null));
    }

    try {
      final results = await Future.wait([
        _repo.getSummary(),
        _repo.getRoomsOverview(),
        _repo.getActiveAlerts(limit: 5),
        _repo.getRecentChats(limit: 5),
      ]);

      emit(
        state.copyWith(
          loading: false,
          summary: results[0] as DashboardSummary,
          rooms: results[1] as List<DashboardRoomOverview>,
          activeAlerts: results[2] as List<DashboardAlertOverview>,
          recentChats: results[3] as List<AdminConversationOverview>,
        ),
      );
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }
}
