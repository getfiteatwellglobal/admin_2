import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/questioner_provider.dart';

class LifeStyleTab extends StatefulWidget {
  const LifeStyleTab({super.key});

  @override
  State<LifeStyleTab> createState() => _LifeStyleTabState();
}

class _LifeStyleTabState extends State<LifeStyleTab> {
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<QuestionerProvider>(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // const Text(
        //   'Lifestyle & Health Goals',
        //   textAlign: TextAlign.center,
        //   style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        // ),
        // const SizedBox(height: 16),

        // Question 1: Lifestyle
        const Text(
          'Which of the following best describes your lifestyle?',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
        ...['Active (regular exercise)', 'Moderately Active', 'Sedentary (little to no exercise)', 'Other'].map(
              (option) => RadioListTile<String>(
            title: Text(option),
            value: option,
            groupValue: provider.lifestyleAnswer,
            onChanged: (value) {
              provider.selectLifestyle(value!);
            },
          ),
        ),

        const SizedBox(height: 16),

        // Question 2: Health Goals
        const Text(
          'What are your primary health goals? (Select up to 3)',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
        ...[
          'Weight loss',
          'Improved fitness',
          'Stress management',
          'Better mental health',
          'Chronic disease management',
          'Nutrition improvement',
        ].map(
              (option) => ListTile(
            leading: Checkbox(
              value: provider.healthGoalsAnswers.contains(option),
              onChanged: (isChecked) {
                provider.toggleHealthGoal(option, isChecked!);
              },
            ),
            title: Text(option),
          ),
        ),

        SizedBox(
          height: 30,
        ),


        // CustomButton(      onPressed: () async {
        //   provider.moveNext();
        // },text: "Next",),
        SizedBox(
          height: 20,
        ),

        // Total Coins Display
        Text(
          'Total Coins: ${provider.totalCoins}',
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
