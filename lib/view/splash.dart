// import 'dart:async';

// import 'package:build_rent_proj/constants/images.dart';
// import 'package:build_rent_proj/view/login_screen.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';

// import '../constants/app_colors.dart';

// class SplashScreen extends StatefulWidget {
//   const SplashScreen({super.key});

//   @override
//   State<SplashScreen> createState() => _SplashScreenState();
// }

// class _SplashScreenState extends State<SplashScreen> {
//   void initState() {
//     super.initState();

//     Timer(const Duration(seconds: 3), () {
//       if (mounted) {
//         Get.off(() => LoginScreen());
//       }
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     double screenWidth = MediaQuery.of(context).size.width;

//     return Scaffold(
//       backgroundColor: AppColors.navy,
//       body: Container(
//         width: double.infinity,
//         height: double.infinity,
//         decoration:BoxDecoration(
//           image: DecorationImage(
//             image: AssetImage(Images.splashImage),
//             fit: BoxFit.cover,
//             opacity: 0.3,
//           ),
//         ),
//         child: SafeArea(
//           child: Column(
//             // mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               SizedBox(height: 110),

//               Image.asset(
//                 Images.craneImage,
//                 width: screenWidth * 0.76,
//                 height: screenWidth * 0.56,
//                 fit: BoxFit.contain,
//               ),

//               const SizedBox(height: 18),

//               const FittedBox(
//                 fit: BoxFit.scaleDown,
//                 child: Row(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Text(
//                       'Build',
//                       style: TextStyle(
//                         fontSize: 48,
//                         fontWeight: FontWeight.bold,
//                         color: AppColors.lightSurface,
//                         height: 1,
//                       ),
//                     ),
//                     Text(
//                       'Rent',
//                       style: TextStyle(
//                         fontSize: 48,
//                         fontWeight: FontWeight.bold,
//                         color: AppColors.orange,
//                         height: 1,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),

//               const SizedBox(height: 5),

//               const Text(
//                 'Rent • Use • Build Better',
//                 style: TextStyle(
//                   color: AppColors.lightSurface,
//                   fontSize: 16,
//                   height: 1.18,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),

//               const SizedBox(height: 18),

//               const Text(
//                 'Your Trusted Platform\nfor Construction Equipment\nRental',
//                 textAlign: TextAlign.center,
//                 style: TextStyle(
//                   color: AppColors.lightSurface,
//                   fontSize: 19,
//                   height: 1.18,
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//               SizedBox(height: 20),
//               CircularProgressIndicator(color: Colors.white),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
import 'dart:async';

import 'package:build_rent_proj/constants/images.dart';
import 'package:build_rent_proj/view/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants/app_colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        Get.off(() => LoginScreen());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navy,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(Images.splashImage),
            fit: BoxFit.cover,
            opacity: 0.3,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: 360,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        Images.craneImage,
                        width: 300,
                        height: 230,
                        fit: BoxFit.contain,
                      ),

                      const SizedBox(height: 18),

                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Build',
                            style: TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              color: AppColors.lightSurface,
                              height: 1,
                            ),
                          ),
                          Text(
                            'Rent',
                            style: TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              color: AppColors.orange,
                              height: 1,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 5),

                      const Text(
                        'Rent • Use • Build Better',
                        style: TextStyle(
                          color: AppColors.lightSurface,
                          fontSize: 16,
                          height: 1.18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 18),

                      const Text(
                        'Your Trusted Platform\n'
                        'for Construction Equipment\n'
                        'Rental',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.lightSurface,
                          fontSize: 19,
                          height: 1.18,
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      const SizedBox(height: 20),
                      const CircularProgressIndicator(color: Colors.white),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
