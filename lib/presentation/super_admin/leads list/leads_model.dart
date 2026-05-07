import 'package:cloud_firestore/cloud_firestore.dart';

class Lead {
  String id;
  String firstName;
  String lastName;
  String email;
  String phone;
  String city;
  String state;
  DateTime createdAt;
  bool isUser;
  String assignedTo;
  String note;
  String? source;
  String? campaign;
  String? assignedName;
  String? university;
  String? school;
  String? company;

  Lead({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.city,
    required this.state,
    required this.createdAt,
    this.isUser = false,
    this.assignedTo = '',
    this.note = '',
    this.source,
    this.campaign,
    this.assignedName,
    this.university,
    this.school,
    this.company,
  });

  Map<String, dynamic> toMap() => {
    'firstName': firstName,
    'lastName': lastName,
    'email': email,
    'phone': phone,
    'city': city,
    'state': state,
    'createdAt': createdAt,
    'isUser': isUser,
    'assignedTo': assignedTo,
    'note': note,
    'source': source,
    'campaign': campaign,
    'assignedName': assignedName,
    'university': university,
    'school': school,
    'company': company,
  };

  /// Defensive factory: coerce arrays / JSArray -> String, parse timestamps safely.
  factory Lead.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};

    String _asString(dynamic v) {
      if (v == null) return '';
      if (v is String) return v.trim();
      if (v is List && v.isNotEmpty) return v.first?.toString().trim() ?? '';
      return v.toString().trim();
    }

    DateTime _parseCreatedAt(dynamic v) {
      if (v == null) return DateTime.now();
      if (v is Timestamp) return v.toDate();
      if (v is DateTime) return v;
      try {
        return DateTime.parse(v.toString());
      } catch (_) {
        return DateTime.now();
      }
    }

    return Lead(
      id: doc.id,
      firstName: _asString(data['firstName']),
      lastName: _asString(data['lastName']),
      email: _asString(data['email']).toLowerCase(),
      phone: _asString(data['phone']),
      city: _asString(data['city']),
      state: _asString(data['state']),
      createdAt: _parseCreatedAt(data['createdAt']),
      isUser: data['isUser'] == true,
      assignedTo: _asString(data['assignedTo']),
      note: _asString(data['note']),
      source: _asString(data['source']).isEmpty ? null : _asString(data['source']),
      campaign: _asString(data['campaign']).isEmpty ? null : _asString(data['campaign']),
      assignedName: _asString(data['assignedName']),
      university: _asString(data['university']).isEmpty ? null : _asString(data['university']),
      school: _asString(data['school']).isEmpty ? null : _asString(data['school']),
      company: _asString(data['company']).isEmpty ? null : _asString(data['company']),
    );
  }
}
