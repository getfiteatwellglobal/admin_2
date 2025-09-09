import 'package:bloc/bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract class CoachDetailsState {}

class CoachDetailsInitial extends CoachDetailsState {}

class CoachDetailsLoading extends CoachDetailsState {}

class CoachDetailsLoaded extends CoachDetailsState {
  final List<Map<String, dynamic>> schedules;
  CoachDetailsLoaded({required this.schedules});
}

class CoachDetailsError extends CoachDetailsState {
  final String message;
  CoachDetailsError(this.message);
}

class CoachDetailsCubit extends Cubit<CoachDetailsState> {
  CoachDetailsCubit() : super(CoachDetailsInitial());

  Future<void> fetchCoachSchedules(String coachId) async {
    try {
      FirebaseFirestore firestore = FirebaseFirestore.instance;
      String path = "Coaches/$coachId/schedules";

      // Fetch all schedule documents (which are date-based)
      QuerySnapshot schedulesSnapshot = await firestore.collection(path).get();

      print("Schedules doc length: ${schedulesSnapshot.docs.length}");

      List<Map<String, dynamic>> schedules = [];

      // Loop through each schedule document (which represents a specific date)
      for (var scheduleDoc in schedulesSnapshot.docs) {
        String scheduleId =
            scheduleDoc.id; // This is the date (e.g., 2025-03-27)

        // Access the timeSlots array directly from the schedule document
        List<dynamic> timeSlotsData = scheduleDoc['timeSlots'] ?? [];

        // Convert the timeSlots data into a list of maps with id, timeRange, and status
        List<Map<String, dynamic>> timeSlots = timeSlotsData.map((slot) {
          return {
            "id": slot['id'], // Assuming 'id' is stored inside each slot
            "timeRange": slot['timeRange'],
            "status": slot['status'],
          };
        }).toList();

        // Add the schedule (date) and the associated time slots to the list
        schedules.add({
          "date":
              scheduleId, // Convert the scheduleId (date string) to DateTime
          "timeSlots": timeSlots,
        });
      }

      // Emit the data to the UI
      emit(CoachDetailsLoaded(schedules: schedules));
    } catch (e) {
      emit(CoachDetailsError("Failed to fetch schedules: $e"));
    }
  }
}