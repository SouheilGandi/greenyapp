part of 'dashboard_bloc.dart';

class DashboardState extends Equatable {
  final bool loading;
  final String? error;

  final DashboardSummary? summary;
  final List<DashboardRoomOverview> rooms;
  final List<DashboardAlertOverview> activeAlerts;
  final List<AdminConversationOverview> recentChats;

  const DashboardState({
    this.loading = false,
    this.error,
    this.summary,
    this.rooms = const [],
    this.activeAlerts = const [],
    this.recentChats = const [],
  });
  DashboardState copyWith({
    bool? loading,
    String? error,
    DashboardSummary? summary,
    List<DashboardRoomOverview>? rooms,
    List<DashboardAlertOverview>? activeAlerts,
    List<AdminConversationOverview>? recentChats,
  }) {
    return DashboardState(
      loading: loading ?? this.loading,
      error: error,
      summary: summary ?? this.summary,
      rooms: rooms ?? this.rooms,
      activeAlerts: activeAlerts ?? this.activeAlerts,
      recentChats: recentChats ?? this.recentChats,
    );
  }

  @override
  List<Object?> get props => [
    loading,
    error,
    summary,
    rooms,
    activeAlerts,
    recentChats,
  ];
}

class DashboardInitial extends DashboardState {}
