import 'dart:async';
import 'package:greenyapp/features/alerts/data/datasources/alert_realtime_datasource.dart';
import 'package:greenyapp/features/alerts/data/models/alert_rt.dart';
import 'package:greenyapp/features/alerts/domain/repositories/alert_repository.dart';

class AlertRepositoryImpl implements AlertRepository {
  AlertRepositoryImpl(this._rtdbDataSource);
  final AlertRtdbDataSource _rtdbDataSource;

  //RTDB
  @override
  Stream<List<AlertRt>> watchActiveRTDB(String roomId) =>
      _rtdbDataSource.watchActiveRTDB(roomId);
}
