class CompletedTask {
  final String id;
  final String userId;
  final String name;
  final String screen;
  final DateTime? createdAt;
  final String? assignedBy;
  final bool hasAnswers;
  final List<TaskQuestion> questions;

  CompletedTask({
    required this.id,
    required this.userId,
    required this.name,
    required this.screen,
    this.createdAt,
    this.assignedBy,
    this.hasAnswers = false,
    this.questions = const [],
  });
}

class TaskQuestion {
  final String id;
  final String questionText;
  final String questionType;
  final List<String>? options;
  String? answer;

  TaskQuestion({
    required this.id,
    required this.questionText,
    required this.questionType,
    this.options,
    this.answer,
  });

  factory TaskQuestion.fromMap(Map<String, dynamic> map) {
    return TaskQuestion(
      id: map['id'] ?? '',
      questionText: map['questionText'] ?? '',
      questionType: map['questionType'] ?? 'text',
      options: map['options'] != null ? List<String>.from(map['options']) : null,
      answer: map['answer'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'questionText': questionText,
      'questionType': questionType,
      'options': options,
      'answer': answer,
    };
  }
}