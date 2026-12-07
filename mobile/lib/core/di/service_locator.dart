import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:greenyapp/core/network/dio_client.dart';
import 'package:greenyapp/features/action/data/datasources/action_real_time_datasource.dart';
import 'package:greenyapp/features/action/data/datasources/action_remote_datasource.dart';
import 'package:greenyapp/features/action/data/repositories/actions_repository_impl.dart';
import 'package:greenyapp/features/action/domain/repositories/actions_repository.dart';
import 'package:greenyapp/features/action/presentation/bloc/action_bloc.dart';
import 'package:greenyapp/features/alerts/data/datasources/alert_realtime_datasource.dart';
import 'package:greenyapp/features/alerts/data/repositories/alert_repository_impl.dart';
import 'package:greenyapp/features/alerts/domain/repositories/alert_repository.dart';
import 'package:greenyapp/features/alerts/presentation/bloc/alerts_bloc.dart';
import 'package:greenyapp/features/auth/data/datasources/auth_data_source.dart';
import 'package:greenyapp/features/auth/data/repositories/auth/auth_repository_impl.dart';
import 'package:greenyapp/features/auth/domain/repositories/auth/auth_repository.dart';
import 'package:greenyapp/features/auth/domain/usecases/auth/get_remembered_email_usecase.dart';
import 'package:greenyapp/features/auth/domain/usecases/auth/get_remembered_email_usecase_impl.dart';
import 'package:greenyapp/features/auth/presentation/bloc/auth/auth_bloc.dart';
import 'package:greenyapp/features/disease/data/datasources/disease_detection_remote_datasource.dart';
import 'package:greenyapp/features/disease/data/repositories/disease_detection_repository_impl.dart';
import 'package:greenyapp/features/disease/domain/repositories/disease_detection_repository.dart';
import 'package:greenyapp/features/disease/presentation/bloc/disease_bloc.dart';
import 'package:greenyapp/features/notification/data/repositories/notification_repository.dart';
import 'package:greenyapp/features/room/data/datasources/room_real_time_datasource.dart';
import 'package:greenyapp/features/room/data/datasources/room_remote_data_source.dart';
import 'package:greenyapp/features/room/data/repositories/room_repository_impl.dart';
import 'package:greenyapp/features/room/domain/repositories/room_repository.dart';
import 'package:greenyapp/features/room/presentation/bloc/mode/mode_bloc.dart';
import 'package:greenyapp/features/room/presentation/bloc/room/room_bloc.dart';
import 'package:greenyapp/features/room/presentation/bloc/monitoring/monitoring_bloc.dart';
import 'package:greenyapp/features/threshold/data/datasources/threshold_remote_data_source_impl.dart';
import 'package:greenyapp/features/threshold/data/repositories/threshold_repository_impl.dart';
import 'package:greenyapp/features/threshold/domain/repositories/threshold_repository.dart';
import 'package:greenyapp/features/threshold/domain/usecases/delete_all_thresholds.dart';
import 'package:greenyapp/features/threshold/domain/usecases/delete_one_threshold.dart';
import 'package:greenyapp/features/threshold/domain/usecases/get_thresholds.dart';
import 'package:greenyapp/features/threshold/domain/usecases/save_threshold.dart';
import 'package:greenyapp/features/threshold/presentation/bloc/threshold_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // Core and network
  sl.registerSingleton(Dio());
  sl.registerLazySingleton(() => DioClient(sl<Dio>()));

  // ===== Authentication =====

  // 1. Data source
  sl.registerLazySingleton<AuthDataSource>(
    () => AuthDataSourceImpl(sl<DioClient>()),
  );

  // 2. Repository
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(sl<AuthDataSource>()),
  );

  // 3. Bloc
  sl.registerFactory(() => AuthBloc(authRepository: sl()));

  // 4. Use cases
  sl.registerLazySingleton<GetRememberedEmailUsecase>(
    () => GetRememberedEmailUseCaseImpl(sl<AuthRepository>()),
  );

  // ===== Room =====

  // Data source
  sl.registerLazySingleton<RoomRemoteDataSource>(
    () => RoomRemoteDataSourceImpl(sl<DioClient>()),
  );
  sl.registerLazySingleton<RoomRealtimeDataSource>(
    () => RoomRealtimeDataSource(),
  );

  // Repository
  sl.registerLazySingleton<RoomRepository>(
    () => RoomRepositoryImpl(
      sl<RoomRemoteDataSource>(),
      sl<RoomRealtimeDataSource>(),
    ),
  );

  // Blocs
  sl.registerFactory<RoomBloc>(() => RoomBloc());
  sl.registerFactory<MonitoringBloc>(
    () => MonitoringBloc(sl<RoomRepository>()),
  );
  sl.registerFactory(() => ModeBloc(sl<RoomRepository>()));

  // ===== Threshold =====

  // Data source
  sl.registerLazySingleton<ThresholdRemoteDataSource>(
    () => ThresholdRemoteDataSourceImpl(sl<Dio>()),
  );
  // Repository
  sl.registerLazySingleton<ThresholdRepository>(
    () => ThresholdRepositoryImpl(sl<ThresholdRemoteDataSource>()),
  );

  //Usecases
  sl.registerLazySingleton(() => GetThresholds(sl()));
  sl.registerLazySingleton(() => SaveThreshold(sl()));
  sl.registerLazySingleton(() => DeleteOneThreshold(sl()));
  sl.registerLazySingleton(() => DeleteAllThresholds(sl()));

  // Bloc
  sl.registerFactory<ThresholdBloc>(
    () => ThresholdBloc(
      getThresholds: sl<GetThresholds>(),
      saveThreshold: sl<SaveThreshold>(),
      deleteOne: sl<DeleteOneThreshold>(),
      deleteAll: sl<DeleteAllThresholds>(),
    ),
  );
  // ====== Alerts =====

  // Data source

  sl.registerLazySingleton<AlertRtdbDataSource>(() => AlertRtdbDataSource());

  // Repository
  sl.registerLazySingleton<AlertRepository>(
    () => AlertRepositoryImpl(sl<AlertRtdbDataSource>()),
  );
  // Use cases
  /*
  sl.registerLazySingleton(() => GetActiveAlerts(sl()));
  sl.registerLazySingleton(() => GetResolvedAlertsHistory(sl()));
  sl.registerLazySingleton(() => GetAllAlerts(sl()));
  sl.registerLazySingleton(() => WatchActiveAlerts(sl()));
*/
  // Bloc
  sl.registerFactory(() => AlertsBloc(repository: sl<AlertRepository>()));

  /* ─────────────────────────  ACTIONS  ────────────────────────── */

  // 1)  Data-sources  ──────────────────────────────────────────────
  sl.registerLazySingleton<ActionRemoteDatasource>(
    () => ActionRemoteDatasource(sl<DioClient>()),
  );

  sl.registerLazySingleton<ActionRealtimeDatasource>(
    () => ActionRealtimeDatasource(),
  );

  // 2)  Repository  (exposed by its abstraction)  ─────────────────
  sl.registerLazySingleton<ActionsRepository>(
    () => RoomActionsRepoImpl(
      sl<ActionRemoteDatasource>(),
      sl<ActionRealtimeDatasource>(),
    ),
  );

  // 3)  Bloc  ─────────────────────────────────────────────────────
  sl.registerFactory<ActionBloc>(() => ActionBloc(sl<ActionsRepository>()));

  /* ─────────────────────────  Disease Detection  ────────────────────────── */

  // 1)  Data-sources  ──────────────────────────────────────────────
  sl.registerLazySingleton<DiseaseDetectionRemoteDataSource>(
    () => DiseaseDetectionRemoteDataSourceImpl(sl<DioClient>()),
  );

  // 2)  Repository  (exposed by its abstraction)  ─────────────────
  sl.registerLazySingleton<DiseaseDetectionRepository>(
    () =>
        DiseaseDetectionRepositoryImpl(sl<DiseaseDetectionRemoteDataSource>()),
  );

  // 3)  Bloc  ─────────────────────────────────────────────────────
  sl.registerFactory<DiseaseBloc>(
    () => DiseaseBloc(sl<DiseaseDetectionRepository>()),
  );

  /* ─────────────────────────  Notifications  ────────────────────────── */

  /*  sl.registerLazySingleton<NotificationRepository>(
    () => NotificationRepository(sl<DioClient>()),
  ); 
  */
}
