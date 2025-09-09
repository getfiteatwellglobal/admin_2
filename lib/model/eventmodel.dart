import 'package:cloud_firestore/cloud_firestore.dart';

class Event {
  final String id;
  final String battleName;
  final String startTime;
  final String endTime;
  final String date;
  final String venue;
  final List? participants;

  Event(
      {required this.id,
      this.participants,
      required this.battleName,
      required this.startTime,
      required this.endTime,
      required this.date,
      required this.venue});

  factory Event.fromSnapshot(DocumentSnapshot snapshot) {
    return Event(
      id: snapshot.id,
      participants: snapshot["participants"] ?? [],
      battleName: snapshot['battleName'] as String,
      venue: snapshot['venue'] as String,
      date: snapshot['date'] as String,
      startTime: snapshot['startTime'] as String,
      endTime: snapshot['endTime'] as String,
    );
  }
}
