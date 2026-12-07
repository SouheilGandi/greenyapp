import 'package:greenyapp/features/alerts/data/models/alert_rt.dart';

abstract class AlertRepository {
  //RTDB
  Stream<List<AlertRt>> watchActiveRTDB(String roomId);
}
