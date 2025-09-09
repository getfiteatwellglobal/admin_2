import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:meta/meta.dart';

@immutable
abstract class DailyPollState {}

class DailyPollInitial extends DailyPollState {}

class DailyPollLoading extends DailyPollState {}

class DailyPollLoaded extends DailyPollState {
  final DocumentSnapshot pollDoc;
  final Map<String, dynamic> pollData;
  final int totalVotes;
  DailyPollLoaded(this.pollDoc, this.pollData, this.totalVotes);
}

class DailyPollError extends DailyPollState {
  final String message;
  DailyPollError(this.message);
}

class DailyPollCubit extends Cubit<DailyPollState> {
  DailyPollCubit() : super(DailyPollInitial());

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String getTodayPollId() {
    final now = DateTime.now();
    return "coach_${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}";
  }

  Stream<DocumentSnapshot> getTodayPollStream() {
    return _firestore.collection("daily_polls").doc(getTodayPollId()).snapshots();
  }

Future<void> submitVote({
  required String userId,
  required String pollId,
  required int selectedIndex,
}) async {
  final pollDocRef = _firestore.collection("polls").doc(pollId);

  await _firestore.runTransaction((transaction) async {
    final snapshot = await transaction.get(pollDocRef);

    if (!snapshot.exists) {
      throw Exception("Poll not found");
    }

    final data = snapshot.data()!;
    final votes = List<int>.from(data['votes'] ?? []);
    final totalVotes = data['totalVotes'] ?? 0;
    final votedUsers = List<String>.from(data['votedUsers'] ?? []);

    if (votedUsers.contains(userId)) {
      throw Exception("User already voted");
    }

    votes[selectedIndex]++;
    votedUsers.add(userId);

    transaction.update(pollDocRef, {
      'votes': votes,
      'totalVotes': totalVotes + 1,
      'votedUsers': votedUsers,
    });
  });
}

  // Future<void> submitVote({
  //   required String pollId,
  //   required int selectedIndex,
  // }) async {
  //   try {
  //     final docRef = _firestore.collection("daily_polls").doc(pollId);
  //     await _firestore.runTransaction((transaction) async {
  //       final snapshot = await transaction.get(docRef);
  //
  //       if (!snapshot.exists) throw Exception("Poll not found");
  //
  //       final data = snapshot.data() as Map<String, dynamic>;
  //       List<dynamic> votes = data['votes'];
  //       int totalVotes = (data['totalVotes'] ?? 0) + 1;
  //
  //       votes[selectedIndex] = (votes[selectedIndex] ?? 0) + 1;
  //
  //       transaction.update(docRef, {
  //         "votes": votes,
  //         "totalVotes": totalVotes,
  //       });
  //     });
  //   } catch (e) {
  //     throw Exception("Failed to vote: $e");
  //   }
  // }


}
