import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:greenyapp/apps/mobile_user/features/user_chat/data/datasources/user_chat_remote_datasource.dart';
import 'package:greenyapp/apps/mobile_user/features/user_chat/data/repositories/user_chat_repo_impl.dart';
import 'package:greenyapp/apps/mobile_user/features/user_chat/data/socket/user_chat_socket_client.dart';
import 'package:greenyapp/apps/mobile_user/features/user_chat/domain/repositories/user_chat_repo.dart';
import 'package:greenyapp/apps/mobile_user/features/user_chat/presentation/bloc/user_chat_bloc.dart';
import 'package:greenyapp/apps/web_admin/features/chat/data/datasources/admin_chat_remote_datasource.dart';
import 'package:greenyapp/apps/web_admin/features/chat/domain/repositories/admin_chat_repository.dart';
import 'package:greenyapp/apps/web_admin/features/chat/presentation/bloc/admin_chat_bloc.dart';
import 'package:greenyapp/apps/web_admin/features/dashboard/data/datasources/dashboard_remote_datasource.dart';
import 'package:greenyapp/apps/web_admin/features/dashboard/data/repositories/dashboard_repo_impl.dart';
import 'package:greenyapp/apps/web_admin/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:greenyapp/apps/web_admin/features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:greenyapp/apps/web_admin/features/users/data/datasources/admin_user_remote_datasource.dart';
import 'package:greenyapp/apps/web_admin/features/users/data/repositories/admin_user_repo_impl.dart';
import 'package:greenyapp/apps/web_admin/features/users/domain/repositories/admin_user_repository.dart';
import 'package:greenyapp/apps/web_admin/features/users/presentation/bloc/create_user/create_user_bloc.dart';
import 'package:greenyapp/apps/web_admin/features/users/presentation/bloc/list_users/users_bloc.dart';
import 'package:greenyapp/apps/web_admin/features/users/presentation/bloc/edit_user/edit_user_bloc.dart';
import 'package:greenyapp/apps/web_admin/features/web_auth/presentation/cubit/web_auth_cubit.dart';
import 'package:greenyapp/shared/core/constants/constants.dart';
import 'package:greenyapp/shared/core/constants/secure_storage_keys.dart';
import 'package:greenyapp/shared/core/network/dio/dio_client.dart';
import 'package:greenyapp/shared/core/network/notification_repository.dart';
import 'package:greenyapp/apps/mobile_user/features/action/data/datasources/action_real_time_datasource.dart';
import 'package:greenyapp/apps/mobile_user/features/action/data/datasources/action_remote_datasource.dart';
import 'package:greenyapp/apps/mobile_user/features/action/data/repositories/actions_repository_impl.dart';
import 'package:greenyapp/apps/mobile_user/features/action/domain/repositories/actions_repository.dart';
import 'package:greenyapp/apps/mobile_user/features/action/presentation/bloc/action_bloc.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/data/datasources/alert_realtime_datasource.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/data/datasources/alert_remote_datasource.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/data/datasources/alerts_rtdb_aggregator.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/data/repositories/alert_repository_impl.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/data/repositories/seen_repository.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/domain/repositories/alert_repository.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/presentation/bloc/alerts/alerts_bloc.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/presentation/bloc/notifications/notifications_bloc.dart';
import 'package:greenyapp/shared/auth/data/datasources/auth_data_source.dart';
import 'package:greenyapp/shared/auth/data/repositories/auth_repository_impl.dart';
import 'package:greenyapp/shared/auth/domain/repositories/auth_repository.dart';
import 'package:greenyapp/shared/auth/domain/usecases/get_remembered_email_usecase.dart';
import 'package:greenyapp/shared/auth/domain/usecases/get_remembered_email_usecase_impl.dart';
import 'package:greenyapp/shared/auth/domain/usecases/request_password_reset_usecase.dart';
import 'package:greenyapp/shared/auth/domain/usecases/reset_password_usecase.dart';
import 'package:greenyapp/shared/auth/presentation/bloc/auth/auth_bloc.dart';
import 'package:greenyapp/shared/auth/presentation/bloc/forgot_reset/forgot_reset_bloc.dart';
import 'package:greenyapp/apps/mobile_user/features/disease/data/datasources/disease_detection_remote_datasource.dart';
import 'package:greenyapp/apps/mobile_user/features/disease/data/repositories/disease_detection_repository_impl.dart';
import 'package:greenyapp/apps/mobile_user/features/disease/domain/repositories/disease_detection_repository.dart';
import 'package:greenyapp/apps/mobile_user/features/disease/presentation/bloc/disease_bloc.dart';
import 'package:greenyapp/apps/mobile_user/features/room/data/datasources/room_real_time_datasource.dart';
import 'package:greenyapp/apps/mobile_user/features/room/data/datasources/room_remote_data_source.dart';
import 'package:greenyapp/apps/mobile_user/features/room/data/repositories/room_repository_impl.dart';
import 'package:greenyapp/apps/mobile_user/features/room/domain/repositories/room_repository.dart';
import 'package:greenyapp/apps/mobile_user/features/room/presentation/bloc/mode/mode_bloc.dart';
import 'package:greenyapp/apps/mobile_user/features/room/presentation/bloc/room/room_bloc.dart';
import 'package:greenyapp/apps/mobile_user/features/room/presentation/bloc/monitoring/monitoring_bloc.dart';
import 'package:greenyapp/apps/mobile_user/features/threshold/data/datasources/threshold_remote_data_source_impl.dart';
import 'package:greenyapp/apps/mobile_user/features/threshold/data/repositories/threshold_repository_impl.dart';
import 'package:greenyapp/apps/mobile_user/features/threshold/domain/repositories/threshold_repository.dart';
import 'package:greenyapp/apps/mobile_user/features/threshold/domain/usecases/delete_all_thresholds.dart';
import 'package:greenyapp/apps/mobile_user/features/threshold/domain/usecases/delete_one_threshold.dart';
import 'package:greenyapp/apps/mobile_user/features/threshold/domain/usecases/get_thresholds.dart';
import 'package:greenyapp/apps/mobile_user/features/threshold/domain/usecases/save_threshold.dart';
import 'package:greenyapp/apps/mobile_user/features/threshold/presentation/bloc/threshold_bloc.dart';
import 'package:greenyapp/shared/core/network/socket/chat_socket_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // Core and network
  sl.registerSingleton(Dio());
  sl.registerLazySingleton(() => DioClient(sl<Dio>()));

  //shared preferences
  final prefs = await SharedPreferences.getInstance();

  // ===== Authentication =====

  // 1. Data source
  sl.registerLazySingleton<AuthDataSource>(
    () => AuthDataSourceImpl(sl<DioClient>()),
  );

  // 2. Repository
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(sl<AuthDataSource>()),
  );

  // 3. Use cases
  sl.registerLazySingleton<GetRememberedEmailUsecase>(
    () => GetRememberedEmailUseCaseImpl(sl<AuthRepository>()),
  );
  sl.registerLazySingleton(
    () => RequestPasswordResetUseCase(sl<AuthRepository>()),
  );
  sl.registerLazySingleton(() => ResetPasswordUseCase(sl<AuthRepository>()));

  // 4. Bloc
  sl.registerFactory(() => AuthBloc(authRepository: sl()));
  sl.registerFactory(
    () => ForgotResetBloc(
      requestUseCase: sl<RequestPasswordResetUseCase>(),
      resetUseCase: sl<ResetPasswordUseCase>(),
    ),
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
  sl.registerLazySingleton<AlertRemoteDataSource>(
    () => AlertRemoteDataSource(sl<DioClient>()),
  );
  sl.registerLazySingleton(() => AlertsRtdbAggregator(sl<AlertRepository>()));

  // Repository
  sl.registerLazySingleton<AlertRepository>(
    () => AlertRepositoryImpl(
      sl<AlertRtdbDataSource>(),
      sl<AlertRemoteDataSource>(),
    ),
  );
  sl.registerLazySingleton(() => SeenRepository(prefs));

  // Bloc
  sl.registerFactory(() => AlertsBloc(repository: sl<AlertRepository>()));
  sl.registerFactory(
    () => NotificationsBloc(
      alertRepository: sl<AlertRepository>(),
      aggregator: sl<AlertsRtdbAggregator>(),
      seenRepository: sl<SeenRepository>(),
    ),
  );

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

  sl.registerLazySingleton<NotificationRepository>(
    () => NotificationRepository(DioClient(sl<Dio>())),
  );

  /* ─────────────────────────  User Socket  ────────────────────────── */
  sl.registerLazySingleton<UserChatSocketClient>(() {
    return UserChatSocketClient(
      baseUrl: ApiConstants.baseUrl,
      accessTokenProvider: () => sl<TokenStore>().access,
    );
  });

  /* ─────────────────────────  User Chat  ────────────────────────── */
  // Data source
  sl.registerLazySingleton<UserChatRemoteDataSource>(
    () => UserChatRemoteDatasourceImpl(sl()),
  );

  //Repository

  sl.registerLazySingleton<UserChatRepository>(
    () => UserChatRepositoryImpl(sl()),
  );
  //Bloc

  sl.registerFactory<UserChatBloc>(
    () => UserChatBloc(sl<UserChatRepository>(), sl<UserChatSocketClient>()),
  );

  /**----------------------------ADMIN ONLY -----------------------------------------*/

  //----------------------------Auth-----------------------------------------//
  // Cubit
  sl.registerFactory<WebAuthCubit>(() => WebAuthCubit(sl<AuthRepository>()));

  //----------------------------User-----------------------------------------//
  // Data source
  sl.registerLazySingleton<AdminUserRemoteDatasource>(
    () => AdminUserRemoteDatasourceImpl(sl<DioClient>()),
  );

  //Repository
  sl.registerLazySingleton<AdminUserRepository>(
    () => AdminUserRepoImpl(sl<AdminUserRemoteDatasource>()),
  );
  //Bloc
  sl.registerFactory(() => UsersBloc(sl()));
  sl.registerFactory(() => CreateUserBloc(sl()));
  sl.registerFactory(() => EditUserBloc(sl()));

  //----------------------------Chat-----------------------------------------//
  sl.registerLazySingleton<AdminChatRemoteDataSource>(
    () => AdminChatRemoteDatasourceImpl(sl<DioClient>()),
  );
  sl.registerLazySingleton<AdminChatRepository>(
    () => AdminChatRepositoryImpl(sl()),
  );

  //-------------------------CHAT SOCKET------------------------------------//
  sl.registerLazySingleton<TokenStore>(() => TokenStore());

  sl.registerLazySingleton<ChatSocketClient>(
    () => ChatSocketClient(
      baseUrl: 'http://localhost:3000',
      accessTokenProvider: () => sl<TokenStore>().access,
    ),
  );
  //BLOC
  sl.registerFactory<AdminChatBloc>(
    () => AdminChatBloc(
      sl<AdminChatRepository>(),
      sl<AdminUserRepository>(),
      sl<ChatSocketClient>(),
    ),
  );

  //-------------------------DASHBOARD------------------------------------//
  sl.registerLazySingleton<DashboardRemoteDatasource>(
    () => DashboardRemoteDatasourceImpl(sl<DioClient>()),
  );
  sl.registerLazySingleton<DashboardRepository>(
    () => DashboardRepositoryImpl(sl()),
  );

  sl.registerFactory<DashboardBloc>(
    () => DashboardBloc(sl<DashboardRepository>()),
  );
}
