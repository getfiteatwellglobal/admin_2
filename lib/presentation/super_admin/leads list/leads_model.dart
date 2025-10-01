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
    );
  }
}
