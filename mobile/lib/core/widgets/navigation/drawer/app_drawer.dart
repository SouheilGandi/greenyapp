import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenyapp/core/constants/app_colors.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:greenyapp/features/auth/presentation/bloc/auth/auth_bloc.dart';
import 'package:greenyapp/features/auth/presentation/bloc/auth/auth_event.dart';
import 'package:greenyapp/features/auth/presentation/bloc/auth/auth_state.dart';
import 'package:greenyapp/features/auth/presentation/pages/login/login_screen.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthUnauthenticated) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const LoginScreen()),
            (route) => false,
          );
        } else if (state is AuthError) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      child: Drawer(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(color: AppColors.lightGreenColor),
              accountName: Text(
                //TODO change it with the mongodb user not fb
                FirebaseAuth.instance.currentUser?.displayName ?? 'John Doe',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              accountEmail: Text(
                //TODO change it with the mongodb user not fb
                FirebaseAuth.instance.currentUser?.email ?? 'No Email',
                style: const TextStyle(fontSize: 16, color: Colors.black),
              ),
              currentAccountPicture: const CircleAvatar(
                backgroundColor: Color.fromARGB(255, 255, 255, 255),
                child: Text('G'),
              ),
            ),

            //ListView(
            //padding: EdgeInsets.zero,
            //children: [
            ListTile(
              leading: const Icon(Icons.chat_outlined),
              title: const Text('Chat'),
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

            ListTile(
              leading: const Icon(Icons.warning_amber_outlined),
              title: const Text('Report a Concern'),
              onTap: () {
                Navigator.pushNamed(context, '/report');
              },
            ),
            Divider(color: Colors.grey[300]),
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
