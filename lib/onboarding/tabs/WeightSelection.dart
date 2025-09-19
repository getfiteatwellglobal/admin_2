import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_sliders/sliders.dart';

import '../../providers/onboarding_provider.dart';
import '../../shared/custom_button.dart';

class WeightSelectionScreen extends StatelessWidget {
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
                  "How much do you weigh?",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                // Subtitle
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    "Your weight helps us provide accurate health recommendations.",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ),
                const SizedBox(height: 30),
                // Weight Display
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
                      _unitToggleButton(
                          provider, "Lbs", !provider.isKgSelected),
                      _unitToggleButton(provider, "Kg", provider.isKgSelected),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
            CustomButton(
              onPressed: () async {
                provider.moveNext();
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
}
