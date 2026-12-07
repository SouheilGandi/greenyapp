import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:greenyapp/EmptyScreens/bottomNavBarScreens/notifications.dart";
import "package:greenyapp/EmptyScreens/drawerScreens/chat_screen.dart";
import "package:greenyapp/EmptyScreens/drawerScreens/report_screen.dart";
import "package:greenyapp/EmptyScreens/drawerScreens/settings_screen.dart";
import "package:greenyapp/features/auth/presentation/bloc/auth/auth_bloc.dart";
import 'package:greenyapp/features/auth/presentation/bloc/auth/auth_state.dart';
import "package:greenyapp/features/auth/presentation/pages/login/login_screen.dart";
import "package:greenyapp/features/auth/presentation/pages/login/splash_screen.dart";
import "package:greenyapp/core/widgets/navigation/host_screen.dart";
import "package:greenyapp/features/disease/presentation/pages/capture_plant_screen.dart";
import "package:greenyapp/features/room/presentation/pages/home_screen.dart";
import "package:greenyapp/features/room/presentation/pages/room_details_pages.dart";

class AppRouter {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static Future<dynamic>? navigateTo(String routeName) {
    return navigatorKey.currentState?.pushNamed(routeName);
  }

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case '/login':
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case '/host':
        return MaterialPageRoute(builder: (_) => const HostScreen());
      case '/home':
        return MaterialPageRoute(
          builder: (ctx) {
            // 1) Read the AuthBloc from this BuildContext
            final authState = ctx.read<AuthBloc>().state;
            // 2) Check against your actual AuthAuthenticated class
            final isLoggedIn = authState is AuthAuthenticated;
            // 3) Return the correct screen
            return isLoggedIn ? const HomeScreen() : const LoginScreen();
          },
        );
      case '/notifications':
        return MaterialPageRoute(builder: (_) => const Notifications());
      case '/room_details_screen':
        {
          final args = settings.arguments;

          if (args is String) {
            return MaterialPageRoute(
              builder: (_) => RoomDetailsPage(roomId: args),
              settings: settings,
            );
          }

          if (args is Map) {
            final roomId = args['roomId'] as String?;
            final initialTab = (args['initialTab'] as int?) ?? 0;

            if (roomId != null && roomId.isNotEmpty) {
              return MaterialPageRoute(
                builder:
                    (_) =>
                        RoomDetailsPage(roomId: roomId, initialTab: initialTab),
                settings: settings,
              );
            }
          }

          return MaterialPageRoute(
            builder:
                (_) => const Scaffold(
                  body: Center(
                    child: Text('Missing roomId for /room_details_screen'),
                  ),
                ),
            settings: settings,
          );
        }

      case '/settings':
        return MaterialPageRoute(builder: (_) => const SettingsScreen());
      case '/chat':
        return MaterialPageRoute(builder: (_) => const ChatScreen());
      case '/report':
        return MaterialPageRoute(builder: (_) => const ReportScreen());
      case '/disease_detection':
        final String plantType = settings.arguments as String;

        return MaterialPageRoute(
          builder: (_) => CapturePlantScreen(plantType: plantType),
        );

      default:
        return MaterialPageRoute(
          builder:
              (_) => Scaffold(
                body: Center(
                  child: Text('No route defined for ${settings.name}'),
                ),
              ),
        );
    }
  }

  //static Widget _initialScreen(){
  // final user = FirebaseAuth.instance.currentUser;
  //return user != null ? const HomeScreen() : const LoginScreen();
  //}
}
