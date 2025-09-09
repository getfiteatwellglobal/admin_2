import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../model/to_do_list_model.dart';

class TaskQuestionsScreen extends StatefulWidget {
  final Task task;
  final Function(List<TaskQuestion>) onComplete;

  const TaskQuestionsScreen({
    super.key,
    required this.task,
    required this.onComplete,
  });

  @override
  State<TaskQuestionsScreen> createState() => _TaskQuestionsScreenState();
}

class _TaskQuestionsScreenState extends State<TaskQuestionsScreen> {
  late List<TaskQuestion> _answeredQuestions;

  @override
  void initState() {
    super.initState();
    // Create a deep copy of questions to avoid modifying the original task
    _answeredQuestions = widget.task.questions.map((q) => TaskQuestion(
      id: q.id,
      questionText: q.questionText,
      questionType: q.questionType,
      options: q.options,
      answer: q.answer,
    )).toList();
  }

  void _updateAnswer(int index, String answer) {
    setState(() {
      _answeredQuestions[index] = TaskQuestion(
        id: _answeredQuestions[index].id,
        questionText: _answeredQuestions[index].questionText,
        questionType: _answeredQuestions[index].questionType,
        options: _answeredQuestions[index].options,
        answer: answer,
      );
    });
  }

  Widget _buildQuestionInput(TaskQuestion question, int index) {
    switch (question.questionType) {
      case 'text':
        return TextFormField(
          decoration: const InputDecoration(
            labelText: 'Your answer',
            border: OutlineInputBorder(),
          ),
          onChanged: (value) => _updateAnswer(index, value),
        );
      case 'multiple_choice':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: question.options!.map((option) {
            return RadioListTile<String>(
              title: Text(option),
              value: option,
              groupValue: question.answer,
              onChanged: (value) => _updateAnswer(index, value!),
            );
          }).toList(),
        );
      case 'yes_no':
        return Row(
          children: [
            Expanded(
              child: RadioListTile<String>(
                title: const Text('Yes'),
                value: 'Yes',
                groupValue: question.answer,
                onChanged: (value) => _updateAnswer(index, value!),
              ),
            ),
            Expanded(
              child: RadioListTile<String>(
                title: const Text('No'),
                value: 'No',
                groupValue: question.answer,
                onChanged: (value) => _updateAnswer(index, value!),
              ),
            ),
          ],
        );
      case 'scale':
        return Column(
          children: [
            Slider(
              value: double.tryParse(question.answer ?? '5') ?? 5,
              min: 1,
              max: 10,
              divisions: 9,
              label: question.answer ?? '5',
              onChanged: (value) {
                _updateAnswer(index, value.round().toString());
              },
            ),
            Text('Selected: ${question.answer ?? 'Not answered'}'),
          ],
        );
      default:
        return const Text('Unknown question type');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Complete: ${widget.task.name}'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Show progress photo or drive link if available
            if (widget.task.name.toLowerCase().contains('progress photo')) ...[
              if (widget.task.imageUrl != null && widget.task.imageUrl!.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Uploaded Progress Photo:', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(widget.task.imageUrl!, height: 200),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              if (widget.task.driveLink != null && widget.task.driveLink!.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Google Drive Link:', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () async {
                        final url = widget.task.driveLink!;
                        if (await canLaunchUrl(Uri.parse(url))) {
                          await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
                        }
                      },
                      child: Text(
                        widget.task.driveLink!,
                        style: const TextStyle(color: Colors.blue, decoration: TextDecoration.underline),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
            ],

            Expanded(
              child: ListView.builder(
                itemCount: _answeredQuestions.length,
                itemBuilder: (context, index) {
                  final question = _answeredQuestions[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            question.questionText,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          _buildQuestionInput(question, index),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  for (var q in _answeredQuestions) {
                    if (q.answer == null || q.answer!.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please answer all questions')),
                      );
                      return;
                    }
                  }
                  widget.onComplete(_answeredQuestions);
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white
                ),
                child: const Text('Submit Answers'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}