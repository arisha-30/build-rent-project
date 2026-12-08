
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants/app_colors.dart';
import '../controllers/forgot_password_controller.dart';
import '../widgets/theme_toggle.dart';

import 'otp_verification_screen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState
    extends State<ForgotPasswordScreen> {

  late final ForgotPasswordController controller;

  @override
  void initState() {
    super.initState();

    controller = ForgotPasswordController();

    controller.onStart();
  }

  @override
  void dispose() {
    controller.onDelete();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Forgot Password'),

        actions: const [
          ThemeToggle(),
        ],
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,

              children: [
                const SizedBox(height: 35),

                // Lock icon
                Center(
                  child: Container(
                    height: 110,
                    width: 110,

                    decoration: BoxDecoration(
                      color: AppColors.orange.withAlpha(25),
                      borderRadius: BorderRadius.circular(60),
                    ),

                    child: const Icon(
                      Icons.lock_reset,
                      size: 65,
                      color: AppColors.orange,
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                // Heading
                Text(
                  'Forgot Password?',

                  textAlign: TextAlign.center,

                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: colors.onSurface,
                  ),
                ),

                const SizedBox(height: 12),

                // Description
                Text(
                  'Enter your email address to continue '
                  'with OTP verification.',

                  textAlign: TextAlign.center,

                  style: TextStyle(
                    fontSize: 15,
                    color: colors.onSurfaceVariant,
                  ),
                ),

                const SizedBox(height: 30),

                // Email TextField
                TextField(
                  controller: controller.emailController,

                  keyboardType: TextInputType.emailAddress,

                  decoration: const InputDecoration(
                    hintText: 'Email Address',

                    prefixIcon: Icon(
                      Icons.mail_outline,
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Send OTP Button
                ElevatedButton(
                  onPressed: () {
                    if (controller.validateEmail()) {
                      Get.to(
                        () => OtpVerificationScreen(
                          controller: controller,
                        ),
                      );
                    }
                  },

                  child: const Text('Send Demo OTP'),
                ),

                const SizedBox(height: 16),

                // Demo information
                Text(
                  'This is a demo verification. '
                  'No email will be sent.',

                  textAlign: TextAlign.center,

                  style: TextStyle(
                    fontSize: 12,
                    color: colors.onSurfaceVariant,
                  ),
                ),

                const SizedBox(height: 12),

                // Back to login
                TextButton(
                  onPressed: () {
                    Get.back();
                  },

                  child: const Text(
                    'Back to Login',

                    style: TextStyle(
                      color: AppColors.orange,
                      fontWeight: FontWeight.bold,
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
