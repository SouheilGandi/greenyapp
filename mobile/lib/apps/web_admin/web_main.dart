import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:greenyapp/apps/web_admin/features/web_auth/presentation/cubit/web_auth_cubit.dart';
import 'package:greenyapp/apps/web_admin/routes/web_router.dart';
import 'package:greenyapp/shared/core/constants/app_theme.dart';
import 'package:greenyapp/shared/core/di/service_locator.dart' as di;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await di.init();
  final auth = di.sl<WebAuthCubit>()..bootstrap();
  final GoRouter router = buildAdminRouter(auth);
  runApp(GreenyAdminWeb(auth: auth, router: router));
}

class GreenyAdminWeb extends StatelessWidget {
  final WebAuthCubit auth;
  final GoRouter router;
  const GreenyAdminWeb({super.key, required this.auth, required this.router});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<WebAuthCubit>.value(
      value: auth,
      child: MaterialApp.router(
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        title: 'Greeny Admin',
        routerConfig: router,
      ),
    );
  }
}
