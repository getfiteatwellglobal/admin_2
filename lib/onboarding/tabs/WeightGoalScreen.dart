import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_sliders/sliders.dart';
import '../../providers/onboarding_provider.dart';

class WeightGoalScreen extends StatelessWidget {
  const WeightGoalScreen({super.key});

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
            const Text(
              "Do you want to change your weight?",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 20),

            // Step 1: Yes / No
            Wrap(
              spacing: 20,
              children: ["Yes", "No"].map((option) {
                final isSelected = provider.weightChangeChoice == option;
                return ChoiceChip(
                  label: Text(option),
                  selected: isSelected,
                  onSelected: (_) => provider.setWeightChangeChoice(option),
                  selectedColor: Colors.green,
                  backgroundColor: Colors.white,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : Colors.green,
                    fontWeight: FontWeight.w600,
                  ),
                  shape: StadiumBorder(
                    side: BorderSide(color: Colors.green),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 30),

            // Step 2: Only show if "Yes"
            if (provider.weightChangeChoice == "Yes") ...[
              const Text(
                "Do you want to gain or lose weight?",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 10),

              Wrap(
                spacing: 20,
                children: ["Gain", "Lose"].map((option) {
                  final isSelected = provider.weightChangeType == option;
                  return ChoiceChip(
                    label: Text(option),
                    selected: isSelected,
                    onSelected: (_) => provider.setWeightChangeType(option),
                    selectedColor: Colors.green,
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : Colors.green,
                      fontWeight: FontWeight.w600,
                    ),
                    shape: const StadiumBorder(
                      side: BorderSide(color: Colors.green),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 30),

              const Text(
                "How much weight do you want to change? (kg)",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 20),

              // SfSlider instead of TextField
              SfSlider(
                min: 1.0,
                max: 50.0,
                value: provider.weightChangeAmount ?? 5.0,
                interval: 10,
                stepSize: 1,
                showTicks: true,
                showLabels: true,
                enableTooltip: true,
                activeColor: Colors.green,
                inactiveColor: Colors.grey.shade300,
                onChanged: (value) {
                  provider.setWeightChangeAmount(value);
                },
              ),
            ],
          ],
        ),
      ),
   
    );
  }
}
