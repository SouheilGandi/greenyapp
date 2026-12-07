import 'package:greenyapp/shared/core/types/result.dart';
import 'package:greenyapp/apps/mobile_user/features/threshold/data/models/threshold.dart';
import 'package:greenyapp/apps/mobile_user/features/threshold/domain/repositories/threshold_repository.dart';

class GetThresholds {
  const GetThresholds(this._repo);
  final ThresholdRepository _repo;
  Future<Result<List<Threshold>>> call(String roomId) =>
      _repo.getThresholds(roomId);
}
