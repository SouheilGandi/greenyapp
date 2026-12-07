part of 'alerts_bloc.dart';

sealed class AlertsState {
  const AlertsState();
}

class AlertsInitial extends AlertsState {
  const AlertsInitial();
}

class AlertsLoading extends AlertsState {
  const AlertsLoading();
}

class AlertsEmpty extends AlertsState {
  const AlertsEmpty();
}

class AlertsLoaded extends AlertsState {
  final List<AlertRt> alerts;
  const AlertsLoaded(this.alerts);
}

class AlertsError extends AlertsState {
  final String message;
  const AlertsError(this.message);
}
