import 'package:greenyapp/apps/mobile_user/features/alerts/data/models/alert_rt.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/domain/repositories/alert_repository.dart';

class WatchActiveAlertsRTDB {
  const WatchActiveAlertsRTDB(this._repository);
  final AlertRepository _repository;

  Stream<List<AlertRt>> call(String roomId) =>
      _repository.watchActiveRTDB(roomId);
}
