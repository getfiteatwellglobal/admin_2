class Task {
  final String id;
  final String name;
  final bool completed;
  final String screen;
  final DateTime? createdAt;
  final String? assignedBy; // 'user' or 'coach'
  final List<TaskQuestion> questions; // Custom questions
  final bool hasAnswers;
  final String? imageUrl;   // For uploaded photo
  final String? driveLink;  // For Google Drive link


  Task({
    required this.id,
    required this.name,
    required this.completed,
    required this.screen,
    this.createdAt,
    this.assignedBy,
    this.questions = const [],
    this.hasAnswers = false,
    this.imageUrl,
    this.driveLink
  });

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'] ?? map['screen'] ?? '',
      name: map['name'] ?? '',
      completed: map['completed'] ?? false,
      screen: map['screen'] ?? '',
      createdAt: map['createdAt']?.toDate(),
      assignedBy: map['assignedBy'],
      questions: map['questions'] != null
          ? (map['questions'] as List).map((q) => TaskQuestion.fromMap(q)).toList()
          : [],
      hasAnswers: map['hasAnswers'] ?? false,
      imageUrl: map['imageUrl'] ?? '',
      driveLink: map['driveLink'] ?? '',
    );
  }
}

class TaskQuestion {
  final String id;
  final String questionText;
  final String questionType; // 'text', 'multiple_choice', 'yes_no', 'scale'
  final List<String>? options; // For multiple choice questions
  String? answer; // Removed final to allow modification
  final String? imageUrl;   // For uploaded photo
  final String? driveLink;  // For Google Drive link

  TaskQuestion({
    required this.id,
    required this.questionText,
    required this.questionType,
    this.options,
    this.answer,
    this.imageUrl,
    this.driveLink
  });

  factory TaskQuestion.fromMap(Map<String, dynamic> map) {
    return TaskQuestion(
      id: map['id'] ?? '',
      questionText: map['questionText'] ?? '',
      questionType: map['questionType'] ?? 'text',
      options: map['options'] != null ? List<String>.from(map['options']) : null,
      answer: map['answer'],
      imageUrl: map['imageUrl'] ?? '',
      driveLink: map['driveLink'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'questionText': questionText,
      'questionType': questionType,
      'options': options,
      'answer': answer,
      'imageUrl': imageUrl,
      'driveLink': driveLink,
    };
  }
}