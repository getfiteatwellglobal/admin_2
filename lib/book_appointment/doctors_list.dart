import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

import '../cubits/doctors_list_cubit.dart';
import '../model/doctor_appointment_model.dart';
import '../notification/notification.dart';

class DoctorsList extends StatefulWidget {
  final String firstname;
  final String lastName;
  const DoctorsList({super.key, required this.firstname, required this.lastName});

  @override
  State<DoctorsList> createState() => _DoctorsListState();
}

class _DoctorsListState extends State<DoctorsList> {
  final TextEditingController _searchController = TextEditingController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String? _currentUserId;

  @override
  void initState() {
    super.initState();
    _currentUserId = FirebaseAuth.instance.currentUser?.uid;
    context.read<DoctorsCubit>().fetchDoctors();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Widget _buildAppointmentStatus(String doctorId) {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore
          .collection('doctor_appointments')
          .where('patientId', isEqualTo: _currentUserId)
          .where('doctorId', isEqualTo: doctorId)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const SizedBox.shrink();
        }

        final appointment = snapshot.data!.docs.first;
        final status = appointment['status'] ?? 'pending';

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: _getStatusColor(status),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            status.toUpperCase(),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        );
      },
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  Future<void> _createAppointment({
    required BuildContext context,
    required DoctorModel doctor,
    required String patientId,
    required String patientName,
    String? message,
  }) async {
    try {
      final docRef = FirebaseFirestore.instance
          .collection('doctor_appointments')
          .doc(); // Generate document reference first

      final appointment = AppointmentModel(
        id: docRef.id, // Use the generated ID
        patientId: patientId,
        doctorId: doctor.id,
        patientName: patientName,
        doctorName: "${doctor.firstName} ${doctor.lastName}",
        createdAt: DateTime.now(),
        message: message,
      );

      await docRef.set(appointment.toMap());

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Appointment booked successfully!")),
      );

      final notificationService = NotificationService();

      // After successfully assigning a task:
      await notificationService.sendTaskNotification(
        userId: doctor.id, // The doctor receiving the appointment
        title: 'New Appointment Request',
        body: '$patientName has been requested appointment',
        taskId: docRef.id,
        senderId: FirebaseAuth.instance.currentUser!.uid,
        senderType: 'user', // or 'coach'
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to book appointment: ${e.toString()}")),
      );
    }
  }

  void _showBookingDialog(BuildContext context, DoctorModel doctor) {
    final TextEditingController messageController = TextEditingController();
    final currentUser = FirebaseAuth.instance.currentUser;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Book Appointment"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Confirm appointment with Dr. ${doctor.firstName} ${doctor.lastName}?",style: TextStyle(fontSize: 18),),
            const SizedBox(height: 16),
            TextField(
              controller: messageController,
              decoration: const InputDecoration(
                labelText: "Message (optional)",
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              if (currentUser == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Please login first")),
                );
                return;
              }

              await _createAppointment(
                context: context,
                doctor: doctor,
                patientId: currentUser.uid,
                patientName: "${widget.firstname} ${widget.lastName}",
                message: messageController.text,
              );
              Navigator.pop(context);
            },
            child: const Text("Confirm"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Practitioner")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              onChanged: (query) => context.read<DoctorsCubit>().searchDoctors(query),
              decoration: InputDecoration(
                labelText: "Search by Name, Specialty or Location",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
          Expanded(
            child: BlocBuilder<DoctorsCubit, DoctorsState>(
              builder: (context, state) {
                if (state is DoctorsLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is DoctorsLoaded) {
                  final doctors = state.filteredDoctors;

                  if (doctors.isEmpty) {
                    return const Center(child: Text("No doctors found."));
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.all(8),
                    itemCount: doctors.length,
                    separatorBuilder: (_, __) => const Divider(),
                    itemBuilder: (context, index) {
                      final doctor = doctors[index];
                      return Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.blueAccent,
                            child: Text(doctor.firstName[0]),
                          ),
                          title: Text(
                            "${doctor.firstName} ${doctor.lastName}",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(doctor.practitionerType),
                              Text(doctor.city),
                              const SizedBox(height: 4),
                              _buildAppointmentStatus(doctor.id),
                            ],
                          ),
                          trailing: const Icon(Icons.arrow_forward_ios),
                          onTap: () => _showBookingDialog(context, doctor),
                        ),
                      );
                    },
                  );
                } else if (state is DoctorsError) {
                  return Center(child: Text("Error: ${state.message}"));
                }
                return const Center(child: Text("No doctors found."));
              },
            ),
          ),
        ],
      ),
    );
  }
}
