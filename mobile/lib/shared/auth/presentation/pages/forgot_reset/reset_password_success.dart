import 'package:flutter/material.dart';

import 'package:greenyapp/shared/auth/presentation/widgets/form_card.dart';
import 'package:greenyapp/apps/mobile_user/routes/app_router.dart';

class ResetPasswordSuccessPage extends StatelessWidget {
  const ResetPasswordSuccessPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Container(
          color: Theme.of(context).colorScheme.surface,
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.only(top: 120.0, left: 16, right: 16),
              child: FormCard(
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      "assets/core/Logo.png",
                      width: 100,
                      height: 100,
                    ),
                    const SizedBox(height: 12),
                    Image.asset(
                      "assets/core/Confirm.png",
                      width: 90,
                      height: 90,
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      "Success !",
                      style: TextStyle(
                        fontSize: 22.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      "Congratulations ! Your password has been successfully reset.",
                      style: TextStyle(fontSize: 18),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 28),
                    SizedBox(
                      width: 220,
                      height: 44,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () {
                          AppRouter.navigateTo('/login');
                        },
                        child: const Text(
                          "Login",
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
