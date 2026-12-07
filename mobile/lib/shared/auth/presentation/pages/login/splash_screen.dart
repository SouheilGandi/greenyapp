import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenyapp/shared/core/constants/app_colors.dart';
import 'package:greenyapp/shared/core/constants/constants.dart';
import 'package:greenyapp/apps/mobile_user/routes/app_router.dart';
import 'package:greenyapp/shared/auth/presentation/bloc/auth/auth_bloc.dart';
import 'package:greenyapp/shared/auth/presentation/bloc/auth/auth_event.dart';
import 'package:greenyapp/shared/auth/presentation/bloc/auth/auth_state.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  bool _isInitialized = false; // Add this flag

  @override
  void initState() {
    super.initState();

    // Initialize the fade controller
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    // Initialize the fade animation after controller is created
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    );

    // Set the initialization flag
    _isInitialized = true;

    // Dispatch auth check event immediately
    context.read<AuthBloc>().add(CheckAuthStatusEvent());

    // Wait 2 seconds before fading out
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return; // Check if the widget is still in the widget tree

      // Start fade out animation
      _fadeController.forward();

      // Delay navigation logic to allow fade animation to complete
      Future.delayed(const Duration(milliseconds: 800), () {
        if (!mounted) return; // Check if the widget is still mounted

        final state = context.read<AuthBloc>().state;
        if (state is AuthAuthenticated) {
          AppRouter.navigateTo('/host');
        } else {
          AppRouter.navigateTo('/login');
        }
      });
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Return a simple scaffold if not initialized yet
    if (!_isInitialized) {
      return Scaffold(
        backgroundColor: AppColors.secondaryColor,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 350,
                height: 350,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.lightGreenColor,
                ),
                child: Center(
                  child: Image.asset(
                    AppAssets.splashscreenLogo,
                    width: 300,
                    height: 300,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const CircularProgressIndicator(color: AppColors.primaryColor),
            ],
          ),
        ),
      );
    }

    // Return the animated version once initialized
    return FadeTransition(
      opacity: Tween<double>(begin: 1.0, end: 0.0).animate(_fadeAnimation),
      child: Scaffold(
        backgroundColor: AppColors.secondaryColor,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 350,
                height: 350,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.lightGreenColor,
                ),
                child: Center(
                  child: Image.asset(
                    AppAssets.splashscreenLogo,
                    width: 300,
                    height: 300,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              //const CircularProgressIndicator(color: AppColors.primaryColor),
            ],
          ),
        ),
      ),
    );
  }
}
