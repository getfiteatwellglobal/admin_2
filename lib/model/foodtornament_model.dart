import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EventModel {
  final String eventID;
  final String creatorID;
  final String hostName;
  final String hostPhone;
  final String battleName;
  final String venue;
  final String judgePasscode;
  final String contestantPasscode;
  final String recipeName;
  final List<String> ingredients;
  final List<String> directions;
  final String? recipeImageUrl;
  final String? firstImageUrl; // Added for flayer images
  final String? secondImageUrl; // Added for flayer images
  final String platingScore;
  final String completionTimeScore;
  final String audienceVotesScore;
  final String ingredientUsageScore;
  final List<Map<String, dynamic>>? questions;
  final List<Map<String, dynamic>> internalJudges;
  final List<Map<String, dynamic>> internalContestants;
  final List<Map<String, dynamic>> externalJudges;
  final List<Map<String, dynamic>> externalContestants;
  final DateTime createdAt;
  final bool isCurrentUserContestant;
  final bool isCurrentUserJudge; // Added field for judge status

  EventModel({
    required this.eventID,
    required this.creatorID,
    required this.hostName,
    required this.hostPhone,
    required this.battleName,
    required this.venue,
    required this.judgePasscode,
    required this.contestantPasscode,
    required this.recipeName,
    required this.ingredients,
    required this.directions,
    this.recipeImageUrl,
    this.firstImageUrl,
    this.secondImageUrl,
    required this.platingScore,
    required this.completionTimeScore,
    required this.audienceVotesScore,
    required this.ingredientUsageScore,
    required this.questions,
    required this.internalJudges,
    required this.internalContestants,
    required this.externalJudges,
    required this.externalContestants,
    required this.createdAt,
    this.isCurrentUserContestant = false,
    this.isCurrentUserJudge = false,
  });

  factory EventModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return EventModel(
      eventID: data['eventID'] ?? doc.id,
      creatorID: data['creatorID'],
      hostName: data['hostName'],
      hostPhone: data['hostPhone'],
      battleName: data['battleName'],
      venue: data['venue'],
      judgePasscode: data['judgePasscode'],
      contestantPasscode: data['contestantPasscode'],
      recipeName: data['recipeName'],
      ingredients: List<String>.from(data['ingredients'] ?? []),
      directions: List<String>.from(data['directions'] ?? []),
      recipeImageUrl: data['recipeImageUrl'],
      firstImageUrl: data['firstImageUrl'],
      secondImageUrl: data['secondImageUrl'],
      platingScore: data['platingScore'] ?? '0',
      completionTimeScore: data['completionTimeScore'] ?? '0',
      audienceVotesScore: data['audienceVotesScore'] ?? '0',
      ingredientUsageScore: data['ingredientUsageScore'] ?? '0',
      questions: data['questions'] != null
          ? List<Map<String, dynamic>>.from(data['questions'])
          : null,
      internalJudges: List<Map<String, dynamic>>.from(data['internal_judges'] ?? []),
      internalContestants: List<Map<String, dynamic>>.from(data['internal_contestants'] ?? []),
      externalJudges: List<Map<String, dynamic>>.from(data['external_judges'] ?? []),
      externalContestants: List<Map<String, dynamic>>.from(data['external_contestants'] ?? []),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'eventID': eventID,
      'creatorID': creatorID,
      'hostName': hostName,
      'hostPhone': hostPhone,
      'battleName': battleName,
      'venue': venue,
      'judgePasscode': judgePasscode,
      'contestantPasscode': contestantPasscode,
      'recipeName': recipeName,
      'ingredients': ingredients,
      'directions': directions,
      'recipeImageUrl': recipeImageUrl,
      'firstImageUrl': firstImageUrl,
      'secondImageUrl': secondImageUrl,
      'platingScore': platingScore,
      'completionTimeScore': completionTimeScore,
      'audienceVotesScore': audienceVotesScore,
      'ingredientUsageScore': ingredientUsageScore,
      'questions': questions,
      'internal_judges': internalJudges,
      'internal_contestants': internalContestants,
      'external_judges': externalJudges,
      'external_contestants': externalContestants,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  EventModel copyWith({
    String? eventID,
    String? creatorID,
    String? hostName,
    String? hostPhone,
    String? battleName,
    String? venue,
    String? judgePasscode,
    String? contestantPasscode,
    String? recipeName,
    List<String>? ingredients,
    List<String>? directions,
    String? recipeImageUrl,
    String? firstImageUrl,
    String? secondImageUrl,
    String? platingScore,
    String? completionTimeScore,
    String? audienceVotesScore,
    String? ingredientUsageScore,
    List<Map<String, dynamic>>? questions,
    List<Map<String, dynamic>>? internalJudges,
    List<Map<String, dynamic>>? internalContestants,
    List<Map<String, dynamic>>? externalJudges,
    List<Map<String, dynamic>>? externalContestants,
    DateTime? createdAt,
    bool? isCurrentUserContestant,
    bool? isCurrentUserJudge,
  }) {
    return EventModel(
      eventID: eventID ?? this.eventID,
      creatorID: creatorID ?? this.creatorID,
      hostName: hostName ?? this.hostName,
      hostPhone: hostPhone ?? this.hostPhone,
      battleName: battleName ?? this.battleName,
      venue: venue ?? this.venue,
      judgePasscode: judgePasscode ?? this.judgePasscode,
      contestantPasscode: contestantPasscode ?? this.contestantPasscode,
      recipeName: recipeName ?? this.recipeName,
      ingredients: ingredients ?? this.ingredients,
      directions: directions ?? this.directions,
      recipeImageUrl: recipeImageUrl ?? this.recipeImageUrl,
      firstImageUrl: firstImageUrl ?? this.firstImageUrl,
      secondImageUrl: secondImageUrl ?? this.secondImageUrl,
      platingScore: platingScore ?? this.platingScore,
      completionTimeScore: completionTimeScore ?? this.completionTimeScore,
      audienceVotesScore: audienceVotesScore ?? this.audienceVotesScore,
      ingredientUsageScore: ingredientUsageScore ?? this.ingredientUsageScore,
      questions: questions ?? this.questions,
      internalJudges: internalJudges ?? this.internalJudges,
      internalContestants: internalContestants ?? this.internalContestants,
      externalJudges: externalJudges ?? this.externalJudges,
      externalContestants: externalContestants ?? this.externalContestants,
      createdAt: createdAt ?? this.createdAt,
      isCurrentUserContestant:
          isCurrentUserContestant ?? this.isCurrentUserContestant,
      isCurrentUserJudge: isCurrentUserJudge ?? this.isCurrentUserJudge,
    );
  }

  // Helper method to get challenge description
  String getChallengeDescription() {
    return 'Prepare $recipeName using the provided ingredients and follow the directions carefully. '
        'Judging will be based on: Plating ($platingScore%), Completion Time ($completionTimeScore%), '
        'Audience Votes ($audienceVotesScore%), and Ingredient Usage ($ingredientUsageScore%).';
  }
}

// Enhanced getEvents function with phone number verification
Stream<List<EventModel>> getEvents() {
  final currentUser = FirebaseAuth.instance.currentUser;
  if (currentUser == null) {
    return Stream.value([]); // Return empty stream if not logged in
  }

  return FirebaseFirestore.instance
      .collection('events')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .asyncMap((snapshot) async {
    final currentUserPhone = currentUser.phoneNumber ?? '';
    final currentUserName = currentUser.displayName ?? '';

    return await Future.wait(snapshot.docs.map((doc) async {
      final event = EventModel.fromFirestore(doc);

      // Check if current user is a contestant (by name and phone if available)
      final isContestant = event.internalContestants.any((contestant) {
        final nameMatch = contestant['name'] == currentUserName;
        final phoneMatch = contestant['phone']?.toString() == currentUserPhone;
        return currentUserPhone.isNotEmpty
            ? (nameMatch && phoneMatch)
            : nameMatch;
      });

      // Check if current user is a judge (by name and phone if available)
      final isJudge = event.internalJudges.any((judge) {
        final nameMatch = judge['name'] == currentUserName;
        final phoneMatch = judge['phone']?.toString() == currentUserPhone;
        return currentUserPhone.isNotEmpty
            ? (nameMatch && phoneMatch)
            : nameMatch;
      });

      return event.copyWith(
        isCurrentUserContestant: isContestant,
        isCurrentUserJudge: isJudge,
      );
    }));
  });
}
