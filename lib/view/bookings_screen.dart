import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants/app_colors.dart';
import '../controllers/bookings_list_controller.dart';
import '../model/booking_model.dart';

class BookingsScreen extends StatelessWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(BookingsListController());
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        foregroundColor: AppColors.lightSurface,
        title: const Text('My Bookings'),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(52),
          child: SizedBox(
            height: 52,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              itemCount: BookingsListController.filters.length,
              itemBuilder: (context, index) {
                final filter = BookingsListController.filters[index];
                return Padding(
                  padding: const EdgeInsets.only(right: 6, bottom: 6),
                  child: Obx(
                    () => TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor:
                            controller.selectedFilter.value == filter
                            ? AppColors.orange
                            : const Color(0xFF263C60),
                      ),
                      onPressed: () => controller.selectedFilter.value = filter,
                      child: Text(filter),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
      body: Obx(() {
        final bookings = controller.visibleBookings;
        if (bookings.isEmpty) {
          return const Center(child: Text('No bookings found'));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: bookings.length,
          itemBuilder: (context, index) => _BookingCard(
            key: ValueKey(bookings[index].id),
            booking: bookings[index],
          ),
        );
      }),
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({super.key, required this.booking});
  final Booking booking;

  String _date(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String get dates => '${_date(booking.startDate)} – ${_date(booking.endDate)}';
  String get amount =>
      'Rs. ${booking.totalAmount.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (match) => '${match[1]},')}';

  @override
  Widget build(BuildContext context) {
    final pending = booking.status == 'Pending';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset(
                  'assets/images/${booking.equipment.photo}.png',
                  width: 96,
                  height: 96,
                  fit: BoxFit.cover,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            booking.equipment.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: pending
                                  ? Colors.amber.shade100
                                  : Colors.green.shade100,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              booking.status,
                              style: const TextStyle(color: AppColors.navy),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(dates),
                      const SizedBox(height: 8),
                      Text(
                        amount,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Column(
              spacing: 8,
              children: [
                OutlinedButton(
                  onPressed: () => Get.snackbar(
                    'BuildRent',
                    pending
                        ? 'Cancellation coming soon'
                        : 'Tracking coming soon',
                  ),
                  child: Text(pending ? 'Cancel' : 'Track'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.navy,
                    foregroundColor: AppColors.lightSurface,
                  ),
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text(booking.equipment.name),
                      content: Text('$dates\n${booking.status}\n$amount'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Close'),
                        ),
                      ],
                    ),
                  ),
                  child: const Text('View Details'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
