import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../constants/app_colors.dart';
import '../../controllers/rental_store.dart';
import 'admin_widgets.dart';
import 'equipment_form_screen.dart';
import 'owner_equipment_detail_screen.dart';

class OwnerEquipmentScreen extends StatelessWidget {
  const OwnerEquipmentScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final store = RentalStore.instance;
    return Obx(
      () => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ...store.vendorEquipment.map(
            (e) => AdminPanel(
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(
                        e.image,
                        width: 64,
                        height: 64,
                        fit: BoxFit.cover,
                      ),
                    ),
                    title: Text(
                      e.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text('${e.price} / day\n${e.category}'),
                    isThreeLine: true,
                    onTap: () => Get.to(
                      () => OwnerEquipmentDetailScreen(equipmentId: e.id),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: StatusBadge(
                          e.available ? 'Available' : 'Unavailable',
                        ),
                      ),
                      Switch(
                        value: e.available,
                        activeThumbColor: AppColors.orange,
                        onChanged: (v) =>
                            store.saveEquipment(e.copyWith(available: v)),
                      ),
                      IconButton(
                        tooltip: 'Edit equipment',
                        onPressed: () =>
                            Get.to(() => EquipmentFormScreen(item: e)),
                        icon: const Icon(Icons.edit_outlined),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (store.vendorEquipment.isEmpty)
            const AdminPanel(
              child: Text(
                'Add your first equipment to start accepting requests.',
              ),
            ),
          ElevatedButton.icon(
            onPressed: () => Get.to(() => const EquipmentFormScreen()),
            icon: const Icon(Icons.add),
            label: const Text('Add New Equipment'),
          ),
        ],
      ),
    );
  }
}
