import 'package:get/get.dart';

import '../model/booking_model.dart';
import '../model/equipment_model.dart';
import 'rental_store.dart';

class BookingsListController extends GetxController {
  static BookingsListController get instance =>
      Get.isRegistered<BookingsListController>()
      ? Get.find<BookingsListController>()
      : Get.put(BookingsListController(), permanent: true);
  static const filters = [
    'All',
    'Pending',
    'Confirmed',
    'Active',
    'Completed',
    'Rejected',
    'Cancelled',
  ];
  final selectedFilter = 'All'.obs;
  RxList<Booking> get bookings => RentalStore.instance.bookings;
  String? addBooking({
    required Equipment equipment,
    required DateTime startDate,
    required DateTime endDate,
    required int totalAmount,
  }) => RentalStore.instance.request(equipment, startDate, endDate);
  List<Booking> get visibleBookings => RentalStore.instance.customerBookings
      .where(
        (b) =>
            (selectedFilter.value == 'All' || b.status == selectedFilter.value),
      )
      .toList();
}
