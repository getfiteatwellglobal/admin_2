import 'package:bloc/bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract class CoachState {}

class CoachInitial extends CoachState {}

class CoachLoading extends CoachState {}

class CoachLoaded extends CoachState {
  final List<CoachModel> coach;
  final List<CoachModel> filteredCoach;

  CoachLoaded(this.coach, {List<CoachModel>? filtered})
      : filteredCoach = filtered ?? coach;
}

class CoachError extends CoachState {
  final String message;
  CoachError(this.message);
}

class CoachCubit extends Cubit<CoachState> {
  CoachCubit() : super(CoachInitial());

  List<CoachModel> _allCoach = [];

  void fetchCoach() async {
    emit(CoachLoading());
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('role', isEqualTo: 'Coach')
          .get();

      _allCoach =
          snapshot.docs.map((doc) => CoachModel.fromMap(doc.data(), doc.id)).toList();
      emit(CoachLoaded(_allCoach));
    } catch (e) {
      emit(CoachError("Failed to fetch Coach: ${e.toString()}"));
    }
  }

  void searchCoach(String query) {
    if (state is! CoachLoaded) return;

    final List<CoachModel> filtered = query.isEmpty
        ? _allCoach
        : _allCoach
            .where((doctor) =>
                doctor.firstName.toLowerCase().contains(query.toLowerCase()) ||
                doctor.lastName.toLowerCase().contains(query.toLowerCase()))
            .toList();

    emit(CoachLoaded(_allCoach, filtered: filtered));
  }
}


class CoachModel {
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
  final String coachService;

  CoachModel({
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
    required this.coachService,
  });

  // Factory method to create an instance from Firestore data
  factory CoachModel.fromMap(Map<String, dynamic> data, String docId,) {
    return CoachModel(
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
      coachService: data['coachService'] ?? '',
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
      'coachService' : coachService,
    };
  }
}
