import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// 📌 STATES
abstract class BookedAppointmentsState {}

class BookedAppointmentsInitial extends BookedAppointmentsState {}

class BookedAppointmentsLoading extends BookedAppointmentsState {}

class BookedAppointmentsLoadSuccess extends BookedAppointmentsState {
  final List<BookedAppointment> bookedAppointments;

  BookedAppointmentsLoadSuccess({required this.bookedAppointments});
}

class BookedAppointmentsLoadFailure extends BookedAppointmentsState {
  final String errorMessage;

  BookedAppointmentsLoadFailure(this.errorMessage);
}

// 📌 MODELS
class BookedAppointment {
  final String doctorId;
  final DateTime date;
  final String timeRange;
  final String appointmentId;
  final String username;
  final String location;

  BookedAppointment({
    required this.doctorId,
    required this.date,
    required this.timeRange,
    required this.appointmentId,
    required this.username,
    required this.location,
  });

  factory BookedAppointment.fromMap(
    Map<String, dynamic> data, String doctorId, DateTime date, String username, String location) {
  return BookedAppointment(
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
class BookedAppointmentsCubit extends Cubit<BookedAppointmentsState> {
  BookedAppointmentsCubit() : super(BookedAppointmentsInitial());

  // 🔹 Function to Fetch All Booked Appointments for a Doctor
  Future<void> loadBookedAppointments(String doctorId) async {
    emit(BookedAppointmentsLoading());

    try {
      var schedulesRef = FirebaseFirestore.instance
          .collection("doctors")
          .doc(doctorId)
          .collection("schedules");

      var querySnapshot = await schedulesRef.get();

      List<BookedAppointment> bookedAppointments = [];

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

                bookedAppointments.add(BookedAppointment.fromMap(
                  slot,
                  doctorId,
                  date,
                  username,
                  location,
                ));
              }
            }
          }
        }
      }

      emit(BookedAppointmentsLoadSuccess(
          bookedAppointments: bookedAppointments));
    } catch (e) {
      emit(BookedAppointmentsLoadFailure(e.toString()));
    }
  }
}
