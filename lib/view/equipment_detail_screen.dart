import '../model/equipment_model.dart';
import '../controllers/rental_store.dart';

import 'package:build_rent_proj/controllers/equipment_detail_controller.dart';
import 'package:build_rent_proj/view/booking_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/app_theme.dart';

class EquipmentDetailScreen extends StatelessWidget {
  EquipmentDetailScreen({super.key, required this.selectedItem});

  final Equipment selectedItem;

  final controller = Get.put(EquipmentDetailController());

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final selectedItem =
          RentalStore.instance.findEquipment(this.selectedItem.id) ??
          this.selectedItem;
      return Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    Image.asset(
                      selectedItem.image,
                      height: 230,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                    Positioned(
                      top: 12,
                      left: 12,
                      child: IconButton(
                        onPressed: Get.back,
                        icon: const Icon(Icons.arrow_back),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.lightSurface,
                          foregroundColor: AppColors.navy,
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        selectedItem.name,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          Icon(Icons.star, color: AppColors.pending, size: 18),
                          SizedBox(width: 5),
                          Text(
                            selectedItem.rating.isEmpty
                                ? 'No reviews yet'
                                : selectedItem.rating,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Text(
                            selectedItem.price,
                            style: TextStyle(
                              color: AppColors.orange,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(' / day'),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Spacer(),
                          Text(
                            selectedItem.available
                                ? 'Available'
                                : 'Unavailable',
                            style: TextStyle(
                              color: AppColors.success,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Description',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(selectedItem.description),
                      const SizedBox(height: 20),

                      const SizedBox(height: 22),
                      ElevatedButton(
                        onPressed: !selectedItem.available
                            ? null
                            : () => Get.to(
                                () => BookingScreen(selectedItem: selectedItem),
                              ),
                        child: const Text('Book Now'),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}
