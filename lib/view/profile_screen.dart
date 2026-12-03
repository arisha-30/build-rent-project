import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants/app_colors.dart';
import '../controllers/auth_controller.dart';
import '../controllers/rental_store.dart';
import '../model/equipment_model.dart';
import 'bookings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('My Profile'),
      actions: [
        IconButton(
          tooltip: 'Change theme',
          onPressed: () => Get.changeThemeMode(
            Get.isDarkMode ? ThemeMode.light : ThemeMode.dark,
          ),
          icon: const Icon(Icons.brightness_6_outlined),
        ),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const CircleAvatar(radius: 32, child: Text('S')),
        const SizedBox(height: 12),
        Text(
          AuthController.instance.currentAccount.value?.name ?? 'Customer',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        Text(
          AuthController.instance.currentAccount.value?.email ?? '',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        Obx(() {
          final bookings = RentalStore.instance.customerBookings;
          final total = bookings
              .where(
                (b) => ['Confirmed', 'Active', 'Completed'].contains(b.status),
              )
              .fold(0, (sum, b) => sum + b.totalAmount);
          return Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.navy,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              '${bookings.length} Bookings\n${Equipment.money(total)} in approved rentals',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.lightSurface,
                fontSize: 18,
                height: 1.8,
              ),
            ),
          );
        }),
        const SizedBox(height: 16),
        ListTile(
          leading: const Icon(Icons.calendar_month),
          title: const Text('My Bookings'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Get.to(() => const BookingsScreen()),
        ),
        const SizedBox(height: 24),
        OutlinedButton(
          onPressed: AuthController.instance.logout,
          child: const Text('Logout'),
        ),
      ],
    ),
  );
}
