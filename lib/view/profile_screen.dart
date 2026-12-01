import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:build_rent_proj/constants/app_colors.dart';
import 'package:build_rent_proj/controllers/profile_controller.dart';
import 'package:build_rent_proj/view/bookings_screen.dart';

class ProfileScreen extends StatelessWidget {
  ProfileScreen({super.key});

  final controller = Get.put(ProfileController());

  @override
  Widget build(BuildContext context) {
   
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            onPressed: () => controller.showMessage('Settings coming soon'),
            icon: const Icon(Icons.settings),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const CircleAvatar(radius: 28, child: Text('S')),
            const SizedBox(height: 8),
            Text(
              controller.name,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(controller.email),
            const SizedBox(height: 20),

            // Bookings and Total Spent
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.navy,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(child: _stat('${controller.bookings}', 'Bookings')),
                  Expanded(
                    child: _stat('Rs. ${controller.totalSpent}', 'Total Spent'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 15),

            ListTile(
              leading: const Icon(Icons.calendar_month),
              title: const Text('My Bookings'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => controller.showMessage('My Bookings coming soon'),
            ),
            ListTile(
              leading: const Icon(Icons.account_balance_wallet),
              title: const Text('My Wallet'),
              trailing: Text('Rs. ${controller.wallet}'),
              onTap: () => controller.showMessage('My Wallet coming soon'),
            ),
            ListTile(
              leading: const Icon(Icons.notifications_none),
              title: const Text('Notifications'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => controller.showMessage('Notifications coming soon'),
            ),
            ListTile(
              leading: const Icon(Icons.help_outline),
              title: const Text('Help & Support'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => controller.showMessage('Help coming soon'),
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('About App'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => controller.showMessage('About App coming soon'),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: OutlinedButton(
                onPressed: () => controller.showMessage('Logout coming soon'),
                child: const Text(
                  'Logout',
                  style: TextStyle(color: AppColors.orange),
                ),
              ),
            ),
         
       
         
          ],
        ),
      ),
      
    );
  }

  Widget _stat(String value, String title) {
    const style = TextStyle(color: Colors.white, fontWeight: FontWeight.bold);

    return Column(
      children: [
        Text(value, style: style, textAlign: TextAlign.center),
        Text(title, style: style, textAlign: TextAlign.center),
      ],
    );
  }
}
