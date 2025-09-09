import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'calendar_cubit.dart';

// States
abstract class CoachCalendarState {}

class CoachCalendarInitial extends CoachCalendarState {}

class CoachCalendarLoading extends CoachCalendarState {}

class CoachBookedApptLoading extends CoachCalendarState {}

class CoachCalendarLoadSuccess extends CoachCalendarState {
  final DateTime selectedDate;
  final List<TimeSlot> timeSlots;

  CoachCalendarLoadSuccess({required this.selectedDate, required this.timeSlots});
}

class CoachCalendarLoadFailure extends CoachCalendarState {
  final String errorMessage;

  CoachCalendarLoadFailure(this.errorMessage);
}

// Cubit
class CoachCalendarCubit extends Cubit<CoachCalendarState> {
  CoachCalendarCubit() : super(CoachCalendarInitial());

   Future<void> loadTimeSlots({
    required String doctorId,
    required DateTime date,
  }) async {
    emit(CoachCalendarLoading());
    try {
      String dateString = date.toIso8601String();

      // Get reference to the schedule document for the selected date
      var scheduleRef = FirebaseFirestore.instance
          .collection("Coaches")
          .doc(doctorId)
          .collection("schedules")
          .doc(dateString);

      // Fetch the document
      var docSnapshot = await scheduleRef.get();

      if (docSnapshot.exists) {
        // Extract time slots from the document data
        List<dynamic> timeSlotsData = docSnapshot['timeSlots'] ?? [];

        // Map the data into a list of time slots with id, status, and timeRange
        List<TimeSlot> timeSlots = timeSlotsData.map((slot) {
          return TimeSlot(
            id: slot['id'] as String,
            timeRange: slot['timeRange'] as String,
            status: slot['status'] as String,
          );
        }).toList();

        // Emit the state with the time slots
        emit(CoachCalendarLoadSuccess(
          selectedDate: date,
          timeSlots: timeSlots,
        ));
      } else {
        // If no data exists, emit an empty list
        emit(CoachCalendarLoadSuccess(
          selectedDate: date,
          timeSlots: [],
        ));
      }
    } catch (e) {
      emit(CoachCalendarLoadFailure(e.toString()));
    }
  }

}

// class TimeSlot {
//   final String id;
//   final String timeRange;
//   final String status;

//   TimeSlot({
//     required this.id,
//     required this.timeRange,
//     required this.status,
//   });
// }
