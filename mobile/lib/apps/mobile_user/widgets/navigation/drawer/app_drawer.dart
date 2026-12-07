import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenyapp/shared/auth/data/models/user_model.dart';
import 'package:greenyapp/shared/auth/presentation/bloc/auth/auth_bloc.dart';
import 'package:greenyapp/shared/auth/presentation/bloc/auth/auth_event.dart';
import 'package:greenyapp/shared/auth/presentation/bloc/auth/auth_state.dart';
import 'package:greenyapp/shared/auth/presentation/pages/login/login_screen.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  String _displayName(User? user) {
    if (user == null) return 'Unknown';
    final firstName = user.firstName?.trim() ?? '';
    final lastName = user.lastName?.trim() ?? '';
    final combined = ('$firstName $lastName').trim();
    if (combined.isEmpty) return "Unknown";

    return combined;
  }

  String _initials(User? user) {
    if (user == null) return 'G';
    final fn = user.firstName ?? '';
    final ln = user.lastName ?? '';
    String initials = '';
    if (fn.isNotEmpty) initials += fn[0].toUpperCase();
    if (ln.isNotEmpty) initials += ln[0].toUpperCase();
    if (initials.isEmpty && user.email.isNotEmpty) {
      initials = user.email[0].toUpperCase();
    }
    return initials;
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthUnauthenticated) {
          // Small delay to let drawer close smoothly
          Future.delayed(const Duration(milliseconds: 150), () {
            if (context.mounted) {
              Navigator.pushAndRemoveUntil(
                context,
                PageRouteBuilder(
                  pageBuilder: (_, __, ___) => const LoginScreen(),
                  transitionDuration: const Duration(milliseconds: 300),
                  transitionsBuilder: (_, animation, __, child) {
                    return FadeTransition(opacity: animation, child: child);
                  },
                ),
                (route) => false,
              );
            }
          });
        } else if (state is AuthError) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      child: Drawer(
        backgroundColor: Colors.white,
        width: 290,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            BlocBuilder<AuthBloc, AuthState>(
              builder: (context, state) {
                User? user;
                if (state is AuthAuthenticated) user = state.user;

                return UserAccountsDrawerHeader(
                  decoration: const BoxDecoration(
                    color: Color.fromARGB(229, 0, 156, 78),
                  ),
                  accountName: Text(
                    _displayName(user),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 2,
                    ),
                  ),
                  accountEmail: Text(
                    user?.email ?? 'No Email',
                    style: const TextStyle(fontSize: 16, color: Colors.white),
                  ),
                  currentAccountPicture: CircleAvatar(
                    backgroundColor: Colors.white,
                    backgroundImage:
                        (user?.imageUrl != null && user!.imageUrl!.isNotEmpty)
                            ? NetworkImage(user.imageUrl!)
                            : null,
                    child:
                        (user?.imageUrl == null || user!.imageUrl!.isEmpty)
                            ? Text(
                              _initials(user),
                              style: const TextStyle(color: Colors.black),
                            )
                            : null,
                  ),
                );
              },
            ),

            //ListView(
            //padding: EdgeInsets.zero,
            //children: [
            ListTile(
              leading: const Icon(Icons.chat_outlined),
              title: const Text('Chat with Admin'),
              onTap: () {
                Navigator.pushNamed(context, '/chat');
              },
            ),

            Divider(color: Colors.grey[300]),

            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Settings'),
              onTap: () {
                Navigator.pushNamed(context, '/settings');
              },
            ),

            Divider(color: Colors.grey[300]),

            // ListTile(
            //   leading: const Icon(Icons.warning_amber_outlined),
            //   title: const Text('Report a Concern'),
            //   onTap: () {
            //     Navigator.pushNamed(context, '/report');
            //   },
            // ),
            // Divider(color: Colors.grey[300]),
            Expanded(
              child: Align(
                alignment: FractionalOffset.bottomCenter,
                child: Container(
                  color: Color.fromRGBO(224, 28, 60, 1),
                  child: ListTile(
                    leading: const Icon(
                      Icons.logout_outlined,
                      color: Colors.white,
                    ),

                    title: const Text(
                      'Logout',
                      style: TextStyle(color: Colors.white),
                    ),
                    onTap: () {
                      context.read<AuthBloc>().add(LogoutEvent());
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
