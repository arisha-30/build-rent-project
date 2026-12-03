import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:build_rent_proj/app/app_theme.dart';
import 'package:build_rent_proj/controllers/auth_controller.dart';
import 'package:build_rent_proj/controllers/rental_store.dart';
import 'package:build_rent_proj/model/account_model.dart';
import 'package:build_rent_proj/model/equipment_model.dart';
import 'package:build_rent_proj/repositories/auth_repository.dart';
import 'package:build_rent_proj/repositories/local_auth_repository.dart';
import 'package:build_rent_proj/view/login_screen.dart';
import 'package:build_rent_proj/view/signup_screen.dart';
import 'package:build_rent_proj/view/admin/admin_shell.dart';
import 'package:build_rent_proj/view/bottom_navigation_bar.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    Get.testMode = true;
  });
  tearDown(() => Get.reset());
  Future<Account> register(
    LocalAuthRepository repo,
    String email,
    AccountRole role,
  ) => repo.signUp(
    firstName: 'New',
    lastName: 'Member',
    email: email,
    password: 'password123',
    role: role,
  );

  test('Both roles persist, keep stable identity, and sign in after repository recreation', () async {
    final repo = LocalAuthRepository();
    for (final role in AccountRole.values) {
      final account = await register(repo, ' ${role.name}@example.com ', role);
      final signedIn = await LocalAuthRepository().signIn(
        email: '${role.name.toUpperCase()}@EXAMPLE.COM',
        password: 'password123',
      );
      expect(signedIn.id, account.id);
      expect(signedIn.role, role);
      expect(signedIn.name, 'New Member');
    }
    final raw = (await SharedPreferences.getInstance()).getString(
      LocalAuthRepository.storageKey,
    )!;
    expect(raw.contains('password123'), isFalse);
    expect((jsonDecode(raw) as List).length, 2);
  });
  test(
    'Duplicate emails cannot change a role or overwrite demo accounts',
    () async {
      final repo = LocalAuthRepository();
      await register(repo, 'member@example.com', AccountRole.customer);
      await expectLater(
        register(repo, ' MEMBER@example.com ', AccountRole.vendor),
        throwsA(isA<AuthException>()),
      );
      await expectLater(
        register(repo, 'admin@gmail.com', AccountRole.customer),
        throwsA(isA<AuthException>()),
      );
      await expectLater(
        register(repo, 'user@gmail.com', AccountRole.vendor),
        throwsA(isA<AuthException>()),
      );
      expect(
        (await repo.signIn(
          email: 'member@example.com',
          password: 'password123',
        )).role,
        AccountRole.customer,
      );
      await expectLater(
        repo.signIn(email: 'member@example.com', password: 'wrong'),
        throwsA(isA<AuthException>()),
      );
    },
  );
  test('Invalid registration and concurrent duplicates do not create extra accounts', () async {
    final repo = LocalAuthRepository();
    await expectLater(
      register(repo, 'invalid', AccountRole.customer),
      throwsA(isA<AuthException>()),
    );
    await expectLater(
      repo.signUp(
        firstName: '',
        lastName: 'Member',
        email: 'x@example.com',
        password: 'password123',
        role: AccountRole.customer,
      ),
      throwsA(isA<AuthException>()),
    );
    await expectLater(
      repo.signUp(
        firstName: 'New',
        lastName: 'Member',
        email: 'x@example.com',
        password: '123',
        role: AccountRole.customer,
      ),
      throwsA(isA<AuthException>()),
    );
    final first = register(repo, 'unique@example.com', AccountRole.vendor);
    final second = register(repo, 'unique@example.com', AccountRole.vendor);
    await expectLater(second, throwsA(isA<AuthException>()));
    await first;
    expect(
      (jsonDecode(
        (await SharedPreferences.getInstance()).getString(
          LocalAuthRepository.storageKey,
        )!,
      ) as List).length,
      1,
    );
  });
  test('New accounts only see their own inventory and bookings', () async {
    final repo = LocalAuthRepository();
    final vendor = await register(
      repo,
      'vendor@example.com',
      AccountRole.vendor,
    );
    await register(repo, 'customer@example.com', AccountRole.customer);
    final auth = Get.put(AuthController(repository: repo), permanent: true);
    final store = RentalStore.instance;
    await auth.authenticate('vendor@example.com', 'password123');
    expect(store.vendorEquipment, isEmpty);
    final item = Equipment(
      'Vendor Drill',
      'category_1',
      500,
      '',
      equipmentId: 'new-drill',
      vendorId: vendor.id,
    );
    store.saveEquipment(item);
    expect(store.vendorEquipment.single.id, item.id);
    expect(() => store.saveEquipment(store.equipment.first), throwsStateError);
    await auth.authenticate('customer@example.com', 'password123');
    final date = DateTime.now().add(const Duration(days: 2));
    expect(store.request(item, date, date), isNull);
    expect(
      store.customerBookings.single.customerId,
      auth.currentAccount.value!.id,
    );
    final booking = store.bookings.single;
    await auth.authenticate('user@gmail.com', 'user123');
    expect(store.customerBookings, isEmpty);
    expect(
      store.changeStatus(booking.id, 'Cancelled', admin: false),
      isNotNull,
    );
    await auth.authenticate('admin@gmail.com', 'admin123');
    expect(store.vendorBookings, isEmpty);
    expect(store.changeStatus(booking.id, 'Confirmed', admin: true), isNotNull);
    await auth.authenticate('vendor@example.com', 'password123');
    expect(store.vendorBookings.single.id, booking.id);
    expect(store.changeStatus(booking.id, 'Confirmed', admin: true), isNull);
  });

  for (final role in AccountRole.values) {
    testWidgets(
      '${role.name} can sign up through the form and sign in to the right screen',
      (tester) async {
        await tester.pumpWidget(
          GetMaterialApp(theme: AppTheme.lightTheme, home: LoginScreen()),
        );
        Get.to(() => SignupScreen());
        await tester.pumpAndSettle();
        await tester.ensureVisible(
          find.widgetWithText(
            ChoiceChip,
            role == AccountRole.customer ? 'Customer' : 'Vendor',
          ),
        );
        await tester.tap(
          find.widgetWithText(
            ChoiceChip,
            role == AccountRole.customer ? 'Customer' : 'Vendor',
          ),
        );
        final values = {
          'First Name': 'Test',
          'Last Name': 'Person',
          'Email Address': '${role.name}@example.com',
          'Password': 'password123',
          'Confirm Password': 'password123',
        };
        for (final entry in values.entries) {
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
        expect(find.byType(LoginScreen), findsOneWidget);
        Get.closeAllSnackbars();
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byType(TextField).at(0),
          '${role.name}@example.com',
        );
        await tester.enterText(find.byType(TextField).at(1), 'password123');
        await tester.ensureVisible(
          find.widgetWithText(ElevatedButton, 'Login'),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
        await tester.pumpAndSettle();
        expect(AuthController.instance.currentAccount.value!.role, role);
        expect(
          find.byType(
            role == AccountRole.vendor ? AdminShell : Bottomnavigationbar,
          ),
          findsOneWidget,
        );
        if (role == AccountRole.vendor)
          expect(find.text('Hello, Test Person'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
