import 'package:flutter/material.dart';

import 'package:greenyapp/shared/auth/presentation/widgets/form_card.dart';
import 'package:greenyapp/apps/mobile_user/routes/app_router.dart'; // if you use colors/constants

class ConfirmAuth extends StatelessWidget {
  const ConfirmAuth({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      child: Scaffold(
        body: Center(
          child: Container(
            color: Theme.of(context).colorScheme.surface,
            child: _buildBody(context),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            // Background header image + welcome text (optional)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 220,
                decoration: const BoxDecoration(
                  // If you have a top decorative image, place it here
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 40),
                    Text(
                      'Welcome !',
                      style: Theme.of(
                        context,
                      ).textTheme.headlineMedium?.copyWith(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Check your inbox',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),

            // FormCard content
            Padding(
              padding: const EdgeInsets.only(top: 140.0),
              child: FormCard(
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      "assets/core/Logo.png",
                      width: 110,
                      height: 110,
                    ),
                    const SizedBox(height: 12),
                    Image.asset(
                      "assets/core/Confirm.png",
                      width: 80,
                      height: 80,
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      "The email has been sent",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      "Please check your inbox and click on the link received to reset your password.",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 15),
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
                    const SizedBox(height: 20),
                    TextButton(
                      onPressed: () {
                        // Optional: open app help or resend link flow
                        AppRouter.navigateTo('/forgot');
                      },
                      child: const Text("Didn't receive it? Send again"),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
