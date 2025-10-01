import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/questioner_provider.dart';
import '../../shared/custom_button.dart';
import '../../shared/customtextfield.dart';

class ReadinessSupportTab extends StatefulWidget {
  const ReadinessSupportTab({super.key});

  @override
  State<ReadinessSupportTab> createState() => _ReadinessSupportTabState();
}

class _ReadinessSupportTabState extends State<ReadinessSupportTab> {
  final List<String> readinessOptions = [
    'Very ready',
    'Somewhat ready',
    'Unsure',
    'Not ready',
  ];

  final List<String> supportServicesOptions = [
    'Nutrition Meal Plans',
    'Fitness programs',
    'Medical Screenings',
    'Stress management techniques',
    'Group activities (e.g., classes, support groups)',
    'Other'
  ];

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<QuestionerProvider>(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // const Text(
        //   'Readiness & Support',
        //   style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        // ),
        const SizedBox(height: 16),
        const Text(
          'How ready are you to make changes to improve your health?',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
        ...readinessOptions.map(
          (option) => RadioListTile<String>(
            title: Text(option),
            value: option,
            groupValue: provider.readinessAnswer,
            onChanged: (value) {
              provider.selectReadiness(value!);
            },
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Which of the following services or support do you need? (Select all that apply)',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
        ...supportServicesOptions.map(
          (option) => ListTile(
            title: Text(option),
            leading: Checkbox(
                value: provider.supportServicesAnswers.contains(option),
                onChanged: (isChecked) {
                  final answers = [...provider.supportServicesAnswers];
                  if (isChecked == true) {
                    answers.add(option);
                  } else {
                    answers.remove(option);
                  }
                  provider.selectSupportServices(answers);
                }),
          ),
        ),
        SizedBox(
          height: 10,
        ),
        provider.supportServicesAnswers.contains('Other')
            ? CustomTextField(
                controller: provider.otherCtrl,
                hint: "Write Message",
              )
            : SizedBox(),
        SizedBox(
          height: 10,
        ),
        SizedBox(
          height: 30,
        ),
        // CustomButton(
        //   onPressed: () async {
        //     provider.saveToFirestore(context);
        //   },
        //   text: "Submit",
        // ),
        // SizedBox(
        //   height: 20,
        // ),
        Text(
          'Total Coins: ${provider.totalCoins}',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
