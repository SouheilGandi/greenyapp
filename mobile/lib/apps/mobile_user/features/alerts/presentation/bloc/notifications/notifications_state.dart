part of 'notifications_bloc.dart';

class NotificationsState {
  final bool loading;
  final bool onlyUnseen;
  final List<AlertDto> activeAlerts;
  final List<AlertDto> history; //filtered to time range
  final List<AlertDto> historyRaw; //Raw from server , kept for rifeltering
  final String mainFilter; // 'all'|'resolved'|'active'|'messages'
  final String roomFilter; // 'all' or roomId
  final String timeFilter; // 'month'|'week'|'day'
  final String? error;

  const NotificationsState({
    this.loading = false,
    this.onlyUnseen = false,
    this.activeAlerts = const [],
    this.history = const [],
    this.historyRaw = const [],
    this.mainFilter = 'all',
    this.roomFilter = 'all',
    this.timeFilter = 'month',
    this.error,
  });

  NotificationsState copyWith({
    bool? loading,
    List<AlertDto>? activeAlerts,
    List<AlertDto>? history,
    List<AlertDto>? historyRaw,
    String? mainFilter,
    String? roomFilter,
    String? timeFilter,
    String? error,
    bool? onlyUnseen,
  }) {
    return NotificationsState(
      loading: loading ?? this.loading,
      activeAlerts: activeAlerts ?? this.activeAlerts,
      history: history ?? this.history,
      historyRaw: historyRaw ?? this.historyRaw,
      mainFilter: mainFilter ?? this.mainFilter,
      roomFilter: roomFilter ?? this.roomFilter,
      timeFilter: timeFilter ?? this.timeFilter,
      onlyUnseen: onlyUnseen ?? this.onlyUnseen,
      error: error,
    );
  }

  List<Object?> get props => [
    loading,
    activeAlerts,
    history,
    historyRaw,
    mainFilter,
    roomFilter,
    timeFilter,
    error,
  ];
}
