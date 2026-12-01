import 'package:build_rent_proj/view/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants/app_colors.dart';

class SignupController extends GetxController {
  RxBool isPasswordHidden = true.obs;
  RxBool isConfirmPasswordHidden = true.obs;

  final TextEditingController firstNameController = TextEditingController();

  final TextEditingController lastNameController = TextEditingController();

  final TextEditingController emailController = TextEditingController();

  final TextEditingController passwordController = TextEditingController();

  final TextEditingController confirmPasswordController =
      TextEditingController();

  // Password Visibility
  void togglePassword() {
    isPasswordHidden.value = !isPasswordHidden.value;
  }

  // Confirm Password Visibility
  void toggleConfirmPassword() {
    isConfirmPasswordHidden.value = !isConfirmPasswordHidden.value;
  }

  // Signup Function
  void signup() {
    final firstName = firstNameController.text.trim();
    final lastName = lastNameController.text.trim();
    final email = emailController.text.trim().toLowerCase();
    final password = passwordController.text;
    final confirmPassword = confirmPasswordController.text;

    if (firstName.isEmpty) {
      Get.snackbar(
        "Invalid First Name",
        "Please enter your first name",
        backgroundColor: AppColors.snackbar,
        colorText: AppColors.lightSurface,
      );
      return;
    } else if (lastName.isEmpty) {
      Get.snackbar(
        "Invalid Last Name",
        "Please enter your last name",
        backgroundColor: AppColors.snackbar,
        colorText: AppColors.lightSurface,
      );
      return;
    } else if (password.isEmpty) {
      Get.snackbar(
        "Invalid Password",
        "Please enter your password",
        backgroundColor: AppColors.snackbar,
        colorText: AppColors.lightSurface,
      );
      return;
    } else if (confirmPassword.isEmpty) {
      Get.snackbar(
        "Confirm Password",
        "Please confirm your password",
        backgroundColor: AppColors.snackbar,
        colorText: AppColors.lightSurface,
      );
      return;
    } else if (password != confirmPassword) {
      Get.snackbar(
        "Password Mismatch",
        "Passwords do not match",
        backgroundColor: AppColors.snackbar,
        colorText: AppColors.lightSurface,
      );
      return;
    } else {
      Get.back();

      Get.snackbar(
        "Success",
        "Account Created!!",
        backgroundColor: AppColors.snackbar,
        colorText: AppColors.lightSurface,
      );
      Get.off(() => LoginScreen());
    }
  }

  @override
  void onClose() {
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
