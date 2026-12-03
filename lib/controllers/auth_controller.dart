import 'package:get/get.dart';

import '../model/account_model.dart';
import '../repositories/auth_repository.dart';
import '../repositories/local_auth_repository.dart';
import '../view/login_screen.dart';
import 'home_controller.dart';
import 'bookings_list_controller.dart';
import 'admin_controller.dart';

class AuthController extends GetxService {
  AuthController({AuthRepository? repository})
    : repository = repository ?? LocalAuthRepository();
  final AuthRepository repository;
  static const adminEmail = LocalAuthRepository.vendorEmail;
  static const adminPassword = LocalAuthRepository.vendorPassword;
  static const userEmail = LocalAuthRepository.customerEmail;
  static const userPassword = LocalAuthRepository.customerPassword;
  static AuthController get instance => Get.isRegistered<AuthController>()
      ? Get.find<AuthController>()
      : Get.put(AuthController(), permanent: true);
  final currentAccount = Rxn<Account>();
  // Compatibility with existing owner screens; this flag means vendor, not platform admin.
  final isAdmin = false.obs;
  bool get isVendor => currentAccount.value?.role == AccountRole.vendor;
  final error = ''.obs;
  Future<bool> authenticate(String email, String password) async {
    error.value = '';
    try {
      final account = await repository.signIn(email: email, password: password);
      _clearAccountState();
      currentAccount.value = account;
      isAdmin.value = account.role == AccountRole.vendor;
      return true;
    } on AuthException catch (e) {
      error.value = e.message;
    } catch (_) {
      error.value = 'Unable to sign in. Please try again.';
    }
    return false;
  }

  Future<Account> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required AccountRole role,
  }) => repository.signUp(
    firstName: firstName,
    lastName: lastName,
    email: email,
    password: password,
    role: role,
  );
  void _clearAccountState() {
    if (Get.isRegistered<HomeController>()) {
      final c = Get.find<HomeController>();
      c.favoritePhotos.clear();
      c.search.value = '';
      c.category.value = 'All';
    }
    if (Get.isRegistered<BookingsListController>())
      Get.find<BookingsListController>().selectedFilter.value = 'All';
    if (Get.isRegistered<AdminController>()) {
      final c = Get.find<AdminController>();
      c.tab.value = 0;
      c.requestFilter.value = 'Pending';
      c.rentalFilter.value = 'All';
      c.search.value = '';
    }
  }

  Future<void> logout() async {
    try {
      await repository.signOut();
    } catch (_) {
      Get.snackbar('Unable to sign out', 'Please try again.');
      return;
    }
    _clearAccountState();
    currentAccount.value = null;
    isAdmin.value = false;
    Get.offAll(() => LoginScreen());
  }
}
