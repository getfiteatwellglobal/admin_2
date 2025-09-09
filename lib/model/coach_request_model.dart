// coach_request_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class CoachRequest {
  final String id;
  final String userId;
  final String coachId;
  final String userName;
  final String userEmail;
  final bool shareProfileInfo;
  final List<String> servicesNeeded;
  final String sessionsPerWeek;
  final String budgetPerSession;
  final String specialStatus;
  final String notes;
  final String status; // 'requested', 'accepted', 'rejected'
  final DateTime createdAt;

  CoachRequest({
    required this.id,
    required this.userId,
    required this.coachId,
    required this.userName,
    required this.userEmail,
    required this.shareProfileInfo,
    required this.servicesNeeded,
    required this.sessionsPerWeek,
    required this.budgetPerSession,
    required this.specialStatus,
    required this.notes,
    this.status = 'requested',
    required this.createdAt,
  });

  factory CoachRequest.fromMap(Map<String, dynamic> data, String id) {
    return CoachRequest(
      id: id,
      userId: data['userId'] ?? '',
      coachId: data['coachId'] ?? '',
      userName: data['userName'] ?? '',
      userEmail: data['userEmail'] ?? '',
      shareProfileInfo: data['shareProfileInfo'] ?? false,
      servicesNeeded: List<String>.from(data['servicesNeeded'] ?? []),
      sessionsPerWeek: data['sessionsPerWeek'] ?? '',
      budgetPerSession: data['budgetPerSession'] ?? '',
      specialStatus: data['specialStatus'] ?? '',
      notes: data['notes'] ?? '',
      status: data['status'] ?? 'requested',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'coachId': coachId,
      'userName': userName,
      'userEmail': userEmail,
      'shareProfileInfo': shareProfileInfo,
      'servicesNeeded': servicesNeeded,
      'sessionsPerWeek': sessionsPerWeek,
      'budgetPerSession': budgetPerSession,
      'specialStatus': specialStatus,
      'notes': notes,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}