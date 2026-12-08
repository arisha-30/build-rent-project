// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// class ThemeController extends GetxService {
//   static ThemeController get instance =>
//       Get.isRegistered<ThemeController>()
//           ? Get.find<ThemeController>()
//           : Get.put(ThemeController(), permanent: true);

//   ThemeMode mode = ThemeMode.light;

//   Future<void> _writes = Future.value();

//   Future<void> initialize() async {
//     final prefs = await SharedPreferences.getInstance();

//     mode = prefs.getBool('build_rent_dark_theme') == true
//         ? ThemeMode.dark
//         : ThemeMode.light;
//   }

//   void toggle() {
//     mode = mode == ThemeMode.dark
//         ? ThemeMode.light
//         : ThemeMode.dark;

//     Get.changeThemeMode(mode);

//     final dark = mode == ThemeMode.dark;

//     _writes = _writes.then((_) async {
//       final prefs = await SharedPreferences.getInstance();
//       await prefs.setBool('build_rent_dark_theme', dark);
//     }).catchError((Object _) {});
//   }
// }

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController extends GetxService {
  static ThemeController get instance => Get.isRegistered<ThemeController>()
      ? Get.find<ThemeController>()
      : Get.put(ThemeController(), permanent: true);
  ThemeMode mode = ThemeMode.light;
  Future<void> _writes = Future.value();
  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    mode = prefs.getBool('build_rent_dark_theme') == true
        ? ThemeMode.dark
        : ThemeMode.light;
  }

  void toggle() {
    mode = mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    Get.changeThemeMode(mode);
    final dark = mode == ThemeMode.dark;
    _writes = _writes
        .then((_) async {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool('build_rent_dark_theme', dark);
        })
        .catchError((Object _) {});
  }
}
