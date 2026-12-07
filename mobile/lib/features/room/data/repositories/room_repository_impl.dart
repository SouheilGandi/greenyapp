import 'package:dio/dio.dart';
import 'package:greenyapp/features/alerts/data/models/alert_counts.dart';

import 'package:greenyapp/features/room/data/models/monitoring.dart';
import 'package:greenyapp/features/room/data/datasources/room_real_time_datasource.dart';
import 'package:greenyapp/features/room/data/datasources/room_remote_data_source.dart';
import 'package:greenyapp/features/room/data/models/room.dart';
import 'package:greenyapp/features/room/domain/repositories/room_repository.dart';
import 'package:intl/intl.dart';
import 'package:rxdart/rxdart.dart';

class RoomRepositoryImpl implements RoomRepository {
  final RoomRemoteDataSource _remote;
  final RoomRealtimeDataSource _rtdb;

  RoomRepositoryImpl(this._remote, this._rtdb);

  /* ──────────────────────────────── LIVE STREAM ───────────────────────── */

  @override
  Stream<Room> watchRoom(String uid, String roomId) async* {
    // fetch full header once
    final header = await _remote.fetchRoomById(roomId).then((res) {
      final json = res.data['data'] as Map<String, dynamic>;
      json['roomId'] = roomId;
      return Room.fromJson(json);
    });
    // Emit the static header immediately so the UI can render quickly.
    yield header;

    //  live sub-streams from RTDB
    final mon$ = _rtdb.watchMonitoring(uid, roomId);
    final mode$ = _rtdb.watchMode(uid, roomId);
    final counts$ = _rtdb.watchAlertCounts(uid, roomId);

    yield* Rx.combineLatest3<Monitoring, String, AlertCounts, Room>(
      mon$,
      mode$,
      counts$,
      (mon, mode, counts) {
        final nowIso = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());
        return header.copyWith(
          monitoring: mon,
          mode: mode,
          warnings: counts.warnings,
          criticalAlerts: counts.critical,
          lastUpdated: nowIso,
        );
      },
    ).distinct();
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

extension on Room {
  Room copyWith({
    Monitoring? monitoring,
    String? mode,
    int? warnings,
    int? criticalAlerts,
    String? lastUpdated,
  }) => Room(
    roomId: roomId,
    name: name,
    mode: mode ?? this.mode,
    monitoring: monitoring ?? this.monitoring,
    lastUpdated: lastUpdated ?? this.lastUpdated,
    connected: connected,
    warnings: warnings ?? this.warnings,
    criticalAlerts: criticalAlerts ?? this.criticalAlerts,
    alerts: alerts,
  );
}
