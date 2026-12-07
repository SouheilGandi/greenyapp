import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:greenyapp/apps/web_admin/features/chat/presentation/pages/chat_page.dart';
import 'package:greenyapp/apps/web_admin/features/dashboard/presentation/pages/admin_dashboard_page.dart';
import 'package:greenyapp/apps/web_admin/features/settings/presentation/pages/settings_page.dart';
import 'package:greenyapp/apps/web_admin/features/users/data/models/admin_user.dart';
import 'package:greenyapp/apps/web_admin/features/users/presentation/pages/create_user_wizard_page.dart';
import 'package:greenyapp/apps/web_admin/features/users/presentation/pages/edit_user_page.dart';
import 'package:greenyapp/apps/web_admin/features/users/presentation/pages/users_page.dart';
import 'package:greenyapp/apps/web_admin/features/web_auth/presentation/cubit/web_auth_cubit.dart';
import 'package:greenyapp/apps/web_admin/features/web_auth/presentation/pages/admin_login_page.dart';
import 'package:greenyapp/apps/web_admin/layout/admin_layout.dart';

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen(
      (dynamic _) => notifyListeners(),
    );
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

GoRouter buildAdminRouter(WebAuthCubit authCubit) {
  return GoRouter(
    initialLocation: '/login',
    refreshListenable: GoRouterRefreshStream(authCubit.stream),
    redirect: (ctx, state) {
      final s = authCubit.state;
      final atLogin = state.matchedLocation == '/login';

      //wait state ( no redirect yet )
      if (s is WebAuthUnknown || s is WebAuthLoading) return null;

      final authed = s is WebAuthAuthenticated;

      //if not auth then force to /login
      if (!authed && !atLogin) return '/login';
      //of authed then send them to dash
      if (authed && atLogin) return '/dashboard';

      return null;
    },

    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const AdminLoginPage(),
      ),
      ShellRoute(
        builder: (context, state, child) => AdminLayout(child: child),
        routes: [
          GoRoute(path: '/', redirect: (_, __) => '/dashboard'),
          GoRoute(
            path: '/dashboard',
            builder: (context, state) => const AdminDashboardPage(),
          ),
          GoRoute(
            path: '/users',
            builder: (context, state) => const UsersPage(),
            routes: [
              // Users → Create
              GoRoute(
                path: 'create',
                builder: (context, state) => const CreateUserWizardPage(),
              ),
              GoRoute(
                path: 'edit/:id',
                builder: (context, state) {
                  final extra = state.extra;
                  if (extra is! AdminUser) {
                    // In case someone navigates directly without extra:
                    // You could fetch the user by id here if you add a repo method.
                    return const Scaffold(
                      body: Center(
                        child: Text('Missing user data. Open from Users list.'),
                      ),
                    );
                  }
                  return EditUserPage(user: extra);
                },
              ),
            ],
          ),

          GoRoute(
            path: '/settings',
            builder: (context, state) => const SettingsPage(),
          ),
          GoRoute(
            path: '/admin_chat',
            builder: (context, state) => AdminChatPage(),
          ),
        ],
      ),
    ],
  );
}
