import 'package:get/get.dart';
import 'package:flutter/material.dart';

import '../view/bottom_navigation_bar.dart';
import '../view/admin/admin_shell.dart';
import '../view/signup_screen.dart';
import 'auth_controller.dart';

class LoginController extends GetxController {
  LoginController({String? initialEmail})
    : emailController = TextEditingController(
        text: initialEmail ?? AuthController.userEmail,
      ),
      passwordController = TextEditingController(
        text: initialEmail == null ? AuthController.userPassword : '',
      );
  final rememberMe = false.obs,
      isPasswordHidden = true.obs,
      isLoading = false.obs;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  void togglePassword() => isPasswordHidden.toggle();
  void changeRememberMe(bool? value) => rememberMe.value = value ?? false;
  void forgotPassword() => Get.snackbar(
    'Password recovery',
    'Password recovery will be available when the authentication server is connected.',
  );
  void newAccount() => Get.to(() => SignupScreen());
  Future<void> login() async {
    if (isLoading.value) return;
    isLoading.value = true;
    final auth = AuthController.instance;
    final success = await auth.authenticate(
      emailController.text,
      passwordController.text,
    );
    if (isClosed) return;
    isLoading.value = false;
    if (!success) {
      Get.snackbar('Unable to sign in', auth.error.value);
      return;
    }
    Get.offAll(
      () => auth.isVendor ? const AdminShell() : const Bottomnavigationbar(),
    );
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
