import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract class CreatePollState {}

class CreatePollInitial extends CreatePollState {}

class CreatePollLoading extends CreatePollState {}

class CreatePollSuccess extends CreatePollState {
  final String message;
  CreatePollSuccess({required this.message});
}

class CreatePollError extends CreatePollState {
  final String error;
  CreatePollError(this.error);
}

/// ----- Bloc Cubit -----
class CreatePollCubit extends Cubit<CreatePollState> {
  CreatePollCubit() : super(CreatePollInitial());

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String getTodayDateKey() {
    final now = DateTime.now();
    return "$now";
    // return "${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}";
  }

  Future<void> createOrUpdatePoll({
    required String groupId,
    required String categoryId,
    required String categoryName,
    required String question,
    required List<String> options,
  }) async {
    try {
      emit(CreatePollLoading());

      final todayKey = getTodayDateKey();
      final pollId = "${categoryId}_$todayKey";

      final pollData = {
        "pollId": pollId,
        "groupId": groupId,
        "categoryId": categoryId,
        "categoryName": categoryName,
        "question": question,
        "options": options,
        "votes": List.filled(options.length, 0),
        "totalVotes": 0,
        "timestamp": FieldValue.serverTimestamp(),
        "dateKey": todayKey,
        'expireAt': Timestamp.fromDate(
          DateTime.now().add(Duration(days: 10)), // auto-delete after 10 days
        ),
      };

      await _firestore.collection("daily_polls").doc(pollId).set(pollData);

      emit(CreatePollSuccess(message: "Poll created successfully."));
    } catch (e) {
      emit(CreatePollError("Failed to create poll: $e"));
    }
  }
}
