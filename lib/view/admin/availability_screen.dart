import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/rental_store.dart';
import 'admin_widgets.dart';
import '../../widgets/equipment_calendar.dart';

class AvailabilityScreen extends StatelessWidget {
  const AvailabilityScreen({super.key, required this.equipmentId});
  final String equipmentId;
  @override
  Widget build(BuildContext context) {
    final store = RentalStore.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('Equipment Availability')),
      body: Obx(() {
        final e = store.findEquipment(equipmentId)!;
        final rentals = store.bookings.where(
          (b) =>
              b.equipment.id == equipmentId &&
              ['Confirmed', 'Active'].contains(b.status),
        );
        final dates = store.blocks[equipmentId] ?? <String>[];
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AdminPanel(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Image.asset(e.image, width: 64, fit: BoxFit.cover),
                title: Text(e.name),
                subtitle: Text(
                  e.available
                      ? 'Available for requests'
                      : 'Unavailable for requests',
                ),
              ),
            ),
            AdminPanel(child: EquipmentCalendar(equipmentId: equipmentId)),
            ElevatedButton.icon(
              onPressed: () async {
                final today = RentalStore.day(DateTime.now());
                final range = await showDateRangePicker(
                  context: context,
                  firstDate: today,
                  lastDate: DateTime(today.year + 5),
                  helpText: 'Select dates to block',
                );
                if (range == null) return;
                final error = store.blockDates(
                  equipmentId,
                  range.start,
                  range.end,
                );
                Get.snackbar(
                  error == null ? 'Dates blocked' : 'Unable to block dates',
                  error ??
                      'Customers cannot book this equipment on these dates.',
                );
              },
              icon: const Icon(Icons.event_busy),
              label: const Text('Block Dates'),
            ),
            const SizedBox(height: 24),
            const Text(
              'Blocked by you',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (dates.isEmpty)
              const AdminPanel(child: Text('No blocked dates.')),
            ...dates.map(
              (date) => AdminPanel(
                child: Row(
                  children: [
                    Expanded(child: Text(date)),
                    TextButton(
                      onPressed: () => store.unblock(equipmentId, date),
                      child: const Text('Unblock'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Approved rentals',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (rentals.isEmpty)
              const AdminPanel(child: Text('No approved rentals.')),
            ...rentals.map(AdminBookingCard.new),
          ],
        );
      }),
    );
  }
}
