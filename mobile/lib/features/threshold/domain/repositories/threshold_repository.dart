import 'package:greenyapp/core/types/result.dart';
import 'package:greenyapp/features/threshold/data/models/threshold.dart';

abstract class ThresholdRepository {
  Future<Result<List<Threshold>>> getThresholds(String roomId);
  Future<Result<Threshold>> saveThreshold(String roomId, Threshold t);
  Future<Result<void>> deleteOne(String roomId, String thresholdId);
  Future<Result<void>> deleteAll(String roomId);
}
