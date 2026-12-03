import 'package:get/get.dart';

import '../model/equipment_model.dart';
import 'bookings_list_controller.dart';

class BookingController extends GetxController {
  BookingController({required this.pricePerDay}) {
    final now = DateTime.now();
    startDate.value = DateTime(now.year, now.month, now.day);
    endDate.value = startDate.value.add(const Duration(days: 2));
  }

  final int pricePerDay;
  bool _submitted = false;
  final startDate = DateTime.now().obs;
  final endDate = DateTime.now().obs;

  int get duration =>
      DateTime.utc(endDate.value.year, endDate.value.month, endDate.value.day)
          .difference(
            DateTime.utc(
              startDate.value.year,
              startDate.value.month,
              startDate.value.day,
            ),
          )
          .inDays +
      1;
  int get totalAmount => duration * pricePerDay;

  String formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  void updateStartDate(DateTime date) {
    startDate.value = date;

    if (endDate.value.isBefore(date)) {
      endDate.value = date;
    }
  }

  void updateEndDate(DateTime date) {
    if (!date.isBefore(startDate.value)) {
      endDate.value = date;
    }
  }

  void confirmBooking(Equipment equipment) {
    if (_submitted) return;
    final error = BookingsListController.instance.addBooking(
      equipment: equipment,
      startDate: startDate.value,
      endDate: endDate.value,
      totalAmount: totalAmount,
    );
    if (error != null) {
      Get.snackbar('Unable to book', error);
      return;
    }
    _submitted = true;
    Get.snackbar('BuildRent', 'Booking request submitted');
  }
}
