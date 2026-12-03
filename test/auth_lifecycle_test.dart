import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:build_rent_proj/app/app_theme.dart';
import 'package:build_rent_proj/controllers/auth_controller.dart';
import 'package:build_rent_proj/view/login_screen.dart';
import 'package:build_rent_proj/view/signup_screen.dart';
import 'package:build_rent_proj/view/admin/admin_shell.dart';
import 'package:build_rent_proj/view/bottom_navigation_bar.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });
  tearDown(() => Get.reset());

  testWidgets(
    'Repeated signup return and logout create fresh usable form controllers',
    (tester) async {
      // Enter Login as a pushed route, as the splash screen does. Registering
      // controllers on the test app's root can hide GetX route cleanup bugs.
      await tester.pumpWidget(
        GetMaterialApp(theme: AppTheme.lightTheme, home: const Scaffold()),
      );
      Get.to(() => const LoginScreen());
      await tester.pumpAndSettle();
      for (final vendor in [false, true, false]) {
        final oldPassword = tester
            .widget<TextField>(find.byType(TextField).at(1))
            .controller!;
        Get.to(() => const SignupScreen());
        await tester.pumpAndSettle();
        final oldName = tester
            .widget<TextField>(find.byType(TextField).first)
            .controller!;
        await tester.ensureVisible(find.widgetWithText(TextButton, 'Login'));
        await tester.tap(find.widgetWithText(TextButton, 'Login'));
        await tester.pumpAndSettle();
        final newPassword = tester
            .widget<TextField>(find.byType(TextField).at(1))
            .controller!;
        expect(identical(oldPassword, newPassword), isFalse);
        expect(() => oldPassword.addListener(() {}), throwsFlutterError);
        expect(() => oldName.addListener(() {}), throwsFlutterError);
        await tester.enterText(
          find.byType(TextField).at(0),
          vendor ? 'admin@gmail.com' : 'user@gmail.com',
        );
        await tester.enterText(
          find.byType(TextField).at(1),
          vendor ? 'admin123' : 'user123',
        );
        // Rebuild the password Obx after navigation, matching the reported crash.
        final visibility = find.descendant(
          of: find.byType(TextField).at(1),
          matching: find.byType(IconButton),
        );
        await tester.tap(visibility);
        await tester.pump();
        await tester.ensureVisible(
          find.widgetWithText(ElevatedButton, 'Login'),
        );
        await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
        await tester.pumpAndSettle();
        expect(
          find.byType(vendor ? AdminShell : Bottomnavigationbar),
          findsOneWidget,
        );
        await AuthController.instance.logout();
        await tester.pumpAndSettle();
        final afterLogout = tester
            .widget<TextField>(find.byType(TextField).at(1))
            .controller!;
        expect(identical(newPassword, afterLogout), isFalse);
        await tester.enterText(
          find.byType(TextField).at(1),
          'typing after logout',
        );
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets(
    'Signup completion replaces a routed login without reusing disposed fields',
    (tester) async {
      await tester.pumpWidget(
        GetMaterialApp(theme: AppTheme.lightTheme, home: const Scaffold()),
      );
      Get.to(() => const LoginScreen());
      await tester.pumpAndSettle();
      final original = tester
          .widget<TextField>(find.byType(TextField).at(1))
          .controller!;
      Get.to(() => const SignupScreen());
      await tester.pumpAndSettle();
      final entries = {
        'First Name': 'New',
        'Last Name': 'Customer',
        'Email Address': 'fresh@example.com',
        'Password': 'password123',
        'Confirm Password': 'password123',
      };
      for (final entry in entries.entries) {
        final field = find.byWidgetPredicate(
          (w) => w is TextField && w.decoration?.hintText == entry.key,
        );
        await tester.ensureVisible(field);
        await tester.enterText(field, entry.value);
      }
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.ensureVisible(
        find.widgetWithText(ElevatedButton, 'Create Account'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ElevatedButton, 'Create Account'));
      await tester.pumpAndSettle();
      Get.closeAllSnackbars();
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField).first).controller!.text,
        'fresh@example.com',
      );
      final password = tester
          .widget<TextField>(find.byType(TextField).at(1))
          .controller!;
      expect(password.text, isEmpty);
      expect(identical(original, password), isFalse);
      expect(() => original.addListener(() {}), throwsFlutterError);
      await tester.enterText(find.byType(TextField).at(1), 'password123');
      await tester.ensureVisible(find.widgetWithText(ElevatedButton, 'Login'));
      await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
      await tester.pumpAndSettle();
      expect(find.byType(Bottomnavigationbar), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
