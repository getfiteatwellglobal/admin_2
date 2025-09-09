import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../cubits/coach_detail_cubit.dart';
import '../cubits/doctor_details_cubit.dart';

class CoachBookAppointmentScreen extends StatefulWidget {
  final String coachId;

  const CoachBookAppointmentScreen({super.key, required this.coachId});

  @override
  State<CoachBookAppointmentScreen> createState() =>
      _CoachBookAppointmentScreenState();
}

class _CoachBookAppointmentScreenState
    extends State<CoachBookAppointmentScreen> {
  Map<String, dynamic>? userData = {};
  String? firstName;
  String? lastName;
  String? city;

  @override
  void initState() {
    super.initState();
    getData();
    context.read<CoachDetailsCubit>().fetchCoachSchedules(widget.coachId);
  }

  getData() async {
    userData = await _getUserRole();
    firstName = userData!["firstName"];
    city = userData!["city"];
    lastName = userData!["lastName"];
    print(userData!["lastName"]);
  }

  Future<Map<String, dynamic>?> _getUserRole() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      if (doc.exists) {
        final data = doc.data();
        if (data != null && data['role'] != null) {
          return data;
        }
      }
    }
    return null;
  }

  void _confirmAppointment(String scheduleId, String timeSlotId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Confirm Appointment"),
          content: Text("Do you want to confirm this appointment?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                await _updateTimeSlotStatus(scheduleId, timeSlotId);
                Navigator.pop(context);
              },
              child: Text("Confirm"),
            ),
          ],
        );
      },
    );
  }

  Future<void> _updateTimeSlotStatus(
      String scheduleId, String timeSlotId) async {
    try {
      FirebaseFirestore firestore = FirebaseFirestore.instance;
      DocumentReference scheduleRef = firestore
          .collection("Coaches")
          .doc(widget.coachId)
          .collection("schedules")
          .doc(scheduleId);

      DocumentSnapshot scheduleDoc = await scheduleRef.get();

      if (scheduleDoc.exists) {
        List<dynamic> timeSlots = List.from(scheduleDoc['timeSlots'] ?? []);

        for (var slot in timeSlots) {
          if (slot['id'] == timeSlotId) {
            slot['status'] = "unavailable";
            slot['username'] = "$firstName $lastName";
            slot['location'] = city;
            break;
          }
        }

        await scheduleRef.update({"timeSlots": timeSlots});
        context.read<CoachDetailsCubit>().fetchCoachSchedules(widget.coachId);
      }
    } catch (e) {
      print("Error updating time slot: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Book Appointment")),
      body: BlocBuilder<CoachDetailsCubit, CoachDetailsState>(
        builder: (context, state) {
          if (state is CoachDetailsLoading) {
            return Center(child: CircularProgressIndicator());
          } else if (state is CoachDetailsLoaded) {
            var schedules = state.schedules;

            return ListView.builder(
              itemCount: schedules.length,
              itemBuilder: (context, index) {
                var schedule = schedules[index];
                DateTime date = DateTime.parse(schedule['date']);

                // Format the date for display
                String formattedDate =
                    DateFormat('EEEE, MMMM dd, yyyy').format(date);

                List<Map<String, dynamic>> timeSlots = schedule['timeSlots'];

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        formattedDate,
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                    ...List.generate(timeSlots.length, (index) {
                      var timeSlot = timeSlots[index];
                      return Card(
                        child: ListTile(
                          title: Text(
                              "Time: ${timeSlot['timeRange'] ?? 'No Time Range'}"),
                          subtitle: Text(
                              "Status: ${timeSlot['status'] ?? 'Unknown'}"),
                          trailing: timeSlot['status'] == "available"
                              ? ElevatedButton(
                                  onPressed: () {
                                    _confirmAppointment(
                                        schedule['date'], timeSlot['id']);
                                  },
                                  child: Text("Book"),
                                )
                              : Text("Booked",
                                  style: TextStyle(color: Colors.red)),
                        ),
                      );
                    }),
                    Divider(),
                  ],
                );
              },
            );
          } else if (state is CoachDetailsError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(state.message),
                  SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      context
                          .read<DoctorDetailsCubit>()
                          .fetchDoctorSchedules(widget.coachId);
                    },
                    child: Text("Retry"),
                  ),
                ],
              ),
            );
          }
          return Center(child: Text("Fetching schedules..."));
        },
      ),
    );
  }
}
