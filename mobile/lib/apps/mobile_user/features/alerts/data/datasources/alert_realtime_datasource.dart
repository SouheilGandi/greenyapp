import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:firebase_database/firebase_database.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/data/models/alert_rt.dart';

class AlertRtdbDataSource {
  final _db = FirebaseDatabase.instance;

  Stream<List<AlertRt>> watchActiveRTDB(String roomId) {
    final userId = fb.FirebaseAuth.instance.currentUser!.uid;
    final ref = _db.ref('users/$userId/rooms/$roomId/alerts');
    return ref.onValue.map((event) {
      final value = event.snapshot.value;
      final alerts = <AlertRt>[];
      if (value is Map) {
        value.forEach((sensorName, raw) {
          if (raw is Map) {
            alerts.add(
              AlertRt.fromJson({
                '_id': sensorName,
                'sensorName': raw['sensorName'],
                'type': raw['type'],
                'message': raw['message'],
                'measuredValue': raw['measuredValue'],
                'thresholdValue': raw['thresholdValue'],
                'status': 'active',
                'firstDetectedAt': raw['firstDetectedAt'],
                'lastBreachAt': raw['lastBreachAt'],
                'createdAt': raw['createdAt'],
                'updatedAt': raw['updatedAt'],
              }),
            );
          }
        });
      }
      return alerts;
    });
  }
}
