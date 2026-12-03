import 'auth_controller.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants/images.dart';
import '../model/equipment_model.dart';
import 'rental_store.dart';

class EquipmentFormController extends GetxController {
  EquipmentFormController(this.original) {
    name.text = original?.name ?? '';
    price.text = original?.pricePerDay.toString() ?? '';
    description.text = original?.description ?? '';
    location.text = original?.location ?? 'Karachi';
    category.value = original?.category ?? categories.first;
    photo.value = original?.photo ?? Images.equipment.keys.first;
    condition.value = original?.condition ?? 'Good';
    available.value = original?.available ?? true;
  }
  static const categories = [
    'Excavators',
    'Drills',
    'Concrete Mixers',
    'Scaffolding',
    'Welding Machines',
    'Safety Gear',
    'Cranes',
  ];
  final Equipment? original;
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController(),
      price = TextEditingController(),
      description = TextEditingController(),
      location = TextEditingController();
  final category = 'Excavators'.obs,
      photo = 'excavator'.obs,
      condition = 'Good'.obs;
  final available = true.obs;
  final saving = false.obs;
  Future<void> save() async {
    if (saving.value || !formKey.currentState!.validate()) return;
    saving.value = true;
    final store = RentalStore.instance;
    store.saveEquipment(
      Equipment(
        name.text.trim(),
        photo.value,
        int.parse(price.text),
        original?.rating ?? '',
        equipmentId:
            original?.id ??
            'equipment-${DateTime.now().microsecondsSinceEpoch}',
        vendorId:
            original?.vendorId ??
            AuthController.instance.currentAccount.value!.id,
        category: category.value,
        description: description.text.trim(),
        location: location.text.trim(),
        condition: condition.value,
        available: available.value,
      ),
    );
    await store.persist();
    saving.value = false;
    Get.back();
    Get.snackbar(
      'Equipment saved',
      store.saveError.value.isEmpty
          ? 'Your catalogue is updated for customers.'
          : store.saveError.value,
    );
  }

  @override
  void onClose() {
    name.dispose();
    price.dispose();
    description.dispose();
    location.dispose();
    super.onClose();
  }
}
