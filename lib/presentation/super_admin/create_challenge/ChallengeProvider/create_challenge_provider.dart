import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ChallengeProvider extends ChangeNotifier {
  final titleController = TextEditingController();
  final descController = TextEditingController();
  final daysController = TextEditingController();

  List<TextEditingController> taskControllers = [];

  String? challengeType;
  bool isSaving = false;

  void setChallengeType(String type) {
    challengeType = type;
    notifyListeners();
  }

  void generateTaskFields() {
    final int days = int.tryParse(daysController.text) ?? 0;
    taskControllers = List.generate(days, (_) => TextEditingController());
    notifyListeners();
  }

  Future<void> saveChallenge(BuildContext context) async {
    if (titleController.text.isEmpty ||
        descController.text.isEmpty ||
        daysController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields")),
      );
      return;
    }

    isSaving = true;
    notifyListeners();

    final tasks = taskControllers
        .asMap()
        .map((i, controller) => MapEntry(i, {
              "day": i + 1,
              "task": controller.text,
            }))
        .values
        .toList();

    await FirebaseFirestore.instance.collection("Weight_challenges").add({
      "title": titleController.text,
      "description": descController.text,
      "totalDays": int.parse(daysController.text),
      "challengeType": challengeType, // 🔹 Save challenge type
      "dailyTasks": tasks,
      "createdAt": FieldValue.serverTimestamp(),
    });

    isSaving = false;
    notifyListeners();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Challenge saved successfully!")),
    );

    // Reset form
    titleController.clear();
    descController.clear();
    daysController.clear();
    taskControllers.clear();
    challengeType = null; // ✅ let the dropdown reset cleanly


    notifyListeners();
  }
}
