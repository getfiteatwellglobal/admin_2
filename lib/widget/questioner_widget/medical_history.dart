import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/questioner_provider.dart';

class MedicalHistoryTab extends StatelessWidget {
  const MedicalHistoryTab({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<QuestionerProvider>(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Medical History & Current Health',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),

        // Question 1: Pre-Existing Conditions
        const Text(
          'Do you have any pre-existing conditions or medical history in the following areas?',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        ...[
          'Diabetes',
          'Hypertension (High Blood Pressure)',
          'Heart Disease',
          'Asthma/Respiratory Issues',
          'Mental Health (e.g., depression, anxiety)',
          'Allergies',
          'Other',
          'None'
        ].map(
          (option) => RadioListTile<String>(
            title: Text(option),
            value: option,
            groupValue: provider.preExistingConditionsAnswers.isEmpty
                ? null
                : provider.preExistingConditionsAnswers.first,
            onChanged: (value) {
              provider.selectPreExistingConditions([value!]);
            },
          ),
        ),
        const SizedBox(height: 16),

        // Question 2: Medication Usage
        const Text(
          'Are you currently taking any medications?',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        ...['Yes', 'No'].map(
          (option) => RadioListTile<String>(
            title: Text(option),
            value: option,
            groupValue: provider.medicationUsageAnswer,
            onChanged: (value) {
              provider.selectMedicationUsage(value!);
            },
          ),
        ),

        SizedBox(
          height: 30,
        ),

        // CustomButton(      onPressed: () async {
        //   provider.moveNext();
        // },text: "Next",),
        // SizedBox(
        //   height: 20,
        // ),
        // Text(
        //   'Total Coins: ${provider.totalCoins}',
        //   style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        // ),
      ],
    );
 
  }
}
