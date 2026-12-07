part of 'monitoring_bloc.dart';

abstract class MonitoringEvent extends Equatable {
  const MonitoringEvent();

  @override
  List<Object> get props => [];
}

class StartMonitoring extends MonitoringEvent {
  final String roomId;
  const StartMonitoring(this.roomId);
  @override
  List<Object> get props => [roomId];
}

/// Stop listening (e.g. when page is disposed)
class StopMonitoring extends MonitoringEvent {
  const StopMonitoring();
}

class RefreshMonitoring extends MonitoringEvent {
  final String roomId;
  const RefreshMonitoring(this.roomId);

  @override
  List<Object> get props => [roomId];
}
