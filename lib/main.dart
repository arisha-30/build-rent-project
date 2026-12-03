import 'package:build_rent_proj/app/app_theme.dart';

import 'controllers/rental_store.dart';
import 'controllers/auth_controller.dart';
import 'repositories/local_auth_repository.dart';

import 'package:build_rent_proj/view/splash.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Replace LocalAuthRepository with your backend implementation of AuthRepository.
  Get.put(AuthController(repository: LocalAuthRepository()), permanent: true);
  await RentalStore.instance.initialize();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      title: 'BUILD-RENT',

      home: const SplashScreen(),
    );
  }
}
