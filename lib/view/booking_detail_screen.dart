// import 'package:build_rent_proj/controllers/booking_controller.dart';
// import 'package:build_rent_proj/model/equipment_model.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';

// import '../app/app_theme.dart';

// class BookingScreen extends StatefulWidget {
//   const BookingScreen({super.key, required this.selectedItem});
//   final Equipment selectedItem;

//   @override
//   State<BookingScreen> createState() => _BookingScreenState();
// }

// class _BookingScreenState extends State<BookingScreen> {
//   late final BookingController controller;
//   Equipment get selectedItem => widget.selectedItem;

//   @override
//   void initState() {
//     super.initState();
//     controller = BookingController(pricePerDay: selectedItem.pricePerDay);
//   }

//   @override
//   void dispose() {
//     controller.onClose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Booking')),
//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: SingleChildScrollView(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 children: [
//                   Image.asset(
//                     'assets/images/${selectedItem.photo}.png',
//                     height: 65,
//                     width: 75,
//                   ),
//                   const SizedBox(width: 12),
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         selectedItem.name,
//                         style: TextStyle(fontWeight: FontWeight.bold),
//                       ),
//                       Text(
//                         '${selectedItem.price} / day',
//                         style: TextStyle(
//                           color: AppColors.orange,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),

//               const SizedBox(height: 25),
//               const Text(
//                 'Select Dates',
//                 style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
//               ),

//               Obx(
//                 () => Column(
//                   children: [
//                     ListTile(
//                       leading: const Icon(Icons.calendar_month),
//                       title: const Text('Start Date'),
//                       subtitle: Text(
//                         controller.formatDate(controller.startDate.value),
//                       ),
//                       onTap: () async {
//                         final date = await showDatePicker(
//                           context: context,
//                           initialDate: controller.startDate.value,
//                           firstDate: DateTime.now(),
//                           lastDate: DateTime(2030),
//                         );
//                         if (date != null) controller.updateStartDate(date);
//                       },
//                     ),
//                     ListTile(
//                       leading: const Icon(Icons.calendar_month),
//                       title: const Text('End Date'),
//                       subtitle: Text(
//                         controller.formatDate(controller.endDate.value),
//                       ),
//                       onTap: () async {
//                         final date = await showDatePicker(
//                           context: context,
//                           initialDate: controller.endDate.value,
//                           firstDate: controller.startDate.value,
//                           lastDate: DateTime(2030),
//                         );
//                         if (date != null) controller.updateEndDate(date);
//                       },
//                     ),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         const Text('Rental Duration'),
//                         Text(
//                           '${controller.duration} Days',
//                           style: const TextStyle(fontWeight: FontWeight.bold),
//                         ),
//                       ],
//                     ),

//                     const SizedBox(height: 22),

//                     Container(
//                       width: double.infinity,
//                       padding: const EdgeInsets.all(18),
//                       decoration: BoxDecoration(
//                         color: const Color(0xFFFFF0E5),
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       child: Column(
//                         children: [
//                           const Text('Total Amount'),
//                           const SizedBox(height: 6),
//                           Text(
//                             'Rs. ${controller.totalAmount}',
//                             style: const TextStyle(
//                               color: AppColors.orange,
//                               fontSize: 22,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),

//               const SizedBox(height: 25),

//               ElevatedButton(
//                 onPressed: controller.confirmBooking,
//                 child: const Text('Confirm Booking'),
//               ),

//               const SizedBox(height: 12),

//               const Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Icon(Icons.verified_user, size: 16, color: AppColors.navy),
//                   SizedBox(width: 6),
//                   Text('Your booking is secure'),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
import 'package:build_rent_proj/controllers/booking_controller.dart';
import 'package:build_rent_proj/model/equipment_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/app_theme.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key, required this.selectedItem});

  final Equipment selectedItem;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  late final BookingController controller;

  Equipment get selectedItem => widget.selectedItem;

  @override
  void initState() {
    super.initState();
    controller = BookingController(pricePerDay: selectedItem.pricePerDay);
  }

  @override
  void dispose() {
    controller.onClose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Booking')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(
                      'assets/images/${selectedItem.photo}.png',
                      width: 115,
                      height: 90,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          selectedItem.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '${selectedItem.price} / day',
                          style: const TextStyle(
                            fontSize: 17,
                            color: AppColors.orange,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 25),

              const Text(
                'Select Dates',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),

              Obx(
                () => Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.calendar_month),
                      title: const Text('Start Date'),
                      subtitle: Text(
                        controller.formatDate(controller.startDate.value),
                      ),
                      onTap: () async {
                        final now = DateTime.now();
                        final today = DateTime(
                          now.year,
                          now.month,
                          now.day,
                        );

                        final date = await showDatePicker(
                          context: context,
                          initialDate: controller.startDate.value,
                          firstDate: today,
                          lastDate: DateTime(2030),
                        );

                        if (date != null) {
                          controller.updateStartDate(date);
                        }
                      },
                    ),

                    ListTile(
                      leading: const Icon(Icons.calendar_month),
                      title: const Text('End Date'),
                      subtitle: Text(
                        controller.formatDate(controller.endDate.value),
                      ),
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: controller.endDate.value,
                          firstDate: controller.startDate.value,
                          lastDate: DateTime(2030),
                        );

                        if (date != null) {
                          controller.updateEndDate(date);
                        }
                      },
                    ),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Rental Duration'),
                        Text(
                          '${controller.duration} Days',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 22),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF0E5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          const Text('Total Amount'),
                          const SizedBox(height: 6),
                          Text(
                            'Rs. ${controller.totalAmount}',
                            style: const TextStyle(
                              color: AppColors.orange,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              ElevatedButton(
                onPressed: () => controller.confirmBooking(selectedItem),
                child: const Text('Confirm Booking'),
              ),

              const SizedBox(height: 12),

              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.verified_user,
                    size: 16,
                    color: AppColors.navy,
                  ),
                  SizedBox(width: 6),
                  Text('Your booking is secure'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
