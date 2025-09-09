import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

import '../../../host/create_event/foodtournament/createfoodtournament.dart';
import '../../selectcontact/judgecriteriaforfodtornament/judgecreteria.dart';

class JudgingStep extends StatelessWidget {
  final List<Question> questions;
  final VoidCallback onAddQuestion;
  final Function(Question) onDeleteQuestion;
  final Function(String, String, String, String) onScoresSaved;
  final VoidCallback onBack;
  final VoidCallback onSubmit;

  const JudgingStep({
    super.key,
    required this.questions,
    required this.onAddQuestion,
    required this.onDeleteQuestion,
    required this.onScoresSaved,
    required this.onBack,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Judging Criteria Section
        Card(
          elevation: 2,
          margin: const EdgeInsets.only(bottom: 20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Judging Criteria",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(height: 10),
                JudgingCriteriaScreen(
                  onScoresSaved: onScoresSaved,
                ),
              ],
            ),
          ),
        ),

        // Questions Section
        Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Event Questions",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  "Add questions that contestants must answer",
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 16),
                ...questions.map((question) => QuestionWidget(
                      question: question,
                      onDelete: () => onDeleteQuestion(question),
                    )),
                const SizedBox(height: 10),
                Center(
                  child: TextButton.icon(
                    icon: const Icon(Icons.add, color: Colors.green),
                    label: const Text(
                      "Add Question",
                      style: TextStyle(color: Colors.green),
                    ),
                    onPressed: onAddQuestion,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Navigation Buttons
        Padding(
          padding: const EdgeInsets.only(top: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[300],
                  foregroundColor: Colors.black,
                ),
                onPressed: onBack,
                child: const Text("Back"),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                ),
                onPressed: () {
                  if (questions.isEmpty) {
                    EasyLoading.showError('Please add at least one question');
                    return;
                  }
                  onSubmit();
                },
                child: const Text("Submit Event"),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
