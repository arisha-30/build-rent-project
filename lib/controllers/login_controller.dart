import 'package:build_rent_proj/controllers/signup_controller.dart';
import 'package:build_rent_proj/view/bottom_navigation_bar.dart';
import 'package:build_rent_proj/view/signup_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants/app_colors.dart';
import '../view/home_screen.dart';

class LoginController extends GetxController {
  RxBool rememberMe = false.obs;
  RxBool isPasswordHidden = true.obs;

  final String userEmail = "user@gmail.com";
  final String userPassword = "user123";

  final TextEditingController emailController = TextEditingController(text: 'User@gmail.com');

  final TextEditingController passwordController = TextEditingController(text: 'user123');

  // Password Visibility
  void togglePassword() {
    isPasswordHidden.value = !isPasswordHidden.value;
  }

  // Remember Me
  void changeRememberMe(bool? value) {
    rememberMe.value = value ?? false;
  }

  // Forgot Password
  void forgotPassword() {
    Get.snackbar(
      "Password Recovery",
      "Password recovery is not connected yet",
      backgroundColor: AppColors.snackbar,
      colorText: AppColors.lightSurface,
    );
  }

  void newAccount() {
    Get.off(() => SignupScreen());
  }

  // Login Function
  void login() {
    final email = emailController.text.toLowerCase();
    final password = passwordController.text;

    if (email != userEmail) {
      Get.snackbar(
        "Invalid Email",
        "Login with Registered Email",
        backgroundColor: AppColors.snackbar,
        colorText: AppColors.lightSurface,
      );
      return;
    } else if (password != userPassword) {
      Get.snackbar(
        "Invalid Password",
        "Enter valid password",
        backgroundColor: AppColors.snackbar,
        colorText: AppColors.lightSurface,
      );
      return;
    } else {
      Get.off(() => Bottomnavigationbar());

      Get.snackbar(
        "Welcome!!",
        "Login Successfully",
        backgroundColor: AppColors.snackbar,
        colorText: AppColors.lightSurface,
      );
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
