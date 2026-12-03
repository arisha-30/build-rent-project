import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/admin_controller.dart';
import 'admin_widgets.dart';

class RentalsScreen extends StatefulWidget {
  const RentalsScreen({super.key, this.history = false});
  final bool history;
  @override
  State<RentalsScreen> createState() => _RentalsScreenState();
}

class _RentalsScreenState extends State<RentalsScreen> {
  final c = Get.find<AdminController>();
  @override
  void initState() {
    super.initState();
    c.rentalFilter.value = 'All';
    c.search.value = '';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.history ? 'Rental History' : 'My Rentals'),
    ),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            onChanged: (v) => c.search.value = v,
            decoration: const InputDecoration(
              hintText: 'Search equipment or customer',
              prefixIcon: Icon(Icons.search),
            ),
          ),
        ),
        Expanded(
          child: Obx(() {
            final items = c.rentals
                .where(
                  (b) =>
                      widget.history ||
                      ['Confirmed', 'Active'].contains(b.status),
                )
                .toList();
            return ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                FilterChips(
                  items: widget.history
                      ? const [
                          'All',
                          'Pending',
                          'Confirmed',
                          'Active',
                          'Completed',
                          'Rejected',
                          'Cancelled',
                        ]
                      : const ['All', 'Confirmed', 'Active'],
                  selected: c.rentalFilter.value,
                  onSelected: (v) => c.rentalFilter.value = v,
                ),
                if (items.isEmpty)
                  const AdminPanel(child: Text('No rentals found.')),
                ...items.map(AdminBookingCard.new),
              ],
            );
          }),
        ),
      ],
    ),
  );
}
