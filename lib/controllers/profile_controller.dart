
import 'package:get/get.dart';

import '../model/equipment_model.dart';
import 'auth_controller.dart';
import 'bookings_list_controller.dart';

class ProfileController extends GetxController {
  final auth = AuthController.instance;

  final bookingsController =
      BookingsListController.instance;

  final isLoading = false.obs;
  final errorMessage = ''.obs;

  String get name =>
      auth.currentAccount.value?.name ?? 'Customer';

  String get email =>
      auth.currentAccount.value?.email ?? '';

  String get initial {
    final value = name.trim();

    return value.isEmpty
        ? 'C'
        : value[0].toUpperCase();
  }

  int get bookings =>
      bookingsController.customerBookings.length;

  int get approvedAmount =>
      bookingsController.customerBookings
          .where(
            (b) => [
              'Confirmed',
              'Active',
              'Completed',
            ].contains(b.status),
          )
          .fold<int>(
            0,
            (sum, b) => sum + b.totalAmount,
          );

  String get totalSpent =>
      Equipment.money(approvedAmount);

  @override
  void onInit() {
    super.onInit();
    fetchProfile();
  }

  Future<void> fetchProfile() async {
    if (isLoading.value) return;

    isLoading.value = true;
    errorMessage.value = '';

    final version = auth.sessionVersion;

    try {
      await auth.fetchProfile();

      if (isClosed ||
          version != auth.sessionVersion) {
        return;
      }

      await bookingsController.fetchBookings();

      if (isClosed ||
          version != auth.sessionVersion) {
        return;
      }

      if (bookingsController.errorMessage.value.isNotEmpty) {
        errorMessage.value =
            bookingsController.errorMessage.value;
      }

    } catch (e) {
      if (!isClosed &&
          version == auth.sessionVersion) {
        errorMessage.value = e.toString().replaceFirst(
          'Exception: ',
          '',
        );
      }

    } finally {
      if (!isClosed) {
        isLoading.value = false;
      }
    }
  }

}