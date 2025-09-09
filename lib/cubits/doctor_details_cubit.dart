import 'package:bloc/bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract class DoctorDetailsState {}

class DoctorDetailsInitial extends DoctorDetailsState {}

class DoctorDetailsLoading extends DoctorDetailsState {}

class DoctorDetailsLoaded extends DoctorDetailsState {
  final List<Map<String, dynamic>> schedules;
  DoctorDetailsLoaded({required this.schedules});
}

class DoctorDetailsError extends DoctorDetailsState {
  final String message;
  DoctorDetailsError(this.message);
}

class DoctorDetailsCubit extends Cubit<DoctorDetailsState> {
  DoctorDetailsCubit() : super(DoctorDetailsInitial());

  Future<void> fetchDoctorSchedules(String doctorId) async {
    try {
      FirebaseFirestore firestore = FirebaseFirestore.instance;
      String path = "doctors/$doctorId/schedules";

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
      emit(DoctorDetailsLoaded(schedules: schedules));
    } catch (e) {
      emit(DoctorDetailsError("Failed to fetch schedules: $e"));
    }
  }


}
