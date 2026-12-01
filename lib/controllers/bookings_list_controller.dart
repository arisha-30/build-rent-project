import 'package:get/get.dart';

import '../model/booking_model.dart';
import '../model/equipment_model.dart';

class BookingsListController extends GetxController {
  static const filters = ['All', 'Pending', 'Confirmed', 'Active', 'Completed'];
  final selectedFilter = 'All'.obs;

  // Add booking records here; the screen builds one card for each record.
  final bookings = <Booking>[
    Booking(
      id: 'booking-1',
      equipment: const Equipment(
        'Komatsu PC210',
        'komatsu',
        16000,
        '2.5',

      ),
      startDate: DateTime(2026, 11, 18),
      endDate: DateTime(2026, 11, 20),
      status: 'Pending',
      totalAmount: 48000,
    ),
    Booking(
      id: 'booking-2',
      equipment: const Equipment('Concrete Mixer', 'mixer', 3000, ''),
      startDate: DateTime(2026, 11, 10),
      endDate: DateTime(2026, 11, 12),
      status: 'Confirmed',
      totalAmount: 18000,
    ),
  ].obs;

  List<Booking> get visibleBookings {
    final filter = selectedFilter.value;
    return bookings
        .where((item) => filter == 'All' || item.status == filter)
        .toList();
  }
}
