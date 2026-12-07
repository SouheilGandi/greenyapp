import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenyapp/shared/auth/presentation/bloc/forgot_reset/forgot_reset_bloc.dart';
import 'package:greenyapp/apps/mobile_user/routes/app_router.dart';

class ForgotPasswordForm extends StatefulWidget {
  const ForgotPasswordForm({required this.context, super.key});
  final BuildContext context;

  @override
  State<ForgotPasswordForm> createState() => _ForgotPasswordFormState();
}

class _ForgotPasswordFormState extends State<ForgotPasswordForm> {
  final TextEditingController _emailEditingController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailEditingController.dispose();
    super.dispose();
  }

  String? validateEmail(String? value) {
    const pattern = r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';

    final regex = RegExp(pattern);
    if (value == null || value.isEmpty) {
      return 'Email is required';
    } else if (!regex.hasMatch(value)) {
      return 'Enter a valid email address';
    } else {
      return null;
    }
  }

  @override
  Widget build(context) {
    return BlocListener<ForgotResetBloc, ForgotResetState>(
      listener: (context, state) {
        if (state is ForgotResetEmailSent) {
          // Navigate to OTP verification page with email
          AppRouter.navigateTo('/verify-otp?email=${state.email}');
        } else if (state is ForgotResetFailure) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      child: Form(
        key: _formKey,
        child: Column(
          children: <Widget>[
            // Keep your header images/branding (copy from your original widget)
            TextFormField(
              controller: _emailEditingController,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                hintText: "Type your email",
                suffixIcon: Icon(
                  CupertinoIcons.mail_solid,
                  color: Theme.of(context).colorScheme.primary,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(10)),
                ),
              ),
              validator: validateEmail,
              onChanged:
                  (_) => context.read<ForgotResetBloc>().add(
                    ForgotResetResetEvent(),
                  ),
            ),
            const SizedBox(height: 28),
            BlocBuilder<ForgotResetBloc, ForgotResetState>(
              builder: (context, state) {
                final loading = state is ForgotResetLoading;
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    loading
                        ? const CircularProgressIndicator()
                        : Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            // keep your gradient if you want; using default ElevatedButton for simplicity
                          ),
                          child: TextButton(
                            onPressed: () {
                              final valid =
                                  _formKey.currentState?.validate() ?? false;
                              if (!valid) return;
                              context.read<ForgotResetBloc>().add(
                                RequestPasswordResetEvent(
                                  email: _emailEditingController.text.trim(),
                                ),
                              );
                            },
                            child: const Text(
                              'Send OTP Code',
                              style: TextStyle(
                                color: Color.fromARGB(255, 15, 15, 15),
                              ),
                            ),
                          ),
                        ),
                    OutlinedButton(
                      onPressed: () => AppRouter.navigateTo('/login'),
                      child: const Text('Cancel'),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            BlocBuilder<ForgotResetBloc, ForgotResetState>(
              builder: (context, state) {
                return Text(
                  state is ForgotResetFailure ? state.message : '',
                  style: const TextStyle(color: Colors.red),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
