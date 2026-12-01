import 'package:build_rent_proj/constants/images.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants/app_colors.dart';
import '../controllers/login_controller.dart';

class LoginScreen extends StatelessWidget {
  LoginScreen({super.key});

  final LoginController controller = Get.put(LoginController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(24, 60, 24, 10),
                decoration: BoxDecoration(
                  color: AppColors.navy,
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(24),
                  ),
                ),
                child: Column(
                  children: [
                    Image.asset(Images.craneImage, height: 126),

                    const SizedBox(height: 12),

                    const Text(
                      'Welcome Back!',
                      style: TextStyle(
                        fontSize: 23,
                        height: 1.18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.lightSurface,
                      ),
                    ),

                    const SizedBox(height: 4),

                    const Text(
                      'Login to continue',
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.18,
                        fontWeight: FontWeight.w500,
                        color: AppColors.lightSurface,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Email TextField
                    TextField(
                      controller: controller.emailController,
                      enableInteractiveSelection: false,
                      decoration: const InputDecoration(
                        hintText: 'Email Address',
                        prefixIcon: Icon(Icons.mail_outline),
                      ),
                    ),

                    const SizedBox(height: 15),

                    // Password TextField
                    Obx(
                      () => TextField(
                        controller: controller.passwordController,
                        obscureText: controller.isPasswordHidden.value,
                        decoration: InputDecoration(
                          hintText: 'Password',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            onPressed: () {
                              controller.togglePassword();
                            },
                            icon: Icon(
                              controller.isPasswordHidden.value
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Remember Me and Forgot Password
                    Row(
                      children: [
                        Obx(
                          () => Checkbox(
                            value: controller.rememberMe.value,
                            activeColor: AppColors.orange,
                            onChanged: (value) {
                              controller.changeRememberMe(value);
                            },
                          ),
                        ),

                        const Expanded(
                          child: Text(
                            'Remember me',
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.18,
                              fontWeight: FontWeight.w500,
                              color: AppColors.lightText,
                            ),
                          ),
                        ),

                        TextButton(
                          onPressed: () {
                            controller.forgotPassword();
                          },
                          child: const Text(
                            'Forgot Password?',
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.orange,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 22),

                    // Login Button
                    ElevatedButton(
                      onPressed: () {
                        controller.login();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.orange,
                        minimumSize: const Size(double.infinity, 48),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                      child: const Text(
                        'Login',
                        style: TextStyle(
                          fontSize: 16,
                          height: 1.18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.lightSurface,
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // OR Divider
                    const Row(
                      children: [
                        Expanded(child: Divider()),

                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            'OR',
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.18,
                              fontWeight: FontWeight.w500,
                              color: AppColors.lightText,
                            ),
                          ),
                        ),

                        Expanded(child: Divider()),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Continue with Google Button
                    OutlinedButton(
                      onPressed: () {},
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 48),
                        backgroundColor: AppColors.lightBackground,
                        side: const BorderSide(color: AppColors.orange),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: const Text(
                        'Continue with Google',
                        style: TextStyle(
                          fontSize: 16,
                          height: 1.18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.lightText,
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Create New Account Button
                    OutlinedButton(
                      onPressed: () {
                        controller.newAccount();
                      },
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 48),
                        backgroundColor: AppColors.lightBackground,
                        side: const BorderSide(color: AppColors.orange),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                      child: const Text(
                        'Create New Account',
                        style: TextStyle(
                          fontSize: 16,
                          height: 1.18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.navy,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
