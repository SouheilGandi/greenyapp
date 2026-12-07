import 'dart:async';
import 'package:greenyapp/apps/mobile_user/features/alerts/data/repositories/seen_repository.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/domain/entities/alert_dto.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/domain/repositories/alert_repository.dart';

class AlertsRtdbAggregator {
  final AlertRepository repository;

  AlertsRtdbAggregator(this.repository);

  Stream<List<AlertDto>> subscribeRoomAsDtos(
    String roomId,
    SeenRepository? seenRepo,
  ) {
    return repository.watchActiveRTDB(roomId).asyncMap((list) async {
      // map each AlertRt to AlertDto and check seen flag if seenRepo provided
      final result = <AlertDto>[];
      for (final rt in list) {
        final seen =
            (seenRepo != null)
                ? await seenRepo.isSeen(roomId, rt.sensorName)
                : false;
        result.add(AlertDto.fromRt(rt, roomId, seen: seen));
      }
      // sort newest first
      result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return result;
    });
  }

  Stream<List<AlertDto>> subscribeAllRoomsAsDtos(
    List<String> rooms,
    SeenRepository? seenRepo,
  ) {
    if (rooms.isEmpty) return Stream.value(<AlertDto>[]);
    final controller = StreamController<List<AlertDto>>.broadcast();
    final Map<String, List<AlertDto>> latest = {};
    final Map<String, StreamSubscription<List<AlertDto>>> subs = {};

    void emitAggregate() {
      final aggregated = latest.values.expand((l) => l).toList();
      aggregated.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      controller.add(aggregated);
    }

    for (final r in rooms) {
      final sub = subscribeRoomAsDtos(r, seenRepo).listen(
        (list) {
          latest[r] = list;
          emitAggregate();
        },
        onError: (_) {
          // ignore individual room errors
        },
      );
      subs[r] = sub;
    }

    controller.onCancel = () async {
      for (final s in subs.values) {
        await s.cancel();
      }
      subs.clear();
      await controller.close();
    };

    return controller.stream;
  }
}
