import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenyapp/apps/web_admin/features/web_auth/presentation/cubit/web_auth_cubit.dart';
import 'package:greenyapp/apps/web_admin/features/web_auth/presentation/widgets/error_text.dart';
import 'package:greenyapp/apps/web_admin/features/web_auth/presentation/widgets/fields.dart';
import 'package:greenyapp/apps/web_admin/features/web_auth/presentation/widgets/primary_button.dart';
import 'package:greenyapp/apps/web_admin/features/web_auth/presentation/widgets/saty_logged_in.dart';
import 'package:greenyapp/shared/core/constants/constants.dart';

class AdminLoginPage extends StatefulWidget {
  const AdminLoginPage({super.key});

  @override
  State<AdminLoginPage> createState() => _AdminLoginPageState();
}

class _AdminLoginPageState extends State<AdminLoginPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _stayLoggedIn = true;
  bool _obscure = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    context.read<WebAuthCubit>().login(
      email: _email.text.trim(),
      password: _password.text,
      stayLoggedIn: _stayLoggedIn,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(AppAssets.logowWithBorder, height: 72),
                const SizedBox(height: 16),

                Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 32,
                    ),
                    child: BlocBuilder<WebAuthCubit, WebAuthState>(
                      builder: (context, state) {
                        final loading = state is WebAuthLoading;
                        final error =
                            (state is WebAuthUnauthenticated)
                                ? state.message
                                : null;

                        return Form(
                          key: _form,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Login',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 22),

                              // Email
                              const _FieldLabel('Email'),
                              const SizedBox(height: 6),
                              EmailField(
                                controller: _email,
                                enabled: !loading,
                                onSubmitted: (_) => _submit(),
                              ),
                              const SizedBox(height: 14),

                              // Password
                              const _FieldLabel('Password'),
                              const SizedBox(height: 6),
                              PasswordField(
                                controller: _password,
                                enabled: !loading,
                                obscure: _obscure,
                                onToggleObscure:
                                    () => setState(() => _obscure = !_obscure),
                                onSubmitted: (_) => _submit(),
                              ),

                              const SizedBox(height: 18),

                              // Sign in button
                              PrimaryButton(
                                label: 'Sign in',
                                onPressed: loading ? null : _submit,
                                loading: loading,
                              ),

                              const SizedBox(height: 12),

                              // Stay logged in + Forgot link
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  StayLoggedIn(
                                    value: _stayLoggedIn,
                                    onChanged:
                                        loading
                                            ? null
                                            : (v) => setState(
                                              () => _stayLoggedIn = v,
                                            ),
                                  ),
                                  TextButton(
                                    onPressed:
                                        loading
                                            ? null
                                            : () {
                                              // TODO: implement later
                                              // context.go('/forgot-password');
                                            },
                                    child: const Text(
                                      'Forgot password ?',
                                      style: TextStyle(color: Colors.red),
                                    ),
                                  ),
                                ],
                              ),

                              if (error != null) ...[
                                const SizedBox(height: 12),
                                ErrorText(error),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: Colors.black87,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
