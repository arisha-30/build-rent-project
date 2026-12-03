import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../constants/app_colors.dart';
import '../../controllers/admin_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/rental_store.dart';
import 'admin_widgets.dart';
import 'equipment_form_screen.dart';
import 'owner_equipment_screen.dart';
import 'rentals_screen.dart';

class AdminShell extends StatelessWidget {
  const AdminShell({super.key});
  @override
  Widget build(BuildContext context) {
    final c = Get.put(AdminController());
    return Obx(
      () => Scaffold(
        appBar: AppBar(
          title: Text(
            [
              'Vendor Dashboard',
              'My Equipment',
              'Booking Requests',
              'Vendor Profile',
            ][c.tab.value],
          ),
          actions: [
            IconButton(
              tooltip: 'Change theme',
              icon: const Icon(Icons.brightness_6_outlined),
              onPressed: () => Get.changeThemeMode(
                Get.isDarkMode ? ThemeMode.light : ThemeMode.dark,
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            Obx(
              () => c.store.saveError.value.isEmpty
                  ? const SizedBox.shrink()
                  : MaterialBanner(
                      content: Text(c.store.saveError.value),
                      actions: [
                        TextButton(
                          onPressed: c.store.persist,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
            ),
            Expanded(
              child: [
                const AdminDashboard(),
                const OwnerEquipmentScreen(),
                const BookingRequestsScreen(),
                const OwnerProfileScreen(),
              ][c.tab.value],
            ),
          ],
        ),
        bottomNavigationBar: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          currentIndex: c.tab.value,
          selectedItemColor: AppColors.orange,
          onTap: (i) => c.tab.value = i,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.construction),
              label: 'Equipment',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.assignment_outlined),
              label: 'Requests',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});
  @override
  Widget build(BuildContext context) {
    final c = Get.find<AdminController>();
    return Obx(() {
      final pending = c.store.vendorBookings
          .where((b) => b.status == 'Pending')
          .toList();
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: AppColors.navy,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello, ${AuthController.instance.currentAccount.value?.name ?? 'Vendor'}',
                  style: TextStyle(
                    color: AppColors.lightSurface,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Manage your equipment and rentals',
                  style: TextStyle(color: AppColors.darkMuted),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _stat(
                        '${c.store.vendorEquipment.length}',
                        'Equipment',
                      ),
                    ),
                    Expanded(child: _stat('${pending.length}', 'Requests')),
                    Expanded(
                      child: _stat(
                        '${c.store.vendorBookings.where((b) => b.status == 'Active').length}',
                        'Active rentals',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ActionChip(
                avatar: const Icon(Icons.add, size: 18),
                label: const Text('Add Equipment'),
                onPressed: () => Get.to(() => EquipmentFormScreen()),
              ),
              ActionChip(
                avatar: const Icon(Icons.calendar_month, size: 18),
                label: const Text('My Rentals'),
                onPressed: () => Get.to(() => const RentalsScreen()),
              ),
              ActionChip(
                avatar: const Icon(Icons.history, size: 18),
                label: const Text('Rental History'),
                onPressed: () =>
                    Get.to(() => const RentalsScreen(history: true)),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Recent Requests',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
              TextButton(
                onPressed: () => c.tab.value = 2,
                child: const Text('View all'),
              ),
            ],
          ),
          if (pending.isEmpty)
            const AdminPanel(
              child: Text(
                'No pending requests. New customer bookings will appear here.',
              ),
            ),
          ...pending.take(5).map(AdminBookingCard.new),
        ],
      );
    });
  }

  Widget _stat(String value, String label) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        value,
        style: const TextStyle(
          color: AppColors.lightSurface,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
      Text(
        label,
        style: const TextStyle(color: AppColors.darkMuted, fontSize: 11),
      ),
    ],
  );
}

class BookingRequestsScreen extends StatelessWidget {
  const BookingRequestsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final c = Get.find<AdminController>();
    return Obx(
      () => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          FilterChips(
            items: const ['Pending', 'Confirmed', 'Rejected', 'All'],
            selected: c.requestFilter.value,
            onSelected: (v) => c.requestFilter.value = v,
          ),
          if (c.requests.isEmpty)
            const AdminPanel(child: Text('No booking requests found.')),
          ...c.requests.map(AdminBookingCard.new),
        ],
      ),
    );
  }
}

class OwnerProfileScreen extends StatelessWidget {
  const OwnerProfileScreen({super.key});
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      const CircleAvatar(
        radius: 36,
        backgroundColor: AppColors.navy,
        child: Text(
          'A',
          style: TextStyle(color: AppColors.lightSurface, fontSize: 28),
        ),
      ),
      const SizedBox(height: 12),
      Text(
        AuthController.instance.currentAccount.value?.name ?? 'Vendor',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
      ),
      Text(
        AuthController.instance.currentAccount.value?.email ?? '',
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 24),
      Obx(
        () => AdminPanel(
          child: Text(
            '${RentalStore.instance.vendorEquipment.length} equipment • ${RentalStore.instance.vendorBookings.length} bookings',
            textAlign: TextAlign.center,
          ),
        ),
      ),
      ListTile(
        leading: const Icon(Icons.construction),
        title: const Text('My Equipment'),
        onTap: () => Get.find<AdminController>().tab.value = 1,
      ),
      ListTile(
        leading: const Icon(Icons.calendar_month),
        title: const Text('My Rentals'),
        onTap: () => Get.to(() => const RentalsScreen()),
      ),
      ListTile(
        leading: const Icon(Icons.history),
        title: const Text('Rental History'),
        onTap: () => Get.to(() => const RentalsScreen(history: true)),
      ),
      const SizedBox(height: 24),
      OutlinedButton(
        onPressed: AuthController.instance.logout,
        child: const Text('Logout'),
      ),
    ],
  );
}
