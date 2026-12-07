part of 'notifications_bloc.dart';

abstract class NotificationsEvent extends Equatable {
  const NotificationsEvent();
  @override
  List<Object?> get props => [];
}

class NotificationsStarted extends NotificationsEvent {
  final List<String> rooms;
  const NotificationsStarted(this.rooms);
  @override
  List<Object?> get props => [rooms];
}

class NotificationsActiveRtUpdated extends NotificationsEvent {
  final List<AlertDto> items;
  const NotificationsActiveRtUpdated(this.items);
  @override
  List<Object?> get props => [items];
}

//all rooms or specific room
class NotificationsRoomFilterChanged extends NotificationsEvent {
  final String roomId;
  const NotificationsRoomFilterChanged(this.roomId);
  @override
  List<Object?> get props => [roomId];
}

// 'all'|'resolved'|'active'|'messages'
class NotificationsMainFilterChanged extends NotificationsEvent {
  final String mainFilter;
  const NotificationsMainFilterChanged(this.mainFilter);
  @override
  List<Object?> get props => [mainFilter];
}

//monthly|weekly|daily
class NotificationsTimeFilterChanged extends NotificationsEvent {
  final String timeFilter;
  const NotificationsTimeFilterChanged(this.timeFilter);
  @override
  List<Object?> get props => [timeFilter];
}

// 'all' or specific room
class NotificationsLoadHistory extends NotificationsEvent {
  final String roomId;
  const NotificationsLoadHistory(this.roomId);
  @override
  List<Object?> get props => [roomId];
}

class NotificationsToggleSeen extends NotificationsEvent {
  final String roomId;
  final String sensorName;
  final bool seen;
  const NotificationsToggleSeen({
    required this.roomId,
    required this.sensorName,
    required this.seen,
  });
  @override
  List<Object?> get props => [roomId, sensorName, seen];
}

class NotificationsRefreshRequested extends NotificationsEvent {
  const NotificationsRefreshRequested();
}

class NotificationsOnlyUnseenChanged extends NotificationsEvent {
  final bool onlyUnseen;
  const NotificationsOnlyUnseenChanged(this.onlyUnseen);
  @override
  List<Object?> get props => [onlyUnseen];
}
