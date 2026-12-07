import 'package:flutter/foundation.dart';
import 'package:greenyapp/apps/mobile_user/features/action/data/datasources/action_real_time_datasource.dart';
import 'package:greenyapp/apps/mobile_user/features/action/data/datasources/action_remote_datasource.dart';
import 'package:greenyapp/apps/mobile_user/features/action/data/models/action.dart';
import 'package:greenyapp/apps/mobile_user/features/action/domain/repositories/actions_repository.dart';
import 'package:rxdart/rxdart.dart';

class RoomActionsRepoImpl extends ActionsRepository {
  RoomActionsRepoImpl(this._remote, this._rtdb);
  final ActionRemoteDatasource _remote;
  final ActionRealtimeDatasource _rtdb;

  @override
  Stream<List<ActionItem>> watch(String uid, String roomId) => Rx.merge([
    Stream.fromFuture(_remote.fetch(roomId)), // once
    _rtdb.watch(uid, roomId), // live
  ]).distinct(listEquals);

  @override
  Future<void> toggle(String roomId, String name, bool state) =>
      _remote.toggle(roomId, name, state);
}
