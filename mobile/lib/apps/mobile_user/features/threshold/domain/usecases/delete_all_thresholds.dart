import 'package:greenyapp/shared/core/types/result.dart';
import 'package:greenyapp/apps/mobile_user/features/threshold/domain/repositories/threshold_repository.dart';

class DeleteAllThresholds {
  const DeleteAllThresholds(this._repo);
  final ThresholdRepository _repo;
  Future<Result<void>> call(String roomId) => _repo.deleteAll(roomId);
}
