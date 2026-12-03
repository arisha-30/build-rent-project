import 'auth_controller.dart';

import 'dart:convert';

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../model/equipment_model.dart';
import '../model/booking_model.dart';

class RentalStore extends GetxService {
  static RentalStore get instance => Get.isRegistered<RentalStore>()
      ? Get.find<RentalStore>()
      : Get.put(RentalStore(), permanent: true);
  SharedPreferences? _preferences;
  Future<void> _writes = Future.value();
  final saveError = ''.obs;
  final equipment = <Equipment>[
    const Equipment('380 Excavator', 'excavator', 15000, '2.5'),
    const Equipment('Hitachi Excavator', 'hitachi', 14000, '3.1'),
    const Equipment('Komatsu PC210', 'komatsu', 16000, '2.5'),
    const Equipment(
      'Concrete Mixer',
      'mixer',
      3000,
      '',
      category: 'Concrete Mixers',
    ),
  ].obs;
  final bookings = <Booking>[].obs;
  List<Equipment> get vendorEquipment => equipment
      .where(
        (e) =>
            e.vendorId ==
            (AuthController.instance.currentAccount.value?.id ?? 'demo-vendor'),
      )
      .toList();
  List<Booking> get vendorBookings => bookings
      .where(
        (b) =>
            b.vendorId ==
            (AuthController.instance.currentAccount.value?.id ?? 'demo-vendor'),
      )
      .toList();
  List<Booking> get customerBookings => bookings
      .where(
        (b) =>
            b.customerId ==
            (AuthController.instance.currentAccount.value?.id ??
                'demo-customer'),
      )
      .toList();
  bool _canManage(String vendorId) {
    final auth = AuthController.instance;
    return auth.currentAccount.value == null ||
        (auth.isVendor && auth.currentAccount.value!.id == vendorId);
  }

  final blocks = <String, List<String>>{}.obs;
  static DateTime day(DateTime d) => DateTime(d.year, d.month, d.day);
  static String dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> initialize() async {
    try {
      _preferences = await SharedPreferences.getInstance();
      final raw = _preferences!.getString('build_rent_v1');
      if (raw != null) {
        final j = jsonDecode(raw) as Map<String, dynamic>;
        final loadedEquipment = (j['equipment'] as List)
            .map((e) => Equipment.fromJson(e))
            .toList();
        final loadedBookings = (j['bookings'] as List)
            .map((e) => Booking.fromJson(e))
            .toList();
        final loadedBlocks = (j['blocks'] as Map<String, dynamic>).map(
          (k, v) => MapEntry(k, List<String>.from(v)),
        );
        equipment.assignAll(loadedEquipment);
        bookings.assignAll(loadedBookings);
        blocks.assignAll(loadedBlocks);
      }
    } catch (_) {
      saveError.value = 'Saved data could not be loaded. Please restart before making changes.';
    }
  }

  Future<void> persist() {
    if (_preferences == null) return Future.value();
    final snapshot = jsonEncode({
      'equipment': equipment.map((e) => e.toJson()).toList(),
      'bookings': bookings.map((e) => e.toJson()).toList(),
      'blocks': blocks,
    });
    _writes = _writes.then((_) async {
      try {
        if (!await _preferences!.setString('build_rent_v1', snapshot)) {
          throw StateError('Save failed');
        }
        saveError.value = '';
      } catch (_) {
        saveError.value =
            'Changes are in memory but could not be saved. Please retry.';
      }
    });
    return _writes;
  }

  Equipment? findEquipment(String id) =>
      equipment.firstWhereOrNull((e) => e.id == id);
  void saveEquipment(Equipment item) {
    if (!_canManage(item.vendorId) ||
        (findEquipment(item.id) != null &&
            !_canManage(findEquipment(item.id)!.vendorId))) {
      throw StateError('You can only edit your own equipment.');
    }
    if (item.pricePerDay <= 0 || item.name.trim().isEmpty) {
      throw ArgumentError('Name and positive price required');
    }
    final index = equipment.indexWhere((e) => e.id == item.id);
    if (index < 0) {
      equipment.add(item);
    } else {
      equipment[index] = item;
    }
    persist();
  }

  String? unavailableReason(
    String id,
    DateTime start,
    DateTime end, {
    String? excluding,
  }) {
    final item = findEquipment(id);
    if (item == null || !item.available) {
      return 'This equipment is currently unavailable.';
    }
    if (day(start).isBefore(day(DateTime.now())) ||
        day(end).isBefore(day(start))) {
      return 'Choose a valid date range starting today or later.';
    }
    for (
      var d = day(start);
      !d.isAfter(day(end));
      d = DateTime(d.year, d.month, d.day + 1)
    ) {
      if ((blocks[id] ?? []).contains(dateKey(d))) {
        return 'The owner has blocked one or more selected dates.';
      }
    }
    for (final b in bookings) {
      if (b.id != excluding &&
          b.equipment.id == id &&
          ['Confirmed', 'Active'].contains(b.status) &&
          !day(end).isBefore(day(b.startDate)) &&
          !day(start).isAfter(day(b.endDate))) {
        return 'This equipment already has a rental on these dates.';
      }
    }
    return null;
  }

  String? request(Equipment item, DateTime start, DateTime end) {
    final account = AuthController.instance.currentAccount.value;
    if (AuthController.instance.isVendor)
      return 'Sign in as a customer to book equipment.';
    final error = unavailableReason(item.id, start, end);
    if (error != null) return error;
    final current = findEquipment(item.id)!;
    if (current.pricePerDay != item.pricePerDay) {
      return 'The price changed. Reopen the equipment to see the latest rate.';
    }
    if (bookings.any(
      (b) =>
          b.equipment.id == item.id &&
          b.status == 'Pending' &&
          b.customerId == (account?.id ?? 'demo-customer') &&
          day(b.startDate) == day(start) &&
          day(b.endDate) == day(end),
    )) {
      return 'You already requested this equipment for these dates.';
    }
    final days =
        DateTime.utc(
          end.year,
          end.month,
          end.day,
        ).difference(DateTime.utc(start.year, start.month, start.day)).inDays +
        1;
    bookings.insert(
      0,
      Booking(
        id: 'booking-${DateTime.now().microsecondsSinceEpoch}',
        equipment: current,
        startDate: day(start),
        endDate: day(end),
        status: 'Pending',
        customerId: account?.id ?? 'demo-customer',
        customerEmail: account?.email ?? 'user@gmail.com',
        totalAmount: days * current.pricePerDay,
      ),
    );
    persist();
    return null;
  }

  String? changeStatus(String id, String status, {required bool admin}) {
    final index = bookings.indexWhere((b) => b.id == id);
    if (index < 0) return 'Booking not found.';
    final b = bookings[index];
    final account = AuthController.instance.currentAccount.value;
    if (account != null &&
        (admin
            ? !_canManage(b.vendorId)
            : (AuthController.instance.isVendor ||
                  b.customerId != account.id))) {
      return 'This booking belongs to another account.';
    }
    final allowed = admin
        ? {
            'Pending': ['Confirmed', 'Rejected'],
            'Confirmed': ['Active'],
            'Active': ['Completed'],
          }
        : {
            'Pending': ['Cancelled'],
            'Confirmed': ['Cancelled'],
          };
    if (!(allowed[b.status] ?? []).contains(status)) {
      return 'This booking can no longer be changed that way.';
    }
    if (status == 'Confirmed') {
      final error = unavailableReason(
        b.equipment.id,
        b.startDate,
        b.endDate,
        excluding: id,
      );
      if (error != null) return error;
    }
    bookings[index] = b.withStatus(status);
    persist();
    return null;
  }

  String? blockDates(String id, DateTime start, DateTime end) {
    if (!_canManage(findEquipment(id)?.vendorId ?? ''))
      return 'You can only manage your own equipment.';
    if (day(start).isBefore(day(DateTime.now())) || end.isBefore(start)) {
      return 'Choose future dates.';
    }
    if (bookings.any(
      (b) =>
          b.equipment.id == id &&
          ['Confirmed', 'Active'].contains(b.status) &&
          !end.isBefore(b.startDate) &&
          !start.isAfter(b.endDate),
    )) {
      return 'These dates overlap an approved rental.';
    }
    final dates = {...?blocks[id]};
    for (
      var d = day(start);
      !d.isAfter(day(end));
      d = DateTime(d.year, d.month, d.day + 1)
    ) {
      dates.add(dateKey(d));
    }
    blocks[id] = dates.toList()..sort();
    persist();
    return null;
  }

  void unblock(String id, String date) {
    if (!_canManage(findEquipment(id)?.vendorId ?? '')) return;
    blocks[id] = [...?blocks[id]]..remove(date);
    persist();
  }
}
