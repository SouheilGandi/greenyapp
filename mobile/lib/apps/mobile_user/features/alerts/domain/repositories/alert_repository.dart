import 'package:greenyapp/apps/mobile_user/features/alerts/data/models/alert.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/data/models/alert_rt.dart';

abstract class AlertRepository {
  //RTDB
  Stream<List<AlertRt>> watchActiveRTDB(String roomId);
  //REST
  Future<List<Alert>> fetchAllAlertsHistory();
  Future<List<Alert>> fetchAlertHistory(String roomId);
}
