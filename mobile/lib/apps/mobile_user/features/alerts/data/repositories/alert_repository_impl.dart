import 'dart:async';
import 'package:greenyapp/apps/mobile_user/features/alerts/data/datasources/alert_realtime_datasource.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/data/datasources/alert_remote_datasource.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/data/models/alert.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/data/models/alert_rt.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/domain/repositories/alert_repository.dart';

class AlertRepositoryImpl implements AlertRepository {
  AlertRepositoryImpl(this._rtdbDataSource, this._remoteDataSource);
  final AlertRtdbDataSource _rtdbDataSource;
  final AlertRemoteDataSource _remoteDataSource;

  //RTDB
  @override
  Stream<List<AlertRt>> watchActiveRTDB(String roomId) =>
      _rtdbDataSource.watchActiveRTDB(roomId);

  @override
  Future<List<Alert>> fetchAlertHistory(String roomId) {
    return _remoteDataSource.fetchAlertHistory(roomId);
  }

  @override
  Future<List<Alert>> fetchAllAlertsHistory() {
    return _remoteDataSource.fetchAllAlertsHistory();
  }
}
