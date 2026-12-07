// lib/features/notifications/data/datasources/alerts_rtdb_datasource.dart
import 'dart:async';
import 'package:firebase_database/firebase_database.dart';
import 'package:greenyapp/apps/mobile_user/features/notifications/data/models/notifications_model.dart';

class AlertsRtdbDatasource {
  final FirebaseDatabase _db;
  final String userId;

  AlertsRtdbDatasource(this._db, {required this.userId});

  Stream<NotificationModel> subscribeActiveAlerts() {
    final ref = _db.ref('alerts/$userId/active');
    // stream of child added and changed.
    final controller = StreamController<NotificationModel>();

    void childHandler(DatabaseEvent event) {
      final key = event.snapshot.key;
      final val = event.snapshot.value;
      if (key != null && val is Map) {
        final map = Map<String, dynamic>.from(
          val.map((k, v) => MapEntry(k.toString(), v)),
        );
        final model = NotificationModel.fromRtdb(map, key);
        controller.add(model);
      }
    }

    final subAdd = ref.onChildAdded.listen(childHandler);
    final subChange = ref.onChildChanged.listen(childHandler);

    controller.onCancel = () async {
      await subAdd.cancel();
      await subChange.cancel();
      await controller.close();
    };

    return controller.stream;
  }

  void dispose() {}
}
