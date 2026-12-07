import 'package:firebase_database/firebase_database.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/data/models/alert_counts.dart';
import 'package:greenyapp/apps/mobile_user/features/room/data/models/monitoring.dart';
import 'package:greenyapp/apps/mobile_user/features/room/data/models/room_config.dart';
import 'package:rxdart/rxdart.dart';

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

  //emiting status incrementation
  Stream<int> watchIncrement(String uid, String roomId) {
    return _db
        .ref('users/$uid/rooms/$roomId/status/increment')
        .onValue
        .map((e) {
          final v = e.snapshot.value;
          if (v == null) return null;
          if (v is int) return v;
          return int.parse(v.toString());
        })
        .where((v) => v != null)
        .cast<int>()
        .distinct();
  }

  //------------------------CONFIGURATION--------------------------------//

  //if config is missing then allow all
  Stream<RoomConfig> watchConfig(String uid, String roomId) {
    final ref = _db.ref('users/$uid/rooms/$roomId/config');
    return ref.onValue
        .map((e) {
          final v = e.snapshot.value;
          if (v is Map) {
            return RoomConfig.fromMap(Map<dynamic, dynamic>.from(v));
          }
          return RoomConfig.allEnabled;
        })
        .startWith(RoomConfig.allEnabled)
        .distinct((a, b) {
          bool sameSet(Set<String>? x, Set<String>? y) {
            if (x == null && y == null) return true;
            if (x == null || y == null) return false;
            if (x.length != y.length) return false;
            for (final k in x) {
              if (!y.contains(k)) return false;
            }
            return true;
          }

          return sameSet(a.enabledSensors, b.enabledSensors) &&
              sameSet(a.enabledActions, b.enabledActions);
        });
  }

  //watch the sensors fiter and alert counts
  Stream<Map<String, Map<String, dynamic>>> watchActiveAlertsRaw(
    String uid,
    String roomId,
  ) {
    final ref = _db.ref('users/$uid/rooms/$roomId/alerts');
    return ref.onValue
        .map((event) {
          final value = event.snapshot.value;
          if (value is Map) {
            final map = Map<String, dynamic>.from(value);
            return map.map(
              (k, v) => MapEntry(
                k,
                v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{},
              ),
            );
          }
          return <String, Map<String, dynamic>>{};
        })
        .startWith(const <String, Map<String, dynamic>>{});
  }

  //existing action keys under /actions
  Stream<Set<String>> watchActionKeys(String uid, String roomId) {
    final ref = _db.ref('users/$uid/rooms/$roomId/actions');
    return ref.onValue
        .map((event) {
          final value = event.snapshot.value;
          if (value is Map) {
            return Map<String, dynamic>.from(
              value,
            ).keys.map((e) => e.toString()).toSet();
          }
          return <String>{};
        })
        .startWith(<String>{})
        .distinct();
  }
}
