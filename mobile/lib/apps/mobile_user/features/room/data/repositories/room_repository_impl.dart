import 'package:dio/dio.dart';

import 'package:greenyapp/apps/mobile_user/features/room/data/models/monitoring.dart';
import 'package:greenyapp/apps/mobile_user/features/room/data/datasources/room_real_time_datasource.dart';
import 'package:greenyapp/apps/mobile_user/features/room/data/datasources/room_remote_data_source.dart';
import 'package:greenyapp/apps/mobile_user/features/room/data/models/room.dart';
import 'package:greenyapp/apps/mobile_user/features/room/data/models/room_config.dart';
import 'package:greenyapp/apps/mobile_user/features/room/domain/repositories/room_repository.dart';
import 'package:rxdart/rxdart.dart';

class RoomRepositoryImpl implements RoomRepository {
  final RoomRemoteDataSource _remote;
  final RoomRealtimeDataSource _rtdb;

  RoomRepositoryImpl(this._remote, this._rtdb);

  /* ───────────────────────── LIVE STREAM ───────────────────────── */
  static const _offlineAfterMs = 11000;

  static const List<String> _sensorOrder = <String>[
    'air_humidity',
    'air_temperature',
    'air_co2',
    'air_tvoc',
    'water_ph',
    'water_ec',
    'water_temperature',
    'water_tds',
    'water_level',
  ];

  @override
  Stream<Room> watchRoom(String uid, String roomId) async* {
    Room header;
    try {
      final res = await _remote.fetchRoomById(roomId);
      final json = res.data['data'] as Map<String, dynamic>;
      json['roomId'] = roomId;
      header = Room.fromJson(json);
    } on DioException catch (e) {
      // If the room doesn't belong to this user, backend returns 404.
      if (e.response?.statusCode == 404) {
        // yield a minimal header so UI stays alive, the StreamBuilder will handle hiding
        header = Room(
          roomId: roomId,
          name: '—',
          mode: 'manual',
          monitoring: const Monitoring.empty(),
          lastUpdated: '',
          connected: false,
          warnings: 0,
          criticalAlerts: 0,
          alerts: const [],
        );
      } else {
        rethrow;
      }
    }

    yield header;

    //  live sub-streams from RTDB
    final mon$ = _rtdb
        .watchMonitoring(uid, roomId)
        .startWith(header.monitoring);
    final mode$ = _rtdb.watchMode(uid, roomId).startWith(header.mode);
    final inc$ = _rtdb.watchIncrement(uid, roomId);
    final cfg$ = _rtdb
        .watchConfig(uid, roomId)
        .startWith(
          const RoomConfig(
            enabledSensors: <String>{},
            enabledActions: <String>{},
          ),
        );
    final alertsRaw$ = _rtdb
        .watchActiveAlertsRaw(uid, roomId)
        .startWith(<String, Map<String, dynamic>>{});
    final actionKeys$ = _rtdb
        .watchActionKeys(uid, roomId)
        .startWith(<String>{});

    // Map increment events to the client "last seen" timestamp (ms)
    final Stream<int?> lastSeen$ = inc$
        .map<int?>((_) => DateTime.now().millisecondsSinceEpoch)
        .shareReplay(maxSize: 1)
        .startWith(null);

    // A 1-second tick to re-evaluate liveness even if no new increment arrives
    final tick$ = Stream<int>.periodic(
      const Duration(seconds: 1),
      (_) => DateTime.now().millisecondsSinceEpoch,
    ).startWith(DateTime.now().millisecondsSinceEpoch);

    // connected = (now - lastSeen) <= 11s; starts false until first increment
    final connected$ =
        Rx.combineLatest2<int?, int, bool>(lastSeen$, tick$, (seenMs, nowMs) {
          if (seenMs == null) return false;
          return (nowMs - seenMs) <= _offlineAfterMs;
        }).distinct();

    yield* Rx.combineLatest6<
      Monitoring,
      String,
      Map<String, Map<String, dynamic>>,
      bool,
      RoomConfig,
      Set<String>,
      Room
    >(mon$, mode$, alertsRaw$, connected$, cfg$, actionKeys$, (
      mon,
      mode,
      alertsRaw,
      connected,
      cfg,
      actionKeys,
    ) {
      final List<String> visibleSensors =
          (cfg.enabledSensors == null)
              ? List<String>.from(_sensorOrder)
              : _sensorOrder
                  .where((k) => cfg.enabledSensors!.contains(k))
                  .toList();
      int warnings = 0;
      int critical = 0;
      alertsRaw.forEach((_, m) {
        final status = (m['status'] as String?)?.toLowerCase();
        if (status != 'active') return;

        final sensorName =
            (m['sensorName'] as String?) ?? (m['sensor'] as String?);
        final bool allowed =
            (cfg.enabledSensors == null)
                ? true
                : (sensorName != null &&
                    cfg.enabledSensors!.contains(sensorName));
        if (!allowed) return;

        final type = (m['type'] as String?)?.toLowerCase();
        if (type == 'warning') warnings++;
        if (type == 'critical') critical++;
      });

      // Available actions = enabled ∩ existing keys under /actions
      final List<String> availableActions =
          (() {
            if (cfg.enabledActions == null) {
              final list = actionKeys.toList()..sort();
              return list;
            }
            final set = cfg.enabledActions!;
            final filtered = actionKeys.where((k) => set.contains(k)).toList();
            filtered.sort();
            return filtered;
          })();

      // Prefer ISO for simpler parsing downstream
      final lastUpdatedIso = DateTime.now().toIso8601String();

      return header.copyWith(
        monitoring: mon,
        mode: mode,
        warnings: warnings,
        criticalAlerts: critical,
        lastUpdated: lastUpdatedIso,
        connected: connected,
        visibleSensors: visibleSensors,
        availableActions: availableActions,
      );
    }).distinct();
  }

  /* ───────────────────────────── REST ENDPOINTS ────────────────────────── */
  @override
  Future<void> changeRoomMode(String roomId, String mode) =>
      _remote.changeMode(id: roomId, mode: mode);

  @override
  Future<List<Room>> getAllRooms() async {
    final Response resp = await _remote.fetchAllRooms();
    final data = resp.data as Map<String, dynamic>;
    final list = data['data'] as List<dynamic>;
    return list
        .map((e) => Room.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
  }

  @override
  Future<Room> getRoomById(String id) async {
    final Response resp = await _remote.fetchRoomById(id);
    final data = resp.data as Map<String, dynamic>;
    final json = data['data'] as Map<String, dynamic>;
    json['roomId'] = id;
    return Room.fromJson(json);
  }
}

extension on Room {}
