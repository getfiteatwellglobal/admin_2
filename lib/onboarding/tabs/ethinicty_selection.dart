import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/onboarding_provider.dart';

class EthnicitySelectionScreen extends StatefulWidget {
  @override
  _EthnicitySelectionScreenState createState() =>
      _EthnicitySelectionScreenState();
}

class _EthnicitySelectionScreenState extends State<EthnicitySelectionScreen> {
  final List<String> ethnicities = [
    "Asian",
    "Black",
    "Hispanic",
    "White",
    "Mixed",
    "Other",
  ];

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<OnboardingProvider>(context);

    return Scaffold(
      backgroundColor:
          Colors.grey[50], // Light grey background for a modern look
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 40),
            // Title
            const Text(
              "What is your ethnicity?",
              style: TextStyle(
                fontSize: 24, // Larger font size
                fontWeight: FontWeight.bold,
                color: Colors.black87, // Slightly softer black
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            // Subtitle
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                "This helps us tailor better insights for you.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey, // Grey color for subtitle
                ),
              ),
            ),
            const SizedBox(height: 30),
            // Ethnicity Options
            Expanded(
              child: GridView.builder(
                shrinkWrap: true,
                itemCount: ethnicities.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, // Two columns
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 15,
                  childAspectRatio: 3.5, // Adjust ratio for button size
                ),
                itemBuilder: (context, index) {
                  final ethnicity = ethnicities[index];
                  final isSelected = provider.selectedEthnicity == ethnicity;

                  return GestureDetector(
                    onTap: () {
                      provider.selectEthnicity(ethnicity);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.green : Colors.white,
                        borderRadius:
                            BorderRadius.circular(15), // More rounded corners
                        border: Border.all(
                          color: isSelected
                              ? Colors.transparent
                              : Colors.grey[300]!,
                          width: isSelected ? 2 : 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.1),
                            spreadRadius: 1,
                            blurRadius: 5,
                            offset: const Offset(0, 3), // Subtle shadow
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          ethnicity,
                          style: TextStyle(
                            fontSize: 16,
                            color: isSelected ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20), // Spacing at the bottom
            // Submit Button
          ],
        ),
      ),
    );
  }
}
