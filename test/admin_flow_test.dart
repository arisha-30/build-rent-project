import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:build_rent_proj/app/app_theme.dart';
import 'package:build_rent_proj/controllers/admin_controller.dart';
import 'package:build_rent_proj/controllers/auth_controller.dart';
import 'package:build_rent_proj/controllers/home_controller.dart';
import 'package:build_rent_proj/controllers/rental_store.dart';
import 'package:build_rent_proj/model/equipment_model.dart';
import 'package:build_rent_proj/view/admin/admin_shell.dart';
import 'package:build_rent_proj/view/admin/equipment_form_screen.dart';
import 'package:build_rent_proj/view/admin/request_detail_screen.dart';
import 'package:build_rent_proj/view/admin/owner_equipment_detail_screen.dart';
import 'package:build_rent_proj/view/admin/availability_screen.dart';
import 'package:build_rent_proj/view/admin/rentals_screen.dart';
import 'package:build_rent_proj/view/all_equipment_screen.dart';
import 'package:build_rent_proj/view/booking_detail_screen.dart';
import 'package:build_rent_proj/view/bookings_screen.dart';
import 'package:build_rent_proj/view/login_screen.dart';
import 'package:build_rent_proj/view/bottom_navigation_bar.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    Get.testMode = true;
    SharedPreferences.setMockInitialValues({});
  });
  tearDown(() => Get.reset());
  final start = RentalStore.day(DateTime.now()).add(const Duration(days: 5));
  final end = start.add(const Duration(days: 2));

  test('Fixed credentials distinguish roles, trim email, and reject invalid credentials', () async {
    final auth = AuthController.instance;
    expect(await auth.authenticate(' ADMIN@gmail.com ', 'admin123'), isTrue);
    expect(auth.isAdmin.value, isTrue);
    expect(await auth.authenticate('user@gmail.com', 'user123'), isTrue);
    expect(auth.isAdmin.value, isFalse);
    expect(await auth.authenticate('admin@gmail.com', 'user123'), isFalse);
    expect(await auth.authenticate('unknown@gmail.com', 'user123'), isFalse);
  });

  test('Catalogue, booking snapshots, statuses and blocked dates survive reloading', () async {
    final store = RentalStore.instance;
    await store.initialize();
    const item = Equipment(
      'Site Crane',
      'crane',
      25000,
      '',
      equipmentId: 'crane-1',
      category: 'Cranes',
    );
    store.saveEquipment(item);
    expect(HomeController().equipment.any((e) => e.id == item.id), isTrue);
    expect(store.request(item, start, end), isNull);
    final id = store.bookings.single.id;
    store.saveEquipment(
      const Equipment(
        'Updated Crane',
        'crane',
        35000,
        '',
        equipmentId: 'crane-1',
        category: 'Cranes',
      ),
    );
    expect(store.bookings.single.totalAmount, 75000);
    expect(store.bookings.single.equipment.name, 'Site Crane');
    expect(store.changeStatus(id, 'Confirmed', admin: true), isNull);
    expect(
      store.blockDates(
        'crane-1',
        end.add(const Duration(days: 1)),
        end.add(const Duration(days: 2)),
      ),
      isNull,
    );
    await store.persist();
    final restored = RentalStore();
    await restored.initialize();
    expect(restored.findEquipment('crane-1')!.pricePerDay, 35000);
    expect(restored.bookings.single.status, 'Confirmed');
    expect(restored.bookings.single.totalAmount, 75000);
    expect(restored.blocks['crane-1']!.length, 2);
  });

  test('Conflicts, blocked dates, unavailable equipment and status transitions are validated', () {
    final store = RentalStore.instance;
    final item = store.equipment.first;
    expect(store.request(item, start, end), isNull);
    final first = store.bookings.first.id;
    expect(
      store.request(item, start.add(const Duration(days: 1)), end),
      isNull,
    );
    final second = store.bookings.first.id;
    expect(store.changeStatus(first, 'Confirmed', admin: true), isNull);
    expect(store.changeStatus(second, 'Confirmed', admin: true), isNotNull);
    expect(store.blockDates(item.id, start, end), isNotNull);
    expect(store.changeStatus(first, 'Completed', admin: true), isNotNull);
    expect(store.changeStatus(first, 'Rejected', admin: false), isNotNull);
    expect(store.changeStatus(first, 'Active', admin: true), isNull);
    expect(store.changeStatus(first, 'Cancelled', admin: false), isNotNull);
    expect(store.changeStatus(first, 'Completed', admin: true), isNull);
    expect(store.changeStatus(second, 'Rejected', admin: true), isNull);
    expect(store.blockDates(item.id, start, end), isNull);
    expect(store.request(item, start, end), isNotNull);
    for (final date in [...store.blocks[item.id]!]) {
      store.unblock(item.id, date);
    }
    expect(store.request(item, start, end), isNull);
    expect(
      store.changeStatus(store.bookings.first.id, 'Cancelled', admin: false),
      isNull,
    );
    store.saveEquipment(item.copyWith(available: false));
    expect(store.request(item, start, end), isNotNull);
    expect(store.request(item, end, start), isNotNull);
  });

  testWidgets('Login routes each role and logout permits switching accounts', (
    tester,
  ) async {
    await tester.pumpWidget(
      GetMaterialApp(theme: AppTheme.lightTheme, home: LoginScreen()),
    );
    await tester.enterText(find.byType(TextField).at(0), 'admin@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'admin123');
    await tester.ensureVisible(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();
    expect(find.byType(AdminShell), findsOneWidget);
    await AuthController.instance.logout();
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'user@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'user123');
    await tester.ensureVisible(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();
    expect(find.byType(Bottomnavigationbar), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Admin adds equipment, user books it, admin approves and user sees the status',
    (tester) async {
      final store = RentalStore.instance;
      await AuthController.instance.authenticate('admin@gmail.com', 'admin123');
      Get.put(AdminController());
      await tester.pumpWidget(
        GetMaterialApp(theme: AppTheme.lightTheme, home: const AdminShell()),
      );
      Get.to(() => const EquipmentFormScreen());
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'New Site Crane',
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'Heavy lifting for site work.',
      );
      await tester.ensureVisible(
        find.widgetWithText(TextFormField, 'Price per day (Rs.)'),
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Price per day (Rs.)'),
        '12500',
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await tester.dragUntilVisible(
        find.text('Save Equipment').hitTestable(),
        find.byType(ListView).last,
        const Offset(0, -150),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save Equipment'));
      await tester.pumpAndSettle();
      expect(store.equipment.last.name, 'New Site Crane');
      Get.closeAllSnackbars();
      await tester.pumpAndSettle();
      await AuthController.instance.authenticate('user@gmail.com', 'user123');
      Get.put(HomeController());
      Get.offAll(() => AllEquipmentScreen());
      await tester.pumpAndSettle();
      await tester.dragUntilVisible(
        find.text('New Site Crane').hitTestable(),
        find.byType(ListView).last,
        const Offset(0, -150),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('New Site Crane'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Book Now'));
      await tester.tap(find.text('Book Now'));
      await tester.pumpAndSettle();
      expect(find.byType(BookingScreen), findsOneWidget);
      await tester.ensureVisible(find.text('Confirm Booking'));
      await tester.tap(find.text('Confirm Booking'));
      await tester.pumpAndSettle();
      expect(store.bookings.single.totalAmount, 37500);
      expect(store.bookings.single.status, 'Pending');
      Get.closeAllSnackbars();
      await tester.pumpAndSettle();
      await AuthController.instance.authenticate('admin@gmail.com', 'admin123');
      Get.put(AdminController());
      Get.offAll(
        () => RequestDetailScreen(bookingId: store.bookings.single.id),
      );
      await tester.pumpAndSettle();
      await tester.dragUntilVisible(
        find.text('Approve Request').hitTestable(),
        find.byType(ListView).last,
        const Offset(0, -150),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Approve Request'));
      await tester.pumpAndSettle();
      expect(find.text('Booking Approved!'), findsOneWidget);
      await AuthController.instance.authenticate('user@gmail.com', 'user123');
      Get.offAll(() => const BookingsScreen());
      await tester.pumpAndSettle();
      expect(find.text('New Site Crane'), findsOneWidget);
      expect(find.text('Confirmed'), findsWidgets);
      expect(store.bookings.single.status, 'Confirmed');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Admin screens fit a narrow mobile viewport in both themes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
      await AuthController.instance.authenticate('admin@gmail.com', 'admin123');
      final store = RentalStore.instance;
      await AuthController.instance.authenticate('user@gmail.com', 'user123');
      if (store.bookings.isEmpty)
        store.request(store.equipment.first, start, end);
      await AuthController.instance.authenticate('admin@gmail.com', 'admin123');
      final c = Get.put(AdminController());
      await tester.pumpWidget(
        GetMaterialApp(theme: theme, home: const AdminShell()),
      );
      await tester.pumpAndSettle();
      for (var tab = 0; tab < 4; tab++) {
        c.tab.value = tab;
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
      for (final screen in <Widget>[
        const EquipmentFormScreen(),
        OwnerEquipmentDetailScreen(equipmentId: store.equipment.first.id),
        AvailabilityScreen(equipmentId: store.equipment.first.id),
        const RentalsScreen(),
        const RentalsScreen(history: true),
        RequestDetailScreen(bookingId: store.bookings.first.id),
        BookingResultScreen(
          bookingId: store.bookings.first.id,
          approved: false,
        ),
      ]) {
        Get.to(() => screen);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        Get.back();
        await tester.pumpAndSettle();
      }
    }
  });
}
