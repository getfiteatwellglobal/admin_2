import 'package:bloc/bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract class DoctorsState {}

class DoctorsInitial extends DoctorsState {}

class DoctorsLoading extends DoctorsState {}

class DoctorsLoaded extends DoctorsState {
  final List<DoctorModel> doctors;
  final List<DoctorModel> filteredDoctors;

  DoctorsLoaded(this.doctors, {List<DoctorModel>? filtered})
      : filteredDoctors = filtered ?? doctors;
}

class DoctorsError extends DoctorsState {
  final String message;
  DoctorsError(this.message);
}

class DoctorsCubit extends Cubit<DoctorsState> {
  DoctorsCubit() : super(DoctorsInitial());

  List<DoctorModel> _allDoctors = [];

  void fetchDoctors() async {
    emit(DoctorsLoading());
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('role', isEqualTo: 'Practitioner')
          .get();

      _allDoctors =
          snapshot.docs.map((doc) => DoctorModel.fromMap(doc.data(), doc.id)).toList();
      emit(DoctorsLoaded(_allDoctors));
    } catch (e) {
      emit(DoctorsError("Failed to fetch doctors: ${e.toString()}"));
    }
  }

  void searchDoctors(String query) {
    if (state is! DoctorsLoaded) return;

    final List<DoctorModel> filtered = query.isEmpty
        ? _allDoctors
        : _allDoctors
            .where((doctor) =>
                doctor.firstName.toLowerCase().contains(query.toLowerCase()) ||
                doctor.lastName.toLowerCase().contains(query.toLowerCase()) ||
                doctor.practitionerType.toLowerCase().contains(query.toLowerCase()) ||
                doctor.city.toLowerCase().contains(query.toLowerCase()))
        .toList();

    emit(DoctorsLoaded(_allDoctors, filtered: filtered));
  }
}


class DoctorModel {
  final String firstName;
  final String lastName;
  final String email;
  final String gender;
  final String birthdate;
  final String city;
  final String phone;
  final String employmentStatus;
  final String ethnicity;
  final num height;
  final List<String> dietaryPreferences;
  final String role;
  final String id;
  final String practitionerType;

  DoctorModel({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.gender,
    required this.birthdate,
    required this.city,
    required this.phone,
    required this.employmentStatus,
    required this.ethnicity,
    required this.height,
    required this.dietaryPreferences,
    required this.role,
    required this.id,
    required this.practitionerType,
  });

  // Factory method to create an instance from Firestore data
  factory DoctorModel.fromMap(Map<String, dynamic> data, String docId,) {
    return DoctorModel(
      firstName: data['firstName'] ?? '',
      lastName: data['lastName'] ?? '',
      email: data['email'] ?? '',
      gender: data['gender'] ?? '',
      birthdate: data['birthdate'] ?? '',
      city: data['city'] ?? '',
      phone: data['phone'] ?? '',
      employmentStatus: data['employmentStatus'] ?? '',
      ethnicity: data['ethnicity'] ?? '',
      height: data['height'] ?? 0,
      dietaryPreferences: List<String>.from(data['dietaryPreferences'] ?? []),
      role: data['role'] ?? 0,
      id: docId,
      practitionerType: data['practitionerType'] ?? '',
    );
  }

  // Convert object to a map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'gender': gender,
      'birthdate': birthdate,
      'city': city,
      'phone': phone,
      'employmentStatus': employmentStatus,
      'ethnicity': ethnicity,
      'height': height,
      'dietaryPreferences': dietaryPreferences,
      'role': role,
      'practitionerType': practitionerType,
    };
  }
}
