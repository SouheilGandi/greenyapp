import 'package:firebase_database/firebase_database.dart';
import 'package:greenyapp/features/alerts/data/models/alert_counts.dart';
import 'package:greenyapp/features/room/data/models/monitoring.dart';

class RoomRealtimeDataSource {
  final _db = FirebaseDatabase.instance;

  /// Emits *only the monitoring map* every time it changes
  Stream<Monitoring> watchMonitoring(String uid, String roomId) {
    return _db
        .ref('users/$uid/rooms/$roomId/monitoring')
        .onValue
        .where((e) => e.snapshot.value is Map)
        .map(
          (e) => Monitoring.fromJson(
            Map<String, dynamic>.from(e.snapshot.value as Map),
          ),
        );
  }

  Stream<String> watchMode(String uid, String roomId) {
    return _db
        .ref('users/$uid/rooms/$roomId/mode')
        .onValue
        .where((e) => e.snapshot.value != null)
        .map((e) => (e.snapshot.value as String).toLowerCase())
        .distinct();
  }

  Stream<AlertCounts> watchAlertCounts(String uid, String roomId) {
    final ref = _db.ref('users/$uid/rooms/$roomId/alerts');
    return ref.onValue
        .map((event) {
          int warnings = 0;
          int critical = 0;

          final value = event.snapshot.value;
          if (value is Map) {
            final map = Map<String, dynamic>.from(value);
            map.forEach((_, raw) {
              if (raw is Map) {
                final m = Map<String, dynamic>.from(raw);
                final status = (m['status'] as String?)?.toLowerCase();
                if (status != "active") return;
                final type = (m['type'] as String?)?.toLowerCase();
                if (type == "warning") warnings++;
                if (type == "critical") critical++;
              }
            });
          }
          return AlertCounts(warnings: warnings, critical: critical);
        })
        .distinct(
          (a, b) => a.warnings == b.warnings && a.critical == b.critical,
        );
  }
}
