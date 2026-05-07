import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String? phone;
  final String role;
  final String? picture;
  final String? birthdate;
  final String? gender;
  final double? height;
  final double? weight;
  final List<Map<String, dynamic>>? notes;
  final List<Map<String, dynamic>>? colorHistory;
  List<String>? dietaryPreferences;
  final String? city;
  final String? coins;
  final String? occupation;
  String? ethnicity;
  String? universityName;
  String? fcmToken;
  String? reminderNote;
  String? assignTo;
  String? assignedName;
  String? assignedRole;

  UserModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.phone,
    required this.role,
    this.picture,
    this.birthdate,
    this.gender,
    this.height,
    this.weight,
    this.notes,
    this.colorHistory,
    this.dietaryPreferences,
    this.city,
    this.coins,
    this.occupation,
    this.ethnicity,
    this.universityName,
    this.fcmToken,
    this.reminderNote,
    this.assignTo,
    this.assignedName,
    this.assignedRole,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      id: doc.id,
      firstName: data['firstName'] ?? '',
      lastName: data['lastName'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'],
      role: data['role'] ?? 'user',
      picture: data['photoUrl'],
      birthdate: data['birthdate'],
      gender: data['gender'],
      height: (data['height'] as num?)?.toDouble(),
      weight: (data['weight'] as num?)?.toDouble(),
      notes: (data['notes'] as List?)?.cast<Map<String, dynamic>>(),
      colorHistory: (data['colorHistory'] as List?)?.cast<Map<String, dynamic>>(),
      dietaryPreferences: (data['dietaryPreferences'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList(),
      city: data['city'],
      coins: data['total_coins'].toString() ?? '0',
      occupation: data['employmentStatus'] as String?,
      ethnicity: data['ethnicity'] as String?,
      universityName: data['universityName'] as String?,
      fcmToken: data['fcmtoken'] as String?,
      reminderNote: data['reminderNote'] as String?,
      assignTo: data['assignTo'] as String?,
      assignedName: data['assignedName'] as String?,
      assignedRole: data['assignedRole'] as String?,
    );
  }
}
