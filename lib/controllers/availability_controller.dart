import 'package:get/get.dart';

import 'rental_store.dart';

class AvailabilityController extends GetxController {
  AvailabilityController(this.equipmentId);
  final String equipmentId;
  final month = DateTime(DateTime.now().year, DateTime.now().month).obs;
  final selected = RentalStore.day(DateTime.now()).obs;
  void moveMonth(int delta) =>
      month.value = DateTime(month.value.year, month.value.month + delta);
  String status(DateTime date) {
    final store = RentalStore.instance;
    if ((store.blocks[equipmentId] ?? []).contains(RentalStore.dateKey(date)))
      return 'Blocked';
    if (store.bookings.any(
      (b) =>
          b.equipment.id == equipmentId &&
          ['Confirmed', 'Active'].contains(b.status) &&
          !date.isBefore(b.startDate) &&
          !date.isAfter(b.endDate),
    )) {
      return 'Booked';
    }
    return 'Available';
  }

  void toggleSelected() {
    final store = RentalStore.instance;
    if (status(selected.value) == 'Blocked') {
      store.unblock(equipmentId, RentalStore.dateKey(selected.value));
    } else {
      final error = store.blockDates(
        equipmentId,
        selected.value,
        selected.value,
      );
      if (error != null) Get.snackbar('Unable to block date', error);
    }
  }
}
