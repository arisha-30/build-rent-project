import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../model/account_model.dart';
import '../repositories/auth_repository.dart';
import '../view/login_screen.dart';
import 'auth_controller.dart';

class SignupController extends GetxController {
  final isPasswordHidden = true.obs,
      isConfirmPasswordHidden = true.obs,
      isLoading = false.obs;
  final role = AccountRole.customer.obs;
  final firstNameController = TextEditingController(),
      lastNameController = TextEditingController(),
      emailController = TextEditingController(),
      passwordController = TextEditingController(),
      confirmPasswordController = TextEditingController();
  void togglePassword() => isPasswordHidden.toggle();
  void toggleConfirmPassword() => isConfirmPasswordHidden.toggle();
  Future<void> signup() async {
    if (isLoading.value) return;
    if (passwordController.text != confirmPasswordController.text) {
      Get.snackbar('Password mismatch', 'Passwords do not match.');
      return;
    }
    isLoading.value = true;
    try {
      final account = await AuthController.instance.register(
        firstName: firstNameController.text,
        lastName: lastNameController.text,
        email: emailController.text,
        password: passwordController.text,
        role: role.value,
      );
      if (isClosed) return;
      // Pass data to a fresh screen instead of reusing a controller on a route
      // that offAll is about to remove and dispose.
      Get.offAll(() => LoginScreen(initialEmail: account.email));
      Get.snackbar(
        'Account created',
        'Your ${account.role.name} account is ready. Sign in with your email and password.',
      );
    } on AuthException catch (e) {
      if (isClosed) return;
      Get.snackbar('Unable to create account', e.message);
    } catch (_) {
      if (isClosed) return;
      Get.snackbar('Unable to create account', 'Please try again.');
    } finally {
      if (!isClosed) isLoading.value = false;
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
