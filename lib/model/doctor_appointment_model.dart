import 'package:cloud_firestore/cloud_firestore.dart';

class AppointmentModel {
  final String? id;
  final String patientId;
  final String doctorId;
  final String patientName;
  final String doctorName;
  final DateTime createdAt;
  final String status; // 'pending', 'confirmed', 'cancelled'
  final String? message;

  AppointmentModel({
    this.id,
    required this.patientId,
    required this.doctorId,
    required this.patientName,
    required this.doctorName,
    required this.createdAt,
    this.status = 'pending',
    this.message,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'patientId': patientId,
      'doctorId': doctorId,
      'patientName': patientName,
      'doctorName': doctorName,
      'createdAt': Timestamp.fromDate(createdAt),
      'status': status,
      'message': message,
    };
  }

  factory AppointmentModel.fromMap(Map<String, dynamic> map) {
    return AppointmentModel(
      id: map['id'] ?? '',
      patientId: map['patientId'],
      doctorId: map['doctorId'],
      patientName: map['patientName'],
      doctorName: map['doctorName'],
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      status: map['status'],
      message: map['message'],
    );
  }
}