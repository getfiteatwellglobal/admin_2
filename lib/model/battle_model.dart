import 'package:cloud_firestore/cloud_firestore.dart';

class Battle {
  final String recipe;
  final List prizes;
  final List questions;
  final String battleTime;
  final List? participants;

  Battle({
    required this.recipe,
    required this.prizes,
    required this.questions,
    required this.battleTime,
    this.participants,
  });

  factory Battle.fromSnapshot(DocumentSnapshot snapshot) {
    return Battle(
      recipe: snapshot["recipe"],
      prizes: snapshot['prizes'] ?? [],
      questions: snapshot['questions'] ?? [],
      battleTime: snapshot['battleTime'] as String,
      participants: snapshot["participants"] ?? [],
    );
  }
}
