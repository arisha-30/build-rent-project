import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../constants/app_colors.dart';
import '../../controllers/rental_store.dart';
import 'admin_widgets.dart';
import 'equipment_form_screen.dart';
import 'availability_screen.dart';

class OwnerEquipmentDetailScreen extends StatelessWidget {
  const OwnerEquipmentDetailScreen({super.key, required this.equipmentId});
  final String equipmentId;
  @override
  Widget build(BuildContext context) => Obx(() {
    final e = RentalStore.instance.findEquipment(equipmentId)!;
    return Scaffold(
      appBar: AppBar(title: const Text('Equipment Details')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Image.asset(e.image, height: 240, fit: BoxFit.cover),
          ),
          const SizedBox(height: 20),
          Text(e.name, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text('${e.category} • ${e.location}'),
          const SizedBox(height: 16),
          AdminPanel(
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Available for booking'),
                  value: e.available,
                  onChanged: (v) => RentalStore.instance.saveEquipment(
                    e.copyWith(available: v),
                  ),
                ),
                const Divider(),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${e.price} / day',
                        style: const TextStyle(
                          color: AppColors.orange,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () =>
                          Get.to(() => EquipmentFormScreen(item: e)),
                      child: const Text('Edit'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Text(
            'Description',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(e.description),
          const SizedBox(height: 16),
          AdminPanel(
            child: Text('Condition: ${e.condition}\nLocation: ${e.location}'),
          ),
          ElevatedButton.icon(
            onPressed: () =>
                Get.to(() => AvailabilityScreen(equipmentId: equipmentId)),
            icon: const Icon(Icons.calendar_month),
            label: const Text('Manage Availability'),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => Get.to(() => EquipmentFormScreen(item: e)),
            child: const Text('Edit Equipment'),
          ),
        ],
      ),
    );
  });
}
