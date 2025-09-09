import 'package:cloud_firestore/cloud_firestore.dart';

class PollModel {
  final String question;
  final List<String> options;
  final int selectedOptionIndex; // Track the selected option

  PollModel({
    required this.question,
    required this.options,
    this.selectedOptionIndex = -1, // Default to -1 for no selection
  });

  // Method to convert a PollModel instance to a Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'question': question,
      'options': options,
      'selectedOptionIndex': selectedOptionIndex,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  // Factory method to create a PollModel instance from Firestore data
  factory PollModel.fromFirestore(Map<String, dynamic> data) {
    return PollModel(
      question: data['question'] ?? '',
      options: List<String>.from(data['options'] ?? []),
      selectedOptionIndex: data['selectedOptionIndex'] ?? -1,
    );
  }
}