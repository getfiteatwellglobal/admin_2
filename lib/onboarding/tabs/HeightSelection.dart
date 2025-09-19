import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_sliders/sliders.dart';

import '../../providers/onboarding_provider.dart';
import '../../shared/custom_button.dart';

// class LifeStyleTab extends StatefulWidget {
//   const LifeStyleTab({super.key});

//   @override
//   State<LifeStyleTab> createState() => _LifeStyleTabState();
// }

// class _LifeStyleTabState extends State<LifeStyleTab> {
//   @override
//   Widget build(BuildContext context) {
//     final provider = Provider.of<OnboardingProvider>(context);

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Text(
//           'Lifestyle & Health Goals',
//           textAlign: TextAlign.center,
//           style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
//         ),
//         const SizedBox(height: 16),

//         // Question 1: Lifestyle
//         const Text(
//           'Which of the following best describes your lifestyle?',
//           style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//         ),
//         ...['Active (regular exercise)', 'Moderately Active', 'Sedentary (little to no exercise)', 'Other'].map(
//               (option) => RadioListTile<String>(
//             title: Text(option),
//             value: option,
//             groupValue: provider.lifestyleAnswer,
//             onChanged: (value) {
//               provider.selectLifestyle(value!);
//             },
//           ),
//         ),

//         const SizedBox(height: 16),

//         // Question 2: Health Goals
//         const Text(
//           'What are your primary health goals? (Select up to 3)',
//           style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//         ),
//         ...[
//           'Weight loss',
//           'Improved fitness',
//           'Stress management',
//           'Better mental health',
//           'Chronic disease management',
//           'Nutrition improvement',
//         ].map(
//               (option) => ListTile(
//             leading: Checkbox(
//               value: provider.healthGoalsAnswers.contains(option),
//               onChanged: (isChecked) {
//                 provider.toggleHealthGoal(option, isChecked!);
//               },
//             ),
//             title: Text(option),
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

//         // Total Coins Display
//         Text(
//           'Total Coins: ${provider.totalCoins}',
//           style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//         ),
//       ],
//     );
//   }
// }

class HeightSelectionScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<OnboardingProvider>(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20),
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 30),
                // Title
                const Text(
                  "How tall are you?",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                // Subtitle
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    "Your height will help us calculate important body stats to help you reach your goals faster.",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ),
                const SizedBox(height: 30),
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
                      _unitToggleButton(provider, "Cm", provider.isCmSelected),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
            CustomButton(
              onPressed: () async {
                provider.moveNext();
                print("hell  am  here " + "${provider.currentPage}");
              },
              text: "Next",
            ),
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

}
