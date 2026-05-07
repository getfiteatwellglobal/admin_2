import 'package:cloud_firestore/cloud_firestore.dart';

enum JourneyStepType { learn, quiz, action }

class LearnCard {
  final String title;
  final String body;
  final String imageUrl;

  LearnCard({required this.title, required this.body, this.imageUrl = ''});

  Map<String, dynamic> toMap() => {
        'title': title,
        'body': body,
        'imageUrl': imageUrl,
      };

  factory LearnCard.fromMap(Map<String, dynamic> m) => LearnCard(
        title: m['title'] ?? '',
        body: m['body'] ?? '',
        imageUrl: m['imageUrl'] ?? '',
      );
}

class QuizOption {
  final String text;
  final bool isCorrect;

  QuizOption({required this.text, required this.isCorrect});

  Map<String, dynamic> toMap() => {'text': text, 'isCorrect': isCorrect};

  factory QuizOption.fromMap(Map<String, dynamic> m) =>
      QuizOption(text: m['text'] ?? '', isCorrect: m['isCorrect'] ?? false);
}

class JourneyStep {
  final JourneyStepType type;

  // Learn
  final List<LearnCard> learnCards;

  // Quiz
  final String quizQuestion;
  final List<QuizOption> quizOptions;

  // Action
  final String actionInstruction;
  final String actionTip;
  final String actionType; // 'photo' | 'text' | 'checkin'

  JourneyStep({
    required this.type,
    this.learnCards = const [],
    this.quizQuestion = '',
    this.quizOptions = const [],
    this.actionInstruction = '',
    this.actionTip = '',
    this.actionType = 'photo',
  });

  Map<String, dynamic> toMap() => {
        'type': type.name,
        'learnCards': learnCards.map((c) => c.toMap()).toList(),
        'quizQuestion': quizQuestion,
        'quizOptions': quizOptions.map((o) => o.toMap()).toList(),
        'actionInstruction': actionInstruction,
        'actionTip': actionTip,
        'actionType': actionType,
      };

  factory JourneyStep.fromMap(Map<String, dynamic> m) {
    final typeStr = m['type'] as String? ?? 'learn';
    return JourneyStep(
      type: JourneyStepType.values.firstWhere(
        (e) => e.name == typeStr,
        orElse: () => JourneyStepType.learn,
      ),
      learnCards: (m['learnCards'] as List<dynamic>? ?? [])
          .map((c) => LearnCard.fromMap(Map<String, dynamic>.from(c)))
          .toList(),
      quizQuestion: m['quizQuestion'] ?? '',
      quizOptions: (m['quizOptions'] as List<dynamic>? ?? [])
          .map((o) => QuizOption.fromMap(Map<String, dynamic>.from(o)))
          .toList(),
      actionInstruction: m['actionInstruction'] ?? '',
      actionTip: m['actionTip'] ?? '',
      actionType: m['actionType'] ?? 'photo',
    );
  }
}

class JourneyModel {
  final String id;
  final String title;
  final String description;
  final String coverImageUrl;
  final String tag; // goal or interest label e.g. 'Weight Loss'
  final bool isActive;
  final int xpReward;
  final int ipReward;
  final List<JourneyStep> steps;
  final DateTime? createdAt;

  JourneyModel({
    this.id = '',
    required this.title,
    this.description = '',
    this.coverImageUrl = '',
    required this.tag,
    this.isActive = false,
    this.xpReward = 35,
    this.ipReward = 10,
    required this.steps,
    this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'title': title,
        'description': description,
        'coverImageUrl': coverImageUrl,
        'tag': tag,
        'isActive': isActive,
        'xpReward': xpReward,
        'ipReward': ipReward,
        'steps': steps.map((s) => s.toMap()).toList(),
        'createdAt': createdAt != null
            ? Timestamp.fromDate(createdAt!)
            : FieldValue.serverTimestamp(),
      };

  factory JourneyModel.fromFirestore(String id, Map<String, dynamic> data) =>
      JourneyModel(
        id: id,
        title: data['title'] ?? '',
        description: data['description'] ?? '',
        coverImageUrl: data['coverImageUrl'] ?? '',
        tag: data['tag'] ?? '',
        isActive: data['isActive'] ?? false,
        xpReward: data['xpReward'] ?? 35,
        ipReward: data['ipReward'] ?? 10,
        steps: (data['steps'] as List<dynamic>? ?? [])
            .map((s) => JourneyStep.fromMap(Map<String, dynamic>.from(s)))
            .toList(),
        createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      );

  JourneyModel copyWith({
    String? id,
    String? title,
    String? description,
    String? coverImageUrl,
    String? tag,
    bool? isActive,
    int? xpReward,
    int? ipReward,
    List<JourneyStep>? steps,
  }) =>
      JourneyModel(
        id: id ?? this.id,
        title: title ?? this.title,
        description: description ?? this.description,
        coverImageUrl: coverImageUrl ?? this.coverImageUrl,
        tag: tag ?? this.tag,
        isActive: isActive ?? this.isActive,
        xpReward: xpReward ?? this.xpReward,
        ipReward: ipReward ?? this.ipReward,
        steps: steps ?? this.steps,
        createdAt: createdAt,
      );
}
