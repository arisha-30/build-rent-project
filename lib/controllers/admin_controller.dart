import 'package:get/get.dart';

import '../model/booking_model.dart';
import 'auth_controller.dart';
import 'rental_store.dart';

class AdminController extends GetxController {
  final store = RentalStore.instance;
  final tab = 0.obs;
  final requestFilter = 'Pending'.obs;
  final rentalFilter = 'All'.obs;
  final search = ''.obs;
  List<Booking> get requests => store.vendorBookings
      .where(
        (b) => requestFilter.value == 'All' || b.status == requestFilter.value,
      )
      .toList();
  List<Booking> get rentals => store.vendorBookings
      .where(
        (b) =>
            (rentalFilter.value == 'All' || b.status == rentalFilter.value) &&
            ('${b.equipment.name} ${b.customerEmail}').toLowerCase().contains(
              search.value.toLowerCase(),
            ),
      )
      .toList();
  String? updateBooking(String id, String status) {
    if (!AuthController.instance.isAdmin.value) {
      return 'Please sign in as a vendor.';
    }
    return store.changeStatus(id, status, admin: true);
  }
}
