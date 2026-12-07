import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenyapp/core/constants/app_colors.dart';
import 'package:greenyapp/core/di/service_locator.dart';
import 'package:greenyapp/features/auth/domain/usecases/auth/get_remembered_email_usecase.dart';
import 'package:greenyapp/features/auth/presentation/bloc/auth/auth_bloc.dart';
import 'package:greenyapp/features/auth/presentation/bloc/auth/auth_event.dart';
import 'package:greenyapp/features/auth/presentation/bloc/auth/auth_state.dart';
import 'package:greenyapp/features/auth/presentation/widgets/login/green_button.dart';
import 'package:greenyapp/features/auth/presentation/widgets/login/login_textfields.dart';
import 'package:greenyapp/core/constants/constants.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _rememberMe = false;
  late final GetRememberedEmailUsecase _getRememberedEmailUseCase;
  @override
  void initState() {
    super.initState();
    _getRememberedEmailUseCase = sl<GetRememberedEmailUsecase>();
    _loadRememberedEmail();
  }

  Future<void> _loadRememberedEmail() async {
    final rememberedEmail = await _getRememberedEmailUseCase();
    if (rememberedEmail != null && mounted) {
      setState(() {
        _emailController.text = rememberedEmail;
        _rememberMe = true;
      });
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onLoginPressed() {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isNotEmpty && password.isNotEmpty) {
      context.read<AuthBloc>().add(LoginEvent(email, password, _rememberMe));
    } else {
      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in email and password fields'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AuthAuthenticated) {
              Navigator.pushReplacementNamed(context, '/host');
            } else if (state is AuthError) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          child: BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              return Stack(
                children: [
                  SafeArea(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Logo and Leaves Background
                          SizedBox(
                            width: double.infinity,
                            height: 200,
                            child: Stack(
                              children: [
                                Align(
                                  alignment: Alignment.center,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: Colors.green,
                                        width: 2,
                                      ),
                                    ),
                                    child: Image.asset(
                                      AppAssets.logoWithoutBackground,
                                      height: 70,
                                    ),
                                  ),
                                ),
                                Container(
                                  width: double.infinity,
                                  height: 200,
                                  decoration: BoxDecoration(
                                    image: DecorationImage(
                                      image: AssetImage(AppAssets.leaves),
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 25),

                          // Welcome Text
                          const Text(
                            'Welcome',
                            style: TextStyle(
                              fontSize: 50,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Roboto',
                              color: AppColors.primaryColor,
                              letterSpacing: 1,
                              shadows: [
                                Shadow(
                                  color: Color.fromARGB(59, 0, 0, 0),
                                  offset: Offset(0, 4),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                          ),

                          const Text(
                            'Login to your account',
                            style: TextStyle(
                              fontSize: 15,
                              fontFamily: 'Roboto',
                              fontWeight: FontWeight.w300,
                              color: Color(0xFF666161),
                              letterSpacing: 2,
                              shadows: [
                                Shadow(
                                  color: Color.fromARGB(59, 0, 0, 0),
                                  offset: Offset(0, 4),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: 40),

                          // Email Field
                          LoginTextField(
                            padding: const EdgeInsets.symmetric(horizontal: 15),
                            controller: _emailController,
                            hintText: 'Email address',
                            prefixIcon: Icons.email,
                            keyboardType: TextInputType.emailAddress,
                            validator: (value) {
                              if (value!.isEmpty) {
                                return 'Please enter your email address';
                              }
                              return null;
                            },
                          ),

                          SizedBox(height: 20),

                          // Password Field
                          LoginTextField(
                            padding: const EdgeInsets.symmetric(horizontal: 15),
                            controller: _passwordController,
                            hintText: 'Password',
                            prefixIcon: Icons.lock,
                            isPassword: true,
                            keyboardType: TextInputType.visiblePassword,
                            validator: (value) {
                              if (value!.isEmpty) {
                                return 'Please enter your password';
                              }
                              return null;
                            },
                          ),

                          SizedBox(height: 20),

                          // Remember Me and Forgot Password
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 15),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: Checkbox(
                                        value: _rememberMe,
                                        activeColor: AppColors.primaryColor,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            7,
                                          ),
                                        ),
                                        onChanged: (value) {
                                          setState(() {
                                            _rememberMe = value ?? false;
                                          });
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    const Text(
                                      'Remember me',
                                      style: TextStyle(
                                        fontFamily: 'Roboto',
                                        fontSize: 15,
                                      ),
                                    ),
                                  ],
                                ),
                                GestureDetector(
                                  onTap: () {
                                    // Navigator to Forgot Password Screen
                                  },
                                  child: const Text(
                                    'Forgot password?',
                                    style: TextStyle(
                                      color: Colors.red,
                                      fontSize: 15,
                                      fontFamily: 'Roboto',
                                      fontWeight: FontWeight.w800,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: 40),

                          // Login Button
                          GreenButton(
                            text: 'Login',
                            fontWeight: FontWeight.w700,
                            onPressed: _onLoginPressed,
                          ),

                          SizedBox(height: 40),

                          // Fingerprint
                          /* GestureDetector(
                            onTap: () {
                              // Fingerprint login logic will be implemented later
                            },
                            child: Column(
                              children: [
                                const Icon(
                                  Icons.fingerprint,
                                  size: 60,
                                  color: AppColors.primaryColor,
                                ),
                                const SizedBox(height: 5),
                                const Text(
                                  'Login with fingerprint',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontFamily: 'Roboto',
                                    fontWeight: FontWeight.w400,
                                    color: AppColors.primaryColor,
                                  ),
                                ),
                              ],
                            ),
                          ),*/
                        ],
                      ),
                    ),
                  ),

                  // Show the loading indicator if login is in progress
                  if (state is AuthLoading)
                    const Center(child: CircularProgressIndicator()),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
