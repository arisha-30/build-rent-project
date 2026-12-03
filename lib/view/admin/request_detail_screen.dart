import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../constants/app_colors.dart';
import '../../controllers/admin_controller.dart';
import '../../controllers/rental_store.dart';
import '../../model/equipment_model.dart';
import 'admin_widgets.dart';
import 'rentals_screen.dart';

class RequestDetailScreen extends StatelessWidget {
  const RequestDetailScreen({super.key, required this.bookingId});
  final String bookingId;
  void _change(String status) {
    final error = Get.find<AdminController>().updateBooking(bookingId, status);
    if (error != null) {
      Get.snackbar('Unable to update booking', error);
      return;
    }
    if (status == 'Confirmed' || status == 'Rejected') {
      Get.off(
        () => BookingResultScreen(
          bookingId: bookingId,
          approved: status == 'Confirmed',
        ),
      );
    } else {
      Get.snackbar('Booking updated', 'Rental is now ${status.toLowerCase()}.');
    }
  }

  @override
  Widget build(BuildContext context) => Obx(() {
    final b = RentalStore.instance.bookings.firstWhere(
      (b) => b.id == bookingId,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Booking Request')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Image.asset(
              b.equipment.image,
              height: 220,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            b.equipment.name,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '${b.equipment.price} / day',
                style: const TextStyle(
                  color: AppColors.orange,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              StatusBadge(b.status),
            ],
          ),
          const SizedBox(height: 20),
          AdminPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Requested by',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(b.customerEmail),
              ],
            ),
          ),
          AdminPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Booking Dates',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text('${rentalDate(b.startDate)} – ${rentalDate(b.endDate)}'),
                const SizedBox(height: 12),
                Text('Location: ${b.equipment.location}'),
                const SizedBox(height: 12),
                const Text('Total rental amount'),
                Text(
                  Equipment.money(b.totalAmount),
                  style: const TextStyle(
                    color: AppColors.orange,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          AdminPanel(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.timeline),
              title: Text(b.status),
              subtitle: Text(switch (b.status) {
                'Pending' => 'Waiting for owner approval.',
                'Confirmed' => 'Approved. Ready for rental handover.',
                'Active' => 'Equipment is with the customer.',
                'Completed' => 'Equipment returned. Rental completed.',
                'Rejected' => 'The owner declined this request.',
                _ => 'The customer cancelled this booking.',
              }),
            ),
          ),
          if (b.status == 'Pending') ...[
            ElevatedButton(
              onPressed: () => _change('Confirmed'),
              child: const Text('Approve Request'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () async {
                final confirmed = await Get.dialog<bool>(
                  AlertDialog(
                    title: const Text('Reject this request?'),
                    content: const Text(
                      'The customer will see this booking as rejected.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Get.back(result: false),
                        child: const Text('Keep Request'),
                      ),
                      TextButton(
                        onPressed: () => Get.back(result: true),
                        child: const Text('Reject'),
                      ),
                    ],
                  ),
                );
                if (confirmed == true) _change('Rejected');
              },
              child: const Text('Reject Request'),
            ),
          ],
          if (b.status == 'Confirmed')
            ElevatedButton(
              onPressed: () => _change('Active'),
              child: const Text('Start Rental'),
            ),
          if (b.status == 'Active')
            ElevatedButton(
              onPressed: () => _change('Completed'),
              child: const Text('Mark Returned / Complete'),
            ),
        ],
      ),
    );
  });
}

class BookingResultScreen extends StatelessWidget {
  const BookingResultScreen({
    super.key,
    required this.bookingId,
    required this.approved,
  });
  final String bookingId;
  final bool approved;
  @override
  Widget build(BuildContext context) {
    final b = RentalStore.instance.bookings.firstWhere(
      (b) => b.id == bookingId,
    );
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 24),
          Icon(
            approved ? Icons.check_circle : Icons.cancel,
            color: approved ? AppColors.success : AppColors.error,
            size: 84,
          ),
          const SizedBox(height: 20),
          Text(
            approved ? 'Booking Approved!' : 'Request Rejected',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),
          const Text(
            'The customer’s booking status has been updated.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(
              b.equipment.image,
              height: 200,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 16),
          AdminPanel(
            child: Column(
              children: [
                Text(
                  b.equipment.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Text('${rentalDate(b.startDate)} – ${rentalDate(b.endDate)}'),
                const SizedBox(height: 12),
                Text(Equipment.money(b.totalAmount)),
                const SizedBox(height: 12),
                StatusBadge(b.status),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Get.find<AdminController>().tab.value = 0;
              Get.until((r) => r.isFirst);
            },
            child: const Text('Back to Dashboard'),
          ),
          if (approved) ...[
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => Get.off(() => const RentalsScreen()),
              child: const Text('View My Rentals'),
            ),
          ],
        ],
      ),
    );
  }
}
