import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// 📌 STATES
abstract class CoachBookedAppointmentsState {}

class CoachBookedAppointmentsInitial extends CoachBookedAppointmentsState {}

class CoachBookedAppointmentsLoading extends CoachBookedAppointmentsState {}

class CoachBookedAppointmentsLoadSuccess extends CoachBookedAppointmentsState {
  final List<CoachBookedAppointment> bookedAppointments;

 CoachBookedAppointmentsLoadSuccess({required this.bookedAppointments});
}

class CoachBookedAppointmentsLoadFailure extends CoachBookedAppointmentsState {
  final String errorMessage;

 CoachBookedAppointmentsLoadFailure(this.errorMessage);
}

// 📌 MODELS
class CoachBookedAppointment {
  final String doctorId;
  final DateTime date;
  final String timeRange;
  final String appointmentId;
  final String username;
  final String location;

  CoachBookedAppointment({
    required this.doctorId,
    required this.date,
    required this.timeRange,
    required this.appointmentId,
    required this.username,
    required this.location,
  });

  factory CoachBookedAppointment.fromMap(
    Map<String, dynamic> data, String doctorId, DateTime date, String username, String location) {
  return CoachBookedAppointment(
    doctorId: doctorId,
    date: date,
    timeRange: data['timeRange'] ?? '',
    appointmentId: data['id'] ?? '',
    username: username,
    location: location,
  );
}
// factory BookedAppointment.fromMap(Map<String, dynamic> data, String doctorId,
//       DateTime date, String username, String location) {
//     return BookedAppointment(
//       doctorId: doctorId,
//       date: date,
//       timeRange: data['timeRange'] as String,
//       appointmentId: data['id'] as String,
//       username: data['username'] != null ? data['username'] as String : "",
//       location: data['location'] as String,
//     );
//   }
}

// 📌 CUBIT
class CoachBookedAppointmentsCubit extends Cubit<CoachBookedAppointmentsState> {
  CoachBookedAppointmentsCubit() : super(CoachBookedAppointmentsInitial());

  // 🔹 Function to Fetch All Booked Appointments for a Doctor
  Future<void> loadBookedAppointments(String coachId) async {
    emit(CoachBookedAppointmentsLoading());

    try {
      var schedulesRef = FirebaseFirestore.instance
          .collection("Coaches")
          .doc(coachId)
          .collection("schedules");

      var querySnapshot = await schedulesRef.get();

      List<CoachBookedAppointment> bookedAppointments = [];

      for (var doc in querySnapshot.docs) {
        DateTime date = DateTime.parse(doc.id); // Parse the date from doc ID
        List<dynamic> timeSlotsData = doc['timeSlots'] ?? [];

        for (var slot in timeSlotsData) {
          if (slot['status'] == 'unavailable') {
            for (var slot in timeSlotsData) {
              if (slot['status'] == 'unavailable') {
                final username = slot.containsKey("username")
                    ? slot["username"] as String
                    : "";
                final location = slot.containsKey("location")
                    ? slot["location"] as String
                    : "";

                bookedAppointments.add(CoachBookedAppointment.fromMap(
                  slot,
                  coachId,
                  date,
                  username,
                  location,
                ));
              }
            }
          }
        }
      }

      emit(CoachBookedAppointmentsLoadSuccess(
          bookedAppointments: bookedAppointments));
    } catch (e) {
      emit(CoachBookedAppointmentsLoadFailure(e.toString()));
    }
  }
}
