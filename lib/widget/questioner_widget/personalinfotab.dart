import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/questioner_provider.dart';

class PersonalInfoTab extends StatelessWidget {
  const PersonalInfoTab({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<QuestionerProvider>(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // const Text(
        //   'Personal & Insurance Information',
        //   style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        // ),
        // const SizedBox(height: 16),

        // Question 1: Health Insurance
        const Text(
          'What type of health insurance do you have?',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),

        Wrap(
          alignment: WrapAlignment.start,
          spacing: 16.0,
          runSpacing: 8.0,
          children: [
            for (var option in [
              'Private Insurance',
              'Medicare',
              'Medicaid',
              'No Insurance',
              'Other'
            ])
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Radio<String>(
                    value: option,
                    groupValue: provider.healthInsuranceAnswer,
                    onChanged: (value) {
                      provider.selectHealthInsurance(value!);
                    },
                  ),
                  Text(option),
                ],
              ),
          ],
        ),

        const SizedBox(height: 16),

        // Question 2: Primary Care Physician
        const Text(
          'Do you have a primary care physician ?',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),

        Wrap(
          spacing: 16.0,
          children: [
            for (var option in ['Yes', 'No'])
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Radio<String>(
                    value: option,
                    groupValue: provider.primaryCarePhysicianAnswer,
                    onChanged: (value) {
                      provider.selectPrimaryCarePhysician(value!);
                    },
                  ),
                  Text(option),
                ],
              ),
          ],
        ),
        SizedBox(height: 10),
        // Medical History & Current Health
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // const Text(
            //   'Medical History & Current Health',
            //   style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            // ),
            // const SizedBox(height: 16),

            // Question 1: Pre-Existing Conditions
            const Text(
              'Select pre-existing conditions',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            Wrap(
              alignment: WrapAlignment.start,
              spacing: 16.0,
              runSpacing: 8.0,
              children: [
                for (var option in [
                  'Diabetes',
                  'Hypertension (High Blood Pressure)',
                  'Heart Disease',
                  'Asthma/Respiratory Issues',
                  'Mental Health (e.g., depression, anxiety)',
                  'Allergies',
                  'Other',
                  'None'
                ])
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Radio<String>(
                        value: option,
                        groupValue:
                            provider.preExistingConditionsAnswers.isEmpty
                                ? null
                                : provider.preExistingConditionsAnswers.first,
                        onChanged: (value) {
                          provider.selectPreExistingConditions([value!]);
                        },
                      ),
                      Text(option),
                    ],
                  ),
              ],
            ),

            const SizedBox(height: 16),

            // Question 2: Medication Usage
            const Text(
              'Are you currently taking any medications?',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            Wrap(
              alignment: WrapAlignment.start,
              spacing: 16.0,
              children: [
                for (var option in ['Yes', 'No'])
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Radio<String>(
                        value: option,
                        groupValue: provider.medicationUsageAnswer,
                        onChanged: (value) {
                          provider.selectMedicationUsage(value!);
                        },
                      ),
                      Text(option),
                    ],
                  ),
              ],
            ),
          ],
        ),

        // const SizedBox(height: 30),

        // Text(
        //   'Total Coins: ${provider.totalCoins}',
        //   style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        // ),
      ],
    );
  }
}
