import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenyapp/apps/mobile_user/features/room/presentation/bloc/room/room_bloc.dart';
import 'package:greenyapp/apps/mobile_user/features/room/presentation/bloc/room/room_event.dart';
import 'package:greenyapp/apps/mobile_user/routes/app_router.dart';
import 'package:greenyapp/shared/auth/presentation/bloc/auth/auth_bloc.dart';
import 'package:greenyapp/shared/auth/presentation/bloc/auth/auth_state.dart';
import 'package:greenyapp/shared/core/constants/app_theme.dart';

class AppRoot extends StatelessWidget {
  const AppRoot({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listenWhen:
          (previous, current) => previous.runtimeType != current.runtimeType,
      listener: (ctx, state) {
        final nav = AppRouter.navigatorKey.currentState!;
        if (state is AuthAuthenticated) {
          ctx.read<RoomBloc>().add(ClearRooms());
          ctx.read<RoomBloc>().add(LoadRooms());
          nav.pushNamedAndRemoveUntil('/host', (_) => false);
        } else if (state is AuthUnauthenticated) {
          ctx.read<RoomBloc>().add(ClearRooms());
          nav.pushNamedAndRemoveUntil('/login', (_) => false);
        }
      },
      child: MaterialApp(
        navigatorKey: AppRouter.navigatorKey,
        onGenerateRoute: AppRouter.generateRoute,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        title: 'Greeny Solutions',
      ),
    );
  }
}
