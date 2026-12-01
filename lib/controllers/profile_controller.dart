import 'package:get/get.dart';

class ProfileController extends GetxController {
  final name = 'Shahla Abbasi';
  final email = 'shahla@gmail.com';
  final bookings = 3;
  final totalSpent = '66K';
  final saved = 2;
  final wallet = '5,000';

  void showMessage(String message) {
    Get.snackbar('BuildRent', message);
  }
}
