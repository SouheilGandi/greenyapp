import 'package:greenyapp/shared/core/types/result.dart';
import 'package:greenyapp/apps/mobile_user/features/threshold/data/models/threshold.dart';
import 'package:greenyapp/apps/mobile_user/features/threshold/domain/repositories/threshold_repository.dart';

class SaveThreshold {
  const SaveThreshold(this._repo);
  final ThresholdRepository _repo;
  Future<Result<Threshold>> call(String roomId, Threshold t) =>
      _repo.saveThreshold(roomId, t);
}
