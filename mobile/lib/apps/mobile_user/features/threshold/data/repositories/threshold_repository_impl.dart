import 'package:dio/dio.dart';
import 'package:greenyapp/shared/core/errors/failures.dart';
import 'package:greenyapp/shared/core/network/network_config.dart';
import 'package:greenyapp/shared/core/types/result.dart';
import 'package:greenyapp/apps/mobile_user/features/threshold/data/datasources/threshold_remote_data_source_impl.dart';
import 'package:greenyapp/apps/mobile_user/features/threshold/data/models/threshold.dart';
import 'package:greenyapp/apps/mobile_user/features/threshold/domain/repositories/threshold_repository.dart';

class ThresholdRepositoryImpl extends ThresholdRepository {
  final ThresholdRemoteDataSource _remote;

  ThresholdRepositoryImpl(this._remote);

  @override
  Future<Result<List<Threshold>>> getThresholds(String roomId) async {
    try {
      final list = await _remote.fetchThresholds(roomId);
      return Success(list);
    } on DioException catch (e) {
      return Error(NetworkExceptionHandler.handleDioException(e));
    } on Exception catch (e) {
      return Error(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<Threshold>> saveThreshold(
    String roomId,
    Threshold threshold,
  ) async {
    try {
      final saved = await _remote.saveThreshold(roomId, threshold);
      return Success(saved);
    } on DioException catch (e) {
      return Error(NetworkExceptionHandler.handleDioException(e));
    } on Exception catch (e) {
      return Error(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<void>> deleteOne(String roomId, String thresholdId) async {
    try {
      await _remote.deleteOneThreshold(roomId, thresholdId);
      return const Success(null);
    } on DioException catch (e) {
      return Error(NetworkExceptionHandler.handleDioException(e));
    } on Exception catch (e) {
      return Error(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Result<void>> deleteAll(String roomId) async {
    try {
      await _remote.deleteAllThresholds(roomId);
      return const Success(null);
    } on DioException catch (e) {
      return Error(NetworkExceptionHandler.handleDioException(e));
    } on Exception catch (e) {
      return Error(ServerFailure(message: e.toString()));
    }
  }
}
