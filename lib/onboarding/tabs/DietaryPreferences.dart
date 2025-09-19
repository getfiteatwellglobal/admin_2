// import 'package:flutter/material.dart';

// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:recipe/screens/onboarding/onboarding_provider.dart';
// import 'package:recipe/shared/custom_button.dart';

// class DietaryPreferencesScreen extends StatelessWidget {
//   final List<String> dietaryOptions = [
//     "Diabetic-Friendly",
//     "Low-Carb",
//     "High-Protein",
//     "Vegan",
//     "Gluten-Free",
//     "Keto",
//   ];

//   @override
//   Widget build(BuildContext context) {
//     final provider = Provider.of<OnboardingProvider>(context);

//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const SizedBox(height: 20),
//             // Title
//             const Text(
//               "Dietary Preferences",
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 10),
//             // Dietary Options
//             Wrap(
//               spacing: 10,
//               runSpacing: 10,
//               children: dietaryOptions.map((preference) {
//                 final isSelected = provider.selectedDietaryPreferences
//                     .contains(preference); // FIXED

//                 return GestureDetector(
//                   onTap: () {
//                     provider.toggleDietaryPreference(preference);
//                   },
//                   child: Container(
//                     padding: const EdgeInsets.symmetric(
//                         horizontal: 16, vertical: 10),
//                     decoration: BoxDecoration(
//                       color: isSelected ? Colors.black : Colors.white,
//                       borderRadius: BorderRadius.circular(20),
//                       border: Border.all(color: Colors.black),
//                     ),
//                     child: Text(
//                       preference,
//                       style: TextStyle(
//                         fontSize: 14,
//                         fontWeight: FontWeight.w500,
//                         color: isSelected ? Colors.white : Colors.black,
//                       ),
//                     ),
//                   ),
//                 );
//               }).toList(),
//             ),
//             const Spacer(),
//             CustomButton(
//               onPressed: () async {
//                 provider.saveToFirestore(context);
//               },
//               text: "Submit",
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/onboarding_provider.dart';

class DietaryPreferencesScreen extends StatelessWidget {
  final List<String> dietaryOptions = [
    "Diabetic-Friendly",
    "Low-Carb",
    "High-Protein",
    "Vegan",
    "Gluten-Free",
    "Keto",
    "Flexitarian",
    "Eat Meat",
    "Pescatarian",
  ];

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<OnboardingProvider>(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Text(
              "Select Your Dietary Preferences",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 20),
            // Dietary Options
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: dietaryOptions.map((preference) {
                final isSelected =
                    provider.selectedDietaryPreferences.contains(preference);

                return GestureDetector(
                  onTap: () {
                    provider.toggleDietaryPreference(preference);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.green : Colors.white,
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(color: Colors.green),
                      boxShadow: [
                        BoxShadow(
                          color: isSelected
                              ? Colors.green.withOpacity(0.5)
                              : Colors.grey.withOpacity(0.3),
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Text(
                      preference,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? Colors.white : Colors.green,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
