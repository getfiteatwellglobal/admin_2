import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// States
abstract class CalendarState {}

class CalendarInitial extends CalendarState {}

class CalendarLoading extends CalendarState {}

class BookedApptLoading extends CalendarState {}

class CalendarLoadSuccess extends CalendarState {
  final DateTime selectedDate;
  final List<TimeSlot> timeSlots; // List of time slots for selected date

  CalendarLoadSuccess({required this.selectedDate, required this.timeSlots});
}

class CalendarLoadFailure extends CalendarState {
  final String errorMessage;

  CalendarLoadFailure(this.errorMessage);
}

// Cubit
class CalendarCubit extends Cubit<CalendarState> {
  CalendarCubit() : super(CalendarInitial());

  Future<void> loadTimeSlots({
    required String doctorId,
    required DateTime date,
  }) async {
    emit(CalendarLoading());
    try {
      String dateString = date.toIso8601String();

      // Get reference to the schedule document for the selected date
      var scheduleRef = FirebaseFirestore.instance
          .collection("doctors")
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
        emit(CalendarLoadSuccess(
          selectedDate: date,
          timeSlots: timeSlots,
        ));
      } else {
        // If no data exists, emit an empty list
        emit(CalendarLoadSuccess(
          selectedDate: date,
          timeSlots: [],
        ));
      }
    } catch (e) {
      emit(CalendarLoadFailure(e.toString()));
    }
  }

}

class TimeSlot {
  final String id;
  final String timeRange;
  final String status;

  TimeSlot({
    required this.id,
    required this.timeRange,
    required this.status,
  });
}
