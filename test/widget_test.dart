import 'package:build_rent_proj/view/equipment_detail_screen.dart';
import 'package:build_rent_proj/view/booking_detail_screen.dart';
import 'package:build_rent_proj/controllers/booking_controller.dart';
import 'package:build_rent_proj/app/app_theme.dart';
import 'package:build_rent_proj/controllers/bookings_list_controller.dart';
import 'package:build_rent_proj/controllers/home_controller.dart';
import 'package:build_rent_proj/model/booking_model.dart';
import 'package:build_rent_proj/controllers/rental_store.dart';
import 'package:build_rent_proj/model/equipment_model.dart';
import 'package:build_rent_proj/view/all_equipment_screen.dart';
import 'package:build_rent_proj/view/bookings_screen.dart';
import 'package:build_rent_proj/view/home_screen.dart';
import 'package:build_rent_proj/widgets/equipment_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';

void main() {
  test('Booking totals use the selected rate and independent dates', () {
    final mixer = BookingController(pricePerDay: 3000);
    final excavator = BookingController(pricePerDay: 15000);
    expect(mixer.totalAmount, 9000);
    expect(excavator.totalAmount, 45000);
    mixer.updateEndDate(mixer.startDate.value);
    expect(mixer.totalAmount, 3000);
    expect(excavator.duration, 3);
  });

  testWidgets('Confirming a booking adds it to My Bookings once', (
    tester,
  ) async {
    const mixer = Equipment('Concrete Mixer', 'mixer', 3000, '');
    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        home: const BookingScreen(selectedItem: mixer),
      ),
    );

    await tester.tap(find.text('Confirm Booking'));
    await tester.pump();

    final bookings = BookingsListController.instance;
    final added = bookings.bookings.first;
    expect(added.equipment.id, mixer.id);
    expect(added.status, 'Pending');
    expect(added.totalAmount, 9000);
    expect(added.endDate.difference(added.startDate).inDays, 2);
    expect(bookings.bookings.last.totalAmount, 9000);

    await tester.tap(find.text('Confirm Booking'));
    await tester.pump();
    expect(bookings.bookings.length, 1);

    Get.closeAllSnackbars();
    await tester.pumpAndSettle();
    await tester.pumpWidget(
      GetMaterialApp(theme: AppTheme.lightTheme, home: const BookingsScreen()),
    );
    await tester.pumpAndSettle();
    expect(find.text('Concrete Mixer'), findsWidgets);
    expect(find.text('Rs. 9,000'), findsWidgets);
    expect(bookings.bookings.length, 1);
  });

  testWidgets('Every equipment opens its own details and booking', (
    tester,
  ) async {
    for (var index = 0; index < 4; index++) {
      final controller = Get.put(HomeController());
      final item = controller.equipment[index];
      await tester.pumpWidget(
        GetMaterialApp(theme: AppTheme.lightTheme, home: AllEquipmentScreen()),
      );
      await tester.pumpAndSettle();
      await tester.dragUntilVisible(
        find.text(item.name).hitTestable(),
        find.byType(ListView).last,
        const Offset(0, -150),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(item.name));
      await tester.pumpAndSettle();
      final details = tester.widget<EquipmentDetailScreen>(
        find.byType(EquipmentDetailScreen),
      );
      expect(details.selectedItem, same(item));
      await tester.ensureVisible(find.text('Book Now'));
      await tester.tap(find.text('Book Now'));
      await tester.pumpAndSettle();
      final booking = tester.widget<BookingScreen>(find.byType(BookingScreen));
      expect(booking.selectedItem, same(item));
      expect(find.text('Rs. ${item.pricePerDay * 3}'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      Get.reset();
    }
  });

  tearDown(() => Get.reset());

  testWidgets('Equipment list scrolls through data and toggles favorites', (
    tester,
  ) async {
    final controller = Get.put(HomeController());
    await tester.pumpWidget(
      GetMaterialApp(theme: AppTheme.lightTheme, home: AllEquipmentScreen()),
    );
    await tester.pumpAndSettle();
    final firstCard = find.byKey(ValueKey(controller.equipment.first.photo));
    await tester.tap(
      find.descendant(of: firstCard, matching: find.byType(IconButton)),
    );
    await tester.pump();
    expect(controller.isSaved(controller.equipment.first), isTrue);
    await tester.scrollUntilVisible(
      find.text('Concrete Mixer'),
      250,
      scrollable: find
          .descendant(
            of: find.byType(ListView).last,
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Concrete Mixer'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home renders the equipment collection while scrolling', (
    tester,
  ) async {
    await tester.pumpWidget(
      GetMaterialApp(theme: AppTheme.lightTheme, home: HomeScreen()),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Concrete Mixer'),
      250,
      scrollable: find
          .descendant(
            of: find.byType(ListView).last,
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.byType(EquipmentCard), findsWidgets);
    expect(find.text('Concrete Mixer'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Booking list filters and renders newly added data', (
    tester,
  ) async {
    Get.closeAllSnackbars();
    await tester.pumpAndSettle();
    await tester.pumpWidget(
      GetMaterialApp(theme: AppTheme.lightTheme, home: const BookingsScreen()),
    );
    await tester.pumpAndSettle();
    final controller = Get.find<BookingsListController>();
    await tester.tap(find.widgetWithText(TextButton, 'Active'));
    await tester.pumpAndSettle();
    expect(find.text('No bookings found'), findsOneWidget);
    controller.bookings.add(
      Booking(
        id: 'new-booking',
        equipment: RentalStore.instance.equipment[2],
        startDate: DateTime(2026, 12, 1),
        endDate: DateTime(2026, 12, 2),
        status: 'Active',
        totalAmount: 32000,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No bookings found'), findsNothing);
    expect(find.text('Komatsu PC210'), findsOneWidget);
    await tester.tap(find.text('View Details'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.textContaining('Rs. 32,000'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
