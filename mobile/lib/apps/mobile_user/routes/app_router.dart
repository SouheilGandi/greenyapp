// lib/core/router/app_router.dart  (replace your existing router file)
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:greenyapp/apps/mobile_user/features/alerts/domain/entities/alert_dto.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/presentation/bloc/notifications/notifications_bloc.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/presentation/pages/notifications/notification_detail_page.dart';
import 'package:greenyapp/apps/mobile_user/features/alerts/presentation/pages/notifications/notification_screen.dart';
import 'package:greenyapp/apps/mobile_user/features/user_chat/presentation/pages/user_chat_page.dart';
import 'package:greenyapp/shared/auth/presentation/bloc/auth/auth_bloc.dart';
import 'package:greenyapp/shared/auth/presentation/bloc/auth/auth_state.dart';
import 'package:greenyapp/shared/auth/presentation/pages/forgot_reset/confirm_auth.dart';
import 'package:greenyapp/shared/auth/presentation/pages/forgot_reset/forgot_password_page.dart';
import 'package:greenyapp/shared/auth/presentation/pages/forgot_reset/new_password_page.dart';
import 'package:greenyapp/shared/auth/presentation/pages/forgot_reset/otp_verification_page.dart';
import 'package:greenyapp/shared/auth/presentation/pages/forgot_reset/reset_password_success.dart';
import 'package:greenyapp/shared/auth/presentation/pages/login/login_screen.dart';
import 'package:greenyapp/shared/auth/presentation/pages/login/splash_screen.dart';
import 'package:greenyapp/apps/mobile_user/widgets/navigation/host_screen.dart';
import 'package:greenyapp/shared/auth/presentation/pages/user_profile/profile_settings_page.dart';
import 'package:greenyapp/apps/mobile_user/features/disease/presentation/pages/capture_plant_screen.dart';
import 'package:greenyapp/apps/mobile_user/features/disease/presentation/pages/plant_selection_screen.dart';
import 'package:greenyapp/apps/mobile_user/features/room/presentation/pages/home_screen.dart';
import 'package:greenyapp/apps/mobile_user/features/room/presentation/pages/room_details_pages.dart';
import 'package:greenyapp/shared/auth/presentation/bloc/forgot_reset/forgot_reset_bloc.dart';
import 'package:greenyapp/shared/core/di/service_locator.dart' as sl;

import 'package:greenyapp/apps/mobile_user/features/room/presentation/bloc/room/room_bloc.dart';
import 'package:greenyapp/apps/mobile_user/features/room/presentation/bloc/room/room_state.dart';
import 'package:greenyapp/apps/mobile_user/features/room/domain/repositories/room_repository.dart';

class AppRouter {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static Future<dynamic>? navigateTo(String routeName) {
    return navigatorKey.currentState?.pushNamed(routeName);
  }

  // ========== Transition Helpers ==========

  /// Fade transition - for authentication flows
  static Route<T> _fadeRoute<T>(Widget page, [int durationMs = 300]) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: Duration(milliseconds: durationMs),
      reverseTransitionDuration: Duration(milliseconds: durationMs),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(opacity: animation, child: child);
      },
    );
  }

  /// Slide + Fade transition - for main navigation
  static Route<T> _slideRoute<T>(Widget page) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: const Duration(milliseconds: 250),
      reverseTransitionDuration: const Duration(milliseconds: 250),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        final tween = Tween(begin: begin, end: end);
        final offsetAnimation = animation.drive(
          tween.chain(CurveTween(curve: Curves.easeInOut)),
        );

        return SlideTransition(
          position: offsetAnimation,
          child: FadeTransition(opacity: animation, child: child),
        );
      },
    );
  }

  /// Slide up + Fade transition - for modals/details
  static Route<T> _modalRoute<T>(Widget page) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: const Duration(milliseconds: 300),
      reverseTransitionDuration: const Duration(milliseconds: 300),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(0.0, 1.0);
        const end = Offset.zero;
        final tween = Tween(begin: begin, end: end);
        final offsetAnimation = animation.drive(
          tween.chain(CurveTween(curve: Curves.easeOut)),
        );

        return SlideTransition(
          position: offsetAnimation,
          child: FadeTransition(opacity: animation, child: child),
        );
      },
    );
  }

  // ========== Route Generator ==========

  static Route<dynamic> generateRoute(RouteSettings settings) {
    // Extract path without query parameters
    final routePath = settings.name?.split('?').first ?? '/';

    switch (routePath) {
      case '/':
        return _fadeRoute(const SplashScreen());
      case '/login':
        return _fadeRoute(const LoginScreen());
      case '/host':
        return _slideRoute(const HostScreen());
      case '/home':
        return _slideRoute(
          Builder(
            builder: (ctx) {
              final authState = ctx.read<AuthBloc>().state;
              final isLoggedIn = authState is AuthAuthenticated;
              return isLoggedIn ? const HomeScreen() : const LoginScreen();
            },
          ),
        );

      // ---- Notifications route uses RoomBloc state via entrypoint widget ----
      case '/notifications':
        return _slideRoute(const _NotificationsEntrypoint());

      // Notification detail route: expects an AlertDto as arguments
      case '/notification_detail':
        {
          final args = settings.arguments;
          if (args is AlertDto) {
            return _modalRoute(NotificationDetailPage(alert: args));
          } else {
            return MaterialPageRoute(
              builder:
                  (_) => const Scaffold(
                    body: Center(
                      child: Text(
                        'Missing or invalid argument for /notification_detail',
                      ),
                    ),
                  ),
              settings: settings,
            );
          }
        }

      case '/room_details_screen':
        {
          final args = settings.arguments;
          if (args is String) {
            return _modalRoute(RoomDetailsPage(roomId: args));
          }
          if (args is Map) {
            final roomId = args['roomId'] as String?;
            final initialTab = (args['initialTab'] as int?) ?? 0;
            if (roomId != null && roomId.isNotEmpty) {
              return _modalRoute(
                RoomDetailsPage(roomId: roomId, initialTab: initialTab),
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
        return _slideRoute(const ProfileSettingsScreen());
      case '/chat':
        return _slideRoute(const UserChatPage());
      case '/select_plant':
        return _modalRoute(const PlantSelection());
      case '/disease_detection':
        final String plantType = settings.arguments as String;
        return _modalRoute(CapturePlantScreen(plantType: plantType));

      // Forgot / Reset Password routes ----------
      case '/forgot':
        return _fadeRoute(
          BlocProvider(
            create: (_) => sl.sl<ForgotResetBloc>(),
            child: const ForgotPassPage(),
          ),
          200,
        );

      case '/reset-email-sent':
        return _fadeRoute(const ConfirmAuth(), 200);

      case '/verify-otp':
        {
          final uri = Uri.parse(settings.name ?? '');
          final email = uri.queryParameters['email'] ?? '';
          return _fadeRoute(
            BlocProvider(
              create: (_) => sl.sl<ForgotResetBloc>(),
              child: OTPVerificationPage(email: email),
            ),
            200,
          );
        }

      case '/new-password':
        {
          final uri = Uri.parse(settings.name ?? '');
          final email = uri.queryParameters['email'] ?? '';
          final otp = uri.queryParameters['otp'] ?? '';
          return _fadeRoute(
            BlocProvider(
              create: (_) => sl.sl<ForgotResetBloc>(),
              child: NewPasswordPage(email: email, otp: otp),
            ),
            200,
          );
        }

      case '/success-reset-password':
        return _fadeRoute(const ResetPasswordSuccessPage(), 200);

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
}

/// Entrypoint widget for /notifications that depends on RoomBloc to provide the rooms.
/// It uses the app-level NotificationsBloc (already provided in MultiBlocProvider).
/// If RoomBloc hasn't loaded, it falls back to calling the RoomRepository.getAllRooms() once.
class _NotificationsEntrypoint extends StatefulWidget {
  const _NotificationsEntrypoint();

  @override
  State<_NotificationsEntrypoint> createState() =>
      _NotificationsEntrypointState();
}

class _NotificationsEntrypointState extends State<_NotificationsEntrypoint> {
  bool _started = false;
  List<String> _lastRooms = [];
  bool _fallbackAttempted = false;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RoomBloc, RoomState>(
      builder: (context, state) {
        // if RoomBloc has a real list use it
        if (state is RoomLoadSuccess) {
          final rooms = _extractRoomIds(state);
          if (!_started || !_listEquals(rooms, _lastRooms)) {
            _lastRooms = List<String>.from(rooms);
            _started = true;
            context.read<NotificationsBloc>().add(NotificationsStarted(rooms));
          }
          return NotificationsScreen(rooms: rooms);
        }

        // if RoomBloc failed -> dispatch empty and show notifications screen empty
        if (state is RoomLoadFailure) {
          if (!_started) {
            _started = true;
            context.read<NotificationsBloc>().add(
              NotificationsStarted(<String>[]),
            );
          }
          return NotificationsScreen(rooms: <String>[]);
        }

        // RoomBloc is initial/loading. attempt a one-shot fallback to REST repository once.
        if (!_fallbackAttempted) {
          _fallbackAttempted = true;
          _attemptFallbackFetch();
        }

        // show loader while we try to get rooms
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      },
    );
  }

  Future<void> _attemptFallbackFetch() async {
    try {
      final RoomRepository repo = sl.sl<RoomRepository>();
      final roomsList = await repo.getAllRooms(); // returns List<Room>
      final ids = <String>[];
      for (final r in roomsList) {
        try {
          final dynamic dr = r;
          final id =
              (dr.id != null)
                  ? dr.id.toString()
                  : (dr.roomId != null)
                  ? dr.roomId.toString()
                  : (dr.uid != null)
                  ? dr.uid.toString()
                  : dr.toString();
          ids.add(id);
        } catch (_) {
          ids.add(r.toString());
        }
      }
      if (!_started) {
        _lastRooms = List<String>.from(ids);
        _started = true;
        if (mounted) {
          context.read<NotificationsBloc>().add(NotificationsStarted(ids));
        }
        if (mounted) setState(() {});
      }
    } catch (e) {
      // fallback failed — dispatch empty so UI won't hang
      if (!_started) {
        _started = true;
        if (mounted) {
          context.read<NotificationsBloc>().add(
            NotificationsStarted(<String>[]),
          );
        }
        if (mounted) setState(() {});
      }
    }
  }

  List<String> _extractRoomIds(RoomLoadSuccess state) {
    final ids = <String>[];
    for (final r in state.rooms) {
      try {
        final dynamic dr = r;
        final id =
            (dr.id != null)
                ? dr.id.toString()
                : (dr.roomId != null)
                ? dr.roomId.toString()
                : (dr.uid != null)
                ? dr.uid.toString()
                : dr.toString();
        ids.add(id);
      } catch (_) {
        ids.add(r.toString());
      }
    }
    return ids;
  }

  bool _listEquals(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
