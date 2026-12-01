import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants/app_colors.dart';
import '../controllers/home_controller.dart';
import '../widgets/equipment_card.dart';

class AllEquipmentScreen extends StatelessWidget {
  AllEquipmentScreen({super.key});
  final controller = Get.find<HomeController>();

  @override
  Widget build(BuildContext context) {
    final items = controller.equipment;

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        title: const Text('All Equipment'),
        backgroundColor: AppColors.navy,
        foregroundColor: AppColors.lightSurface,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: items.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search equipment',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
              ),
            );
          }
          final item = items[index - 1];
          return EquipmentCard(
            key: ValueKey(item.photo),
            item: item,
            controller: controller,
          );
        },
      ),
    );
  }
}
