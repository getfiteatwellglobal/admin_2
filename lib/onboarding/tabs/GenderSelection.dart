// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:recipe/screens/onboarding/onboarding_provider.dart';
// import 'package:recipe/shared/custom_button.dart';

// class MedicalHistoryTab extends StatelessWidget {
//   const MedicalHistoryTab({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final provider = Provider.of<OnboardingProvider>(context);

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Text(
//           'Medical History & Current Health',
//           textAlign: TextAlign.center,
//           style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
//         ),
//         const SizedBox(height: 16),

//         // Question 1: Pre-Existing Conditions
//         const Text(
//           'Do you have any pre-existing conditions or medical history in the following areas?',
//           style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//         ),
//         ...[
//           'Diabetes',
//           'Hypertension (High Blood Pressure)',
//           'Heart Disease',
//           'Asthma/Respiratory Issues',
//           'Mental Health (e.g., depression, anxiety)',
//           'Allergies',
//           'Other',
//           'None'
//         ].map(
//               (option) => RadioListTile<String>(
//             title: Text(option),
//             value: option,
//             groupValue: provider.preExistingConditionsAnswers.isEmpty
//                 ? null
//                 : provider.preExistingConditionsAnswers.first,
//             onChanged: (value) {
//               provider.selectPreExistingConditions([value!]);
//             },
//           ),
//         ),
//         const SizedBox(height: 16),

//         // Question 2: Medication Usage
//         const Text(
//           'Are you currently taking any medications?',
//           style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//         ),
//         ...['Yes', 'No'].map(
//               (option) => RadioListTile<String>(
//             title: Text(option),
//             value: option,
//             groupValue: provider.medicationUsageAnswer,
//             onChanged: (value) {
//               provider.selectMedicationUsage(value!);
//             },
//           ),
//         ),

//         const SizedBox(
//           height: 30,
//         ),

//         CustomButton(      onPressed: () async {
//           provider.moveNext();
//         },text: "Next",),
//         const SizedBox(
//           height: 20,
//         ),
//         Text(
//           'Total Coins: ${provider.totalCoins}',
//           style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//         ),
//       ],
//     );
//   }
// }
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:recipe/screens/onboarding/onboarding_provider.dart';
// import 'package:recipe/shared/custom_button.dart';

// class GenderSelectionScreen extends StatefulWidget {
//   @override
//   _GenderSelectionScreenState createState() => _GenderSelectionScreenState();
// }

// class _GenderSelectionScreenState extends State<GenderSelectionScreen> {
//   String selectedGender = '';

//   void selectGender(String gender) {
//     setState(() {
//       selectedGender = gender;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     final provider = Provider.of<OnboardingProvider>(context);

//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.center,
//           children: [
//             SizedBox(height: 30),
//             // Title
//             const Text(
//               "What's your biological sex?",
//               style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//               textAlign: TextAlign.center,
//             ),
//             const SizedBox(height: 10),
//             // Subtitle
//             const Padding(
//               padding: EdgeInsets.symmetric(horizontal: 20),
//               child: Text(
//                 "We support all forms of gender expression. However, we need this to calculate your body metrics.",
//                 textAlign: TextAlign.center,
//                 style: TextStyle(fontSize: 14, color: Colors.grey),
//               ),
//             ),
//             const SizedBox(height: 30),
//             // Gender Selection Buttons
//             Expanded(
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   _genderCard("Male", Icons.male, selectedGender == "Male"),
//                   const SizedBox(width: 20),
//                   _genderCard(
//                       "Female", Icons.female, selectedGender == "Female"),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 30),
//             const SizedBox(
//               height: 30,
//             ),

//             CustomButton(
//               onPressed: () async {
//                 provider.moveNext();
//               },
//               text: "Next",
//             ),
//             const SizedBox(
//               height: 20,
//             ),
//             const SizedBox(height: 20),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _genderCard(String gender, IconData icon, bool isSelected) {
//     return GestureDetector(
//       onTap: () => selectGender(gender),
//       child: Container(
//         width: 150,
//         height: 120,
//         decoration: BoxDecoration(
//           border: Border.all(
//             color: isSelected ? Colors.black : Colors.grey,
//             width: isSelected ? 2 : 1,
//           ),
//           borderRadius: BorderRadius.circular(12),
//           color: Colors.white,
//         ),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(icon, size: 40, color: Colors.black),
//             const SizedBox(height: 8),
//             Text(
//               gender,
//               style: TextStyle(
//                   fontSize: 16,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.black),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:gitfit_admin/shared/custom_button.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_sliders/sliders.dart';

import '../../providers/onboarding_provider.dart';
import '../../utils/theme.dart';

class GenderSelectionScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<OnboardingProvider>(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(height: 10),
            // Title
            const Text(
              "What's your biological sex?",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 10),
            // Subtitle
            // Padding(
            //   padding: EdgeInsets.symmetric(horizontal: 20),
            //   child: Text(
            //     "We support all forms of gender expression. However, we need this to calculate your body metrics.",
            //     textAlign: TextAlign.center,
            //     style: TextStyle(fontSize: 14, color: Colors.grey),
            //   ),
            // ),

            // SizedBox(height: 20),
            // Gender Selection Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _genderCard(context, provider, "Male", Icons.male),
                SizedBox(width: 20),
                _genderCard(context, provider, "Female", Icons.female),
              ],
            ),
            const SizedBox(height: 10),
            Divider(),
            Stack(
              alignment: Alignment.bottomCenter,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 10),
                    // Title
                    const Text(
                      "How tall are you?",
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    // Subtitle
                    // const Padding(
                    //   padding: EdgeInsets.symmetric(horizontal: 20),
                    //   child: Text(
                    //     "Your height will help us calculate important body stats to help you reach your goals faster.",
                    //     textAlign: TextAlign.center,
                    //     style: TextStyle(fontSize: 14, color: Colors.grey),
                    //   ),
                    // ),
                    // const SizedBox(height: 30),
                    // Height Display
                    Text(
                      provider.isCmSelected
                          ? "${provider.selectedHeightCm.toInt()} cm"
                          : "${provider.selectedHeightFt.toInt()} ft ${(provider.selectedHeightFt % 1 * 12).toInt()} in",
                      style: const TextStyle(
                          fontSize: 30, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 20),
                    // Height Slider
                    SfSlider(
                      min: provider.isCmSelected ? 100 : 3,
                      max: provider.isCmSelected ? 250 : 8,
                      value: provider.isCmSelected
                          ? provider.selectedHeightCm
                          : provider.selectedHeightFt,
                      interval: provider.isCmSelected ? 10 : 1,
                      showTicks: true,
                      showLabels: true,
                      enableTooltip: true,
                      onChanged: (value) {
                        // Use setHeight instead of updateHeight
                        provider.setHeight(value, provider.isCmSelected);
                      },
                    ),
                    const SizedBox(height: 20),
                    // Unit Toggle
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _unitToggleButton(
                              provider, "Ft/In", !provider.isCmSelected),
                          _unitToggleButton(
                              provider, "Cm", provider.isCmSelected),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
                // CustomButton(
                //   onPressed: () async {
                //     provider.moveNext();
                //     print("hell  am  here " + "${provider.currentPage}");
                //   },
                //   text: "Next",
                // ),
              ],
            ),
            
            Divider(),
            Stack(
              alignment: Alignment.bottomCenter,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 10),
                    // Title
                    const Text(
                      "How much do you weigh?",
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      provider.isKgSelected
                          ? "${provider.selectedWeightKg.toInt()} kg"
                          : "${provider.selectedWeightLbs.toInt()} lbs",
                      style: const TextStyle(
                          fontSize: 30, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 20),
                    // Weight Slider
                    SfSlider(
                      min: provider.isKgSelected ? 30 : 66,
                      max: provider.isKgSelected ? 200 : 440,
                      value: provider.isKgSelected
                          ? provider.selectedWeightKg
                          : provider.selectedWeightLbs,
                      interval: provider.isKgSelected ? 10 : 20,
                      showTicks: true,
                      showLabels: true,
                      enableTooltip: true,
                      onChanged: (value) {
                        // Use setWeight instead of updateWeight
                        provider.setWeight(value, provider.isKgSelected);
                      },
                    ),
                    const SizedBox(height: 20),
                    // Unit Toggle
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _unitToggleButtonForWeight(
                              provider, "Lbs", !provider.isKgSelected),
                          _unitToggleButtonForWeight(
                              provider, "Kg", provider.isKgSelected),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ],
            ),

            // const SizedBox(height: 30),
            // CustomButton(
            //   onPressed: () async {
            //     if (provider.selectedGender != null) {
            //       provider.moveNext();
            //     } else {
            //       ScaffoldMessenger.of(context).showSnackBar(
            //         const SnackBar(
            //           content: Text("Please select a gender"),
            //           duration: Duration(seconds: 2),
            //         ),
            //       );
            //     }
            //   },
            //   text: "Next",
            // ),
            // const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _unitToggleButton(
      OnboardingProvider provider, String unit, bool isActive) {
    return GestureDetector(
      onTap: () {
        provider.toggleHeightUnit(unit == "Cm");
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? Colors.black : Colors.grey[300],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          unit,
          style: TextStyle(
            color: isActive ? Colors.white : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

Widget _unitToggleButtonForWeight(
      OnboardingProvider provider, String unit, bool isActive) {
    return GestureDetector(
      onTap: () {
        provider.toggleWeightUnit(unit == "Kg");
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? Colors.black : Colors.grey[300],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          unit,
          style: TextStyle(
            color: isActive ? Colors.white : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
  Widget _genderCard(BuildContext context, OnboardingProvider provider,
      String gender, IconData icon) {
    final isSelected = provider.selectedGender == gender;

    return GestureDetector(
      onTap: () {
        provider.selectGender(gender);
      },
      child: Container(
        width: 100,
        height: 80,
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected ? Colors.black : Colors.grey,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
          color: Colors.white,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: Colors.black),
            SizedBox(height: 8),
            Text(
              gender,
              style: ThemeText.mediumText.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
