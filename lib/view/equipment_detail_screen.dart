import '../model/equipment_model.dart';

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
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  Image.asset(
                    'assets/images/${selectedItem.photo}.png',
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
                        backgroundColor: Colors.white,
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
                        color: AppColors.navy,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Icon(Icons.star, color: Colors.amber, size: 18),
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
                          'Available',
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
                    Text(
                      '${selectedItem.name} available for construction equipment rental.',
                    ),
                    const SizedBox(height: 20),
                  
                    const SizedBox(height: 22),
                    ElevatedButton(
                      onPressed: () => Get.to(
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
  }
}
