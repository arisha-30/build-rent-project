
import 'dart:convert';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../constants/api_constants.dart';
import '../model/booking_model.dart';
import '../model/equipment_model.dart';
import 'auth_controller.dart';
import 'home_controller.dart';

class AdminController extends GetxController {
  final auth = AuthController.instance;

  final tab = 0.obs;
  final requestFilter = 'Pending'.obs;
  final rentalFilter = 'All'.obs;
  final search = ''.obs;

  final equipmentCount = 0.obs;
  final pendingRequests = 0.obs;
  final activeRentals = 0.obs;

  final bookingsByStatus = <String, int>{}.obs;
  final recentRequests = <Booking>[].obs;

  final isLoading = true.obs;
  final errorMessage = ''.obs;

  final vendorEquipment = <Equipment>[].obs;
  final isEquipmentLoading = false.obs;
  final equipmentError = ''.obs;
  final busyEquipment = <String>{}.obs;

  final vendorBookings = <Booking>[].obs;
  final isBookingsLoading = false.obs;
  final bookingError = ''.obs;
  final busyBookings = <String>{}.obs;

  late final Worker tabWorker;

  int _dashboardRequest = 0;
  int _equipmentRequest = 0;
  int _bookingRequest = 0;

  @override
  void onInit() {
    super.onInit();

    fetchDashboard();

    tabWorker = ever(tab, (value) {
      if (value == 0 || value == 3) {
        fetchDashboard();
      } else if (value == 1) {
        fetchVendorEquipment();
      } else if (value == 2) {
        fetchVendorBookings();
      }
    });
  }

  @override
  void onClose() {
    tabWorker.dispose();
    super.onClose();
  }

  bool _isCurrentSession(int version) {
    return !isClosed && version == auth.sessionVersion;
  }

  Map<String, String> headers(String token) => {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
    'ngrok-skip-browser-warning': 'true',
  };

  String cleanError(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }

  String getApiError(http.Response response) {
    try {
      return jsonDecode(response.body)['error']['message'].toString();
    } catch (_) {
      return 'Request failed (${response.statusCode}).';
    }
  }

  Future<void> fetchDashboard() async {
    if (!auth.isVendor || isClosed) return;

    final request = ++_dashboardRequest;
    final version = auth.sessionVersion;

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final response = await auth.authorizedRequest(
        (token) => http.get(
          Uri.parse(ApiConstants.vendorDashboard),
          headers: headers(token),
        ).timeout(const Duration(seconds: 15)),
      );

      if (!_isCurrentSession(version) ||
          request != _dashboardRequest) {
        return;
      }

      if (response.statusCode != 200) {
        throw Exception(getApiError(response));
      }

      final data = jsonDecode(response.body)['data'];

      equipmentCount.value = data['equipmentCount'] as int;
      pendingRequests.value = data['pendingRequests'] as int;
      activeRentals.value = data['activeRentals'] as int;

      bookingsByStatus.assignAll(
        Map<String, int>.from(data['bookingsByStatus']),
      );

      recentRequests.assignAll(
        (data['recentRequests'] as List).map(
          (item) => Booking.fromJson(
            Map<String, dynamic>.from(item),
          ),
        ),
      );
    } catch (e) {
      if (_isCurrentSession(version) &&
          request == _dashboardRequest) {
        errorMessage.value = cleanError(e);
      }
    } finally {
      if (_isCurrentSession(version) &&
          request == _dashboardRequest) {
        isLoading.value = false;
      }
    }
  }

  int get totalBookings =>
      bookingsByStatus.values.fold<int>(
        0,
        (sum, count) => sum + count,
      );

  Future<void> fetchVendorEquipment() async {
    if (!auth.isVendor || isClosed) return;

    final request = ++_equipmentRequest;
    final version = auth.sessionVersion;

    isEquipmentLoading.value = true;
    equipmentError.value = '';

    try {
      final items = <Equipment>[];

      int page = 1;
      int totalPages = 1;

      do {
        final response = await auth.authorizedRequest(
          (token) => http.get(
            Uri.parse(ApiConstants.vendorEquipment).replace(
              queryParameters: {
                'page': page.toString(),
                'limit': '100',
                'archived': 'false',
              },
            ),
            headers: headers(token),
          ).timeout(const Duration(seconds: 15)),
        );

        if (!_isCurrentSession(version) ||
            request != _equipmentRequest) {
          return;
        }

        if (response.statusCode != 200) {
          throw Exception(getApiError(response));
        }

        final json = jsonDecode(response.body);

        items.addAll(
          (json['data'] as List).map(
            (item) => Equipment.fromJson(
              Map<String, dynamic>.from(item),
            ),
          ),
        );

        totalPages = json['meta']['totalPages'] as int;
        page++;
      } while (page <= totalPages);

      vendorEquipment.assignAll(items);
    } catch (e) {
      if (_isCurrentSession(version) &&
          request == _equipmentRequest) {
        equipmentError.value = cleanError(e);
      }
    } finally {
      if (_isCurrentSession(version) &&
          request == _equipmentRequest) {
        isEquipmentLoading.value = false;
      }
    }
  }

  Equipment? findEquipment(String id) {
    return vendorEquipment.firstWhereOrNull(
      (item) => item.id == id,
    );
  }

  void updateEquipmentList(Equipment item) {
    final index = vendorEquipment.indexWhere(
      (equipment) => equipment.id == item.id,
    );

    if (index == -1) {
      vendorEquipment.insert(0, item);
    } else {
      vendorEquipment[index] = item;
    }
  }

  Future<Equipment> fetchEquipmentDetails(String id) async {
    final version = auth.sessionVersion;

    final response = await auth.authorizedRequest(
      (token) => http.get(
        Uri.parse(ApiConstants.vendorEquipmentDetails(id)),
        headers: headers(token),
      ).timeout(const Duration(seconds: 15)),
    );

    if (!_isCurrentSession(version)) {
      throw Exception('Your session has changed.');
    }

    if (response.statusCode != 200) {
      throw Exception(getApiError(response));
    }

    final item = Equipment.fromJson(
      Map<String, dynamic>.from(
        jsonDecode(response.body)['data'],
      ),
    );

    updateEquipmentList(item);

    return item;
  }

  Future<Equipment> saveEquipment({
    String? id,
    required Map<String, dynamic> data,
  }) async {
    final version = auth.sessionVersion;
    final body = jsonEncode(data);

    final response = await auth.authorizedRequest(
      (token) {
        if (id == null) {
          return http.post(
            Uri.parse(ApiConstants.vendorEquipment),
            headers: headers(token),
            body: body,
          ).timeout(const Duration(seconds: 15));
        }

        return http.patch(
          Uri.parse(ApiConstants.vendorEquipmentDetails(id)),
          headers: headers(token),
          body: body,
        ).timeout(const Duration(seconds: 15));
      },
    );

    if (!_isCurrentSession(version)) {
      throw Exception('Your session has changed.');
    }

    final expectedStatus = id == null ? 201 : 200;

    if (response.statusCode != expectedStatus) {
      throw Exception(getApiError(response));
    }

    final item = Equipment.fromJson(
      Map<String, dynamic>.from(
        jsonDecode(response.body)['data'],
      ),
    );

    updateEquipmentList(item);

    await refreshAfterEquipmentChange();

    return item;
  }

  Future<void> toggleAvailability(
    Equipment item,
    bool available,
  ) async {
    if (busyEquipment.contains(item.id)) return;

    final version = auth.sessionVersion;

    busyEquipment.add(item.id);

    try {
      await saveEquipment(
        id: item.id,
        data: {'available': available},
      );

      if (_isCurrentSession(version)) {
        Get.snackbar(
          'Equipment updated',
          available
              ? 'Equipment is now available.'
              : 'Equipment is now unavailable.',
        );
      }
    } catch (e) {
      if (_isCurrentSession(version)) {
        Get.snackbar('Unable to update', cleanError(e));
      }
    } finally {
      if (_isCurrentSession(version)) {
        busyEquipment.remove(item.id);
      }
    }
  }

  Future<void> refreshAfterEquipmentChange() async {
    final version = auth.sessionVersion;

    await fetchVendorEquipment();

    if (!_isCurrentSession(version)) return;

    await fetchDashboard();

    if (!_isCurrentSession(version)) return;

    if (Get.isRegistered<HomeController>()) {
      await Get.find<HomeController>().fetchEquipment();
    }
  }

  Future<void> fetchVendorBookings() async {
    if (!auth.isVendor || isClosed) return;

    final version = auth.sessionVersion;
    final request = ++_bookingRequest;

    isBookingsLoading.value = true;
    bookingError.value = '';

    try {
      final items = <Booking>[];

      int page = 1;
      int totalPages = 1;

      do {
        final response = await auth.authorizedRequest(
          (token) => http.get(
            Uri.parse(ApiConstants.vendorBookings).replace(
              queryParameters: {
                'page': page.toString(),
                'limit': '100',
              },
            ),
            headers: headers(token),
          ).timeout(const Duration(seconds: 15)),
        );

        if (!_isCurrentSession(version) ||
            request != _bookingRequest) {
          return;
        }

        if (response.statusCode != 200) {
          throw Exception(getApiError(response));
        }

        final json = jsonDecode(response.body);

        items.addAll(
          (json['data'] as List).map(
            (item) => Booking.fromJson(
              Map<String, dynamic>.from(item),
            ),
          ),
        );

        totalPages = json['meta']['totalPages'] as int;
        page++;
      } while (page <= totalPages);

      vendorBookings.assignAll(items);
    } catch (e) {
      if (_isCurrentSession(version) &&
          request == _bookingRequest) {
        bookingError.value = cleanError(e);
      }
    } finally {
      if (_isCurrentSession(version) &&
          request == _bookingRequest) {
        isBookingsLoading.value = false;
      }
    }
  }

  Booking? findBooking(String id) {
    return vendorBookings.firstWhereOrNull(
      (booking) => booking.id == id,
    );
  }

  void updateBookingList(Booking booking) {
    final index = vendorBookings.indexWhere(
      (item) => item.id == booking.id,
    );

    if (index == -1) {
      vendorBookings.insert(0, booking);
    } else {
      vendorBookings[index] = booking;
    }
  }

  Future<Booking> fetchBookingDetails(String id) async {
    final version = auth.sessionVersion;

    final response = await auth.authorizedRequest(
      (token) => http.get(
        Uri.parse(ApiConstants.vendorBookingDetails(id)),
        headers: headers(token),
      ).timeout(const Duration(seconds: 15)),
    );

    if (!_isCurrentSession(version)) {
      throw Exception('Your session has changed.');
    }

    if (response.statusCode != 200) {
      throw Exception(getApiError(response));
    }

    final booking = Booking.fromJson(
      Map<String, dynamic>.from(
        jsonDecode(response.body)['data'],
      ),
    );

    updateBookingList(booking);

    return booking;
  }

  List<Booking> get requests {
    return vendorBookings.where(
      (booking) =>
          requestFilter.value == 'All' ||
          booking.status == requestFilter.value,
    ).toList();
  }

  List<Booking> get rentals {
    final query = search.value.trim().toLowerCase();

    return vendorBookings.where(
      (booking) =>
          (rentalFilter.value == 'All' ||
              booking.status == rentalFilter.value) &&
          '${booking.equipment.name} ${booking.customerEmail}'
              .toLowerCase()
              .contains(query),
    ).toList();
  }

  Future<Booking> updateBooking(
    String id,
    String status,
  ) async {
    if (!auth.isVendor || isClosed) {
      throw Exception('Please sign in as a vendor.');
    }

    if (busyBookings.contains(id)) {
      throw Exception('Booking update already in progress.');
    }

    final version = auth.sessionVersion;

    busyBookings.add(id);

    try {
      final response = await auth.authorizedRequest(
        (token) => http.patch(
          Uri.parse(ApiConstants.updateBookingStatus(id)),
          headers: headers(token),
          body: jsonEncode({'status': status}),
        ).timeout(const Duration(seconds: 15)),
      );

      if (!_isCurrentSession(version)) {
        throw Exception('Your session has changed.');
      }

      if (response.statusCode != 200) {
        throw Exception(getApiError(response));
      }

      final booking = Booking.fromJson(
        Map<String, dynamic>.from(
          jsonDecode(response.body)['data'],
        ),
      );

      updateBookingList(booking);

      await fetchVendorBookings();

      if (!_isCurrentSession(version)) {
        throw Exception('Your session has changed.');
      }

      await fetchDashboard();

      if (!_isCurrentSession(version)) {
        throw Exception('Your session has changed.');
      }

      return findBooking(id) ?? booking;
    } finally {
      if (_isCurrentSession(version)) {
        busyBookings.remove(id);
      }
    }
  }
}
