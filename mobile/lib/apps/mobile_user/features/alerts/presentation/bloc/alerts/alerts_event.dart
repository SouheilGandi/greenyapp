part of 'alerts_bloc.dart';

sealed class AlertsEvent {
  const AlertsEvent();
}

class AlertsStarted extends AlertsEvent {
  final String roomId;
  const AlertsStarted(this.roomId);
}

class _AlertsStreamUpdated extends AlertsEvent {
  final List<AlertRt> alerts;
  const _AlertsStreamUpdated(this.alerts);
}
