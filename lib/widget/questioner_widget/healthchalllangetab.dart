import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/questioner_provider.dart';

class HealthChallengesTab extends StatefulWidget {
  const HealthChallengesTab({super.key});

  @override
  State<HealthChallengesTab> createState() => _HealthChallengesTabState();
}

class _HealthChallengesTabState extends State<HealthChallengesTab> {
  final List<String> healthChallengesOptions = [
    'Chronic pain',
    'Mobility issues',
    'Mental health challenges',
    'Sleep issues',
    'Fatigue',
    'None of the above'
  ];

  final List<String> emotionalStateOptions = [
    'Calm & relaxed',
    'Occasionally stressed',
    'Frequently stressed',
    'Overwhelmed'
  ];

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<QuestionerProvider>(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // const Text(
        //   'Health Challenges & Emotional Well-being',
        //   style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        // ),
        // const SizedBox(height: 16),
        const Text(
          'Do you face any current health challenges? (Select all that apply)',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
        ...healthChallengesOptions.map(
          (option) => ListTile(
            title: Text(option),
            leading: Checkbox(
              value: provider.healthChallengesAnswers.contains(option),
              onChanged: (isChecked) {
                final answers = [...provider.healthChallengesAnswers];
                if (isChecked == true) {
                  answers.add(option);
                } else {
                  answers.remove(option);
                }
                provider.selectHealthChallenges(answers);
              },
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'How would you describe your emotional state?',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
        ...emotionalStateOptions.map(
          (option) => RadioListTile<String>(
            title: Text(option),
            value: option,
            groupValue: provider.emotionalStateAnswer,
            onChanged: (value) {
              provider.selectEmotionalState(value!);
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
