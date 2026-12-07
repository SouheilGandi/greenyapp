import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenyapp/shared/auth/presentation/bloc/forgot_reset/forgot_reset_bloc.dart';
import 'package:greenyapp/apps/mobile_user/routes/app_router.dart';

class NewPasswordForm extends StatefulWidget {
  const NewPasswordForm({
    required this.context,
    required this.email,
    required this.otp,
    super.key,
  });
  final BuildContext context;
  final String email;
  final String otp;

  @override
  State<NewPasswordForm> createState() => _NewPasswordFormState();
}

class _NewPasswordFormState extends State<NewPasswordForm> {
  final TextEditingController _passwordEditingController =
      TextEditingController();
  final TextEditingController _confirmPasswordEditingController =
      TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _obscureText = true;

  @override
  void dispose() {
    _passwordEditingController.dispose();
    _confirmPasswordEditingController.dispose();
    super.dispose();
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your password';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) return 'Please enter your password';
    if (value != _passwordEditingController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  @override
  Widget build(context) {
    return BlocListener<ForgotResetBloc, ForgotResetState>(
      listener: (context, state) {
        if (state is ForgotResetSuccess) {
          AppRouter.navigateTo('/success-reset-password');
        } else if (state is ForgotResetFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // keep your header and image
              TextFormField(
                controller: _passwordEditingController,
                obscureText: _obscureText,
                validator: _validatePassword,
                decoration: InputDecoration(
                  hintText: 'New Password',
                  suffixIcon: IconButton(
                    icon: const Icon(CupertinoIcons.eye),
                    onPressed:
                        () => setState(() => _obscureText = !_obscureText),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _confirmPasswordEditingController,
                obscureText: _obscureText,
                validator: _validateConfirmPassword,
                decoration: const InputDecoration(hintText: 'Confirm Password'),
              ),
              const SizedBox(height: 20),
              BlocBuilder<ForgotResetBloc, ForgotResetState>(
                builder: (context, state) {
                  final loading = state is ForgotResetLoading;
                  return SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: loading ? null : _onSubmit,
                      child:
                          loading
                              ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                              : const Text('Save'),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onSubmit() {
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) return;
    final password = _passwordEditingController.text.trim();
    context.read<ForgotResetBloc>().add(
      SubmitNewPasswordEvent(
        email: widget.email,
        otp: widget.otp,
        password: password,
      ),
    );
  }
}
