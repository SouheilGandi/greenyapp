import 'package:camera/camera.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenyapp/core/constants/app_theme.dart';
import 'package:greenyapp/features/action/presentation/bloc/action_bloc.dart';
import 'package:greenyapp/features/alerts/presentation/bloc/alerts_bloc.dart';
import 'package:greenyapp/features/disease/presentation/bloc/disease_bloc.dart';
import 'package:greenyapp/features/room/presentation/bloc/mode/mode_bloc.dart';
import 'package:greenyapp/features/threshold/presentation/bloc/threshold_bloc.dart';
import 'package:greenyapp/firebase_options.dart';
import 'package:greenyapp/routes/app_router.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:greenyapp/features/auth/presentation/bloc/auth/auth_bloc.dart';
import 'package:greenyapp/features/auth/presentation/bloc/auth/auth_event.dart';
import 'package:greenyapp/core/di/service_locator.dart' as di;
import 'package:greenyapp/core/di/service_locator.dart';
import 'package:greenyapp/features/room/presentation/bloc/room/room_bloc.dart';
import 'package:greenyapp/features/room/presentation/bloc/room/room_event.dart';
import 'package:greenyapp/features/room/presentation/bloc/monitoring/monitoring_bloc.dart';

//GlobalKey to show snackbar whenver the user at
final GlobalKey<ScaffoldMessengerState> rootMessengerKey =
    GlobalKey<ScaffoldMessengerState>();
GlobalKey<ScaffoldMessengerState> get messengerKey => rootMessengerKey;
late final CameraDescription firstCamera;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final app = await Firebase.initializeApp(
    name: 'Greeny',
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await di.init();

  final db = FirebaseDatabase.instanceFor(
    app: app,
    databaseURL:
        'https://YOUR_PROJECT_ID-default-rtdb.europe-west1.firebasedatabase.app',
  );

  sl.registerSingleton<FirebaseDatabase>(db);
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (context) => sl<AuthBloc>()..add(CheckAuthStatusEvent()),
        ),
        BlocProvider<RoomBloc>(create: (_) => sl<RoomBloc>()..add(LoadRooms())),
        BlocProvider<MonitoringBloc>(create: (_) => sl<MonitoringBloc>()),
        BlocProvider<ThresholdBloc>(create: (_) => sl<ThresholdBloc>()),
        BlocProvider<AlertsBloc>(create: (_) => sl<AlertsBloc>()),
        BlocProvider<ActionBloc>(create: (_) => sl<ActionBloc>()),
        BlocProvider<ModeBloc>(create: (_) => sl<ModeBloc>()),
        BlocProvider<DiseaseBloc>(create: (_) => sl<DiseaseBloc>()),
      ],
      child: MaterialApp(
        scaffoldMessengerKey: rootMessengerKey,
        title: 'Greeny Solutions',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: '/',
        navigatorKey: AppRouter.navigatorKey,
        onGenerateRoute: AppRouter.generateRoute,
      ),
    );
  }
}
