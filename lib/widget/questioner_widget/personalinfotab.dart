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
        const Text(
          'Personal & Insurance Information',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),

        // Question 1: Health Insurance
        const Text(
          'What type of health insurance do you have?',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        ...[
          'Private Insurance',
          'Medicare',
          'Medicaid',
          'No Insurance',
          'Other'
        ].map(
          (option) => RadioListTile<String>(
            title: Text(option),
            value: option,
            groupValue: provider.healthInsuranceAnswer,
            onChanged: (value) {
              provider.selectHealthInsurance(value!);
            },
          ),
        ),
        const SizedBox(height: 16),

        // Question 2: Primary Care Physician
        const Text(
          'Do you currently have a primary care physician (PCP)?',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        ...['Yes', 'No'].map(
          (option) => RadioListTile<String>(
            title: Text(option),
            value: option,
            groupValue: provider.primaryCarePhysicianAnswer,
            onChanged: (value) {
              provider.selectPrimaryCarePhysician(value!);
            },
          ),
        ),
        SizedBox(
          height: 30,
        ),

        // CustomButton(
        //   onPressed: () async {
        //     provider.moveNext();
        //   },
        //   text: "Next",
        // ),
        SizedBox(
          height: 20,
        ),
        Text(
          'Total Coins: ${provider.totalCoins}',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
