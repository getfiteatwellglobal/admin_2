// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:provider/provider.dart';
// import 'package:recipe/providers/onboarding_provider.dart';
// import 'package:recipe/screens/onboarding/tabs/GenderSelection.dart';
// import 'package:recipe/screens/onboarding/tabs/ethinicty_selection.dart';
// import 'package:recipe/screens/onboarding/tabs/WeightSelection.dart';
// import 'package:recipe/screens/onboarding/tabs/HeightSelection.dart';
// import 'package:recipe/screens/onboarding/tabs/search_city.dart';
// import 'package:recipe/screens/onboarding/tabs/DietaryPreferences.dart';
// import 'package:recipe/shared/custom_button.dart';
// import 'package:recipe/utils/colors.dart';

// class OnboardingScreen extends StatefulWidget {
//   const OnboardingScreen({super.key});

//   @override
//   State<OnboardingScreen> createState() => _OnboardingScreenState();
// }

// class _OnboardingScreenState extends State<OnboardingScreen> {
//   @override
//   Widget build(BuildContext context) {
//     final provider = Provider.of<OnboardingProvider>(context);

//     // List of onboarding screens
//     final List<Widget> onboardingScreens = [
//       CitySearchScreen(),
//       EthnicitySelectionScreen(),
//       GenderSelectionScreen(),
//       HeightSelectionScreen(),
//       WeightSelectionScreen(),
//       DietaryPreferencesScreen(),
//     ];
//     print("hekk" + "${provider.currentPage}");
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: AppColors.white,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: Colors.black),
//           onPressed: () {
//             provider.moveBack();
//           },
//         ),
//         title: LinearProgressIndicator(
//           color: const Color(0xFF76B927),
//           backgroundColor: AppColors.grey,
//           value: (provider.currentPage) / provider.totalPage,
//         ),
//         leadingWidth: 60.w,
//       ),
//       backgroundColor: AppColors.white,
//       body: Stack(
//         alignment: Alignment.bottomCenter,
//         children: [
//           SingleChildScrollView(
//             child: Padding(
//               padding: EdgeInsets.symmetric(horizontal: 14.r),
//               child: SizedBox(
//                 height: 800.h, // You may want to adjust the height dynamically.
//                 child: onboardingScreens[provider.currentPage],
//               ),
//             ),
//           ),
//           Padding(
//             padding: EdgeInsets.only(left: 10.r, right: 10.r, bottom: 10),
//             child: provider.currentPage != 5
//                 ? CustomButton(
//                     onPressed: () {
//                       if (provider.selectedCity != null) {
//                         provider.moveNext();
//                       }
//                     },
//                     text: "Next",
//                   )
//                 : CustomButton(
//                     onPressed: () {
//                       provider.saveToFirestore(context);
//                     },
//                     text: "Submit",
//                   ),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:gitfit_admin/onboarding/tabs/DietaryPreferences.dart';
import 'package:gitfit_admin/onboarding/tabs/GenderSelection.dart';
import 'package:gitfit_admin/onboarding/tabs/Goals.dart';
import 'package:gitfit_admin/onboarding/tabs/HeightSelection.dart';
import 'package:gitfit_admin/onboarding/tabs/WeightGoalScreen.dart';
import 'package:gitfit_admin/onboarding/tabs/WeightSelection.dart';
import 'package:gitfit_admin/onboarding/tabs/ethinicty_selection.dart';
import 'package:gitfit_admin/onboarding/tabs/search_city.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../providers/onboarding_provider.dart';
import '../shared/custom_button.dart';
import '../utils/colors.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<OnboardingProvider>(context);

    // List of onboarding screens
    final List<Widget> onboardingScreens = [
      CitySearchScreen(),
      EthnicitySelectionScreen(),
      GenderSelectionScreen(),
      // HeightSelectionScreen(),
      // WeightSelectionScreen(),
      WeightGoalScreen(),
      GoalsScreen(),
      DietaryPreferencesScreen(),
    ];

    // Total number of onboarding screens
    final int totalPages = onboardingScreens.length;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.whiteColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            provider.moveBack();
          },
        ),
        title: LinearProgressIndicator(
          color: const Color(0xFF76B927),
          backgroundColor: AppColors.grey,
          value: (provider.currentPage + 1) /
              totalPages, // Fix: Add 1 to currentPage
        ),
        leadingWidth: 60,
      ),
      backgroundColor: AppColors.whiteColor,
      body: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 14),
              child: SizedBox(
                height: 800, // Adjust height dyn`amically if needed
                child: onboardingScreens[provider.currentPage],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(left: 10, right: 10, bottom: 10),
            child: provider.currentPage != totalPages - 1
                ? CustomButton(
                    onPressed: () {
                      if (provider.selectedCity != null) {
                        provider.moveNext();
                      }
                    },
                    text: "Next",
                  )
                : CustomButton(
                    onPressed: () async {
                      await _updateStatus();
                      provider.saveToFirestore(context);
                    },
                    text: "Submit",
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _updateStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    await prefs.setString('lastDialogDate', "");
  }
}
