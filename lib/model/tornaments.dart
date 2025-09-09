import 'package:cloud_firestore/cloud_firestore.dart';

class TornamentsModel {
  final String id;
  final String battleName;
  final Timestamp competitionStartTime; // Changed to Timestamp
  final String contestantPasscode;
  final Timestamp date; // Firestore Timestamp
  final String endTime; // String representation
  final String creatorId;
  final String eventId;
  final String firstImageUrl; 
  final String secondImageUrl; 
  final String judgePasscode;
  final bool isCompetitionStarted;
  final List<Map<String, dynamic>> participants; 
  final String correctAnswer; 
  final String startTime; // String representation
  final String venue;

  TornamentsModel({
    required this.id,
    required this.battleName,
    required this.competitionStartTime, // Changed to Timestamp
    required this.contestantPasscode,
    required this.date,
    required this.endTime,
    required this.creatorId,
    required this.eventId,
    required this.firstImageUrl,
    required this.secondImageUrl,
    required this.judgePasscode,
    this.isCompetitionStarted = false,
    required this.participants,
    required this.correctAnswer,
    required this.startTime,
    required this.venue,
  });

  factory TornamentsModel.fromFirestore(String id, Map<String, dynamic> data) {
    return TornamentsModel(
      id: id,
      battleName: data['battleName'] ?? '',
      competitionStartTime: data['competitionStartTime'] is Timestamp ? data['competitionStartTime'] : Timestamp.now(), // Use Timestamp
      contestantPasscode: data['contestantPasscode'] ?? '',
      date: data['date'] is Timestamp ? data['date'] : Timestamp.now(),
      endTime: data['endTime'] ?? '',
      creatorId: data['creatorId'] ?? '',
      eventId: data['eventId'] ?? '',
      firstImageUrl: data['firstImageUrl'] ?? '',
      secondImageUrl: data['secondImageUrl'] ?? '',
      judgePasscode: data['judgePasscode'] ?? '',
      isCompetitionStarted: data['isCompetitionStarted'] ?? false,
      participants: List<Map<String, dynamic>>.from(data['participants'] ?? []),
      correctAnswer: data['correctAnswer'] ?? '',
      startTime: data['startTime'] ?? '',
      venue: data['venue'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'battleName': battleName,
      'competitionStartTime': competitionStartTime, // Store as Timestamp
      'contestantPasscode': contestantPasscode,
      'date': date,
      'endTime': endTime,
      'creatorId': creatorId,
      'eventId': eventId,
      'firstImageUrl': firstImageUrl,
      'secondImageUrl': secondImageUrl,
      'judgePasscode': judgePasscode,
      'isCompetitionStarted': isCompetitionStarted,
      'participants': participants,
      'correctAnswer': correctAnswer,
      'startTime': startTime,
      'venue': venue,
    };
  }
}