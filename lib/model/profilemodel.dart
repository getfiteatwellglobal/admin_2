import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileModel {
  String firstName;
  String lastName;
  String email;
  String role;
  String? phone;
  String? address;
  String? picture;
  int? total_coins;
  String? birthdate;
  String? employmentStatus;
  String? coachService;
  String? universityName;
  String referralCode;
  String? referredBy;
  String? photoUrl;
  List? colorHistory;
  List? notes;
  String? practitionerType;
  bool? termsAndConditionsAccepted;

  ProfileModel({
    required this.firstName,
    required this.lastName,
    required this.email,
    this.termsAndConditionsAccepted,
    required this.role,
    this.phone,
    this.address,
    this.picture,
    this.total_coins,
    this.birthdate,
    this.employmentStatus,
    this.coachService,
    this.universityName,
    required this.referralCode,
    this.referredBy,
    this.photoUrl,
    this.colorHistory,
    this.notes,
    this.practitionerType,
  });

  factory ProfileModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
    SnapshotOptions? options,
  ) {
    final data = snapshot.data();
    return ProfileModel(
        firstName: data?["firstName"],
        lastName: data?["lastName"],
        email: data?["email"],
        role: data?["role"],
        phone: data?["phone"],
        address: data?["address"],
        picture: data?["picture"],
        total_coins: data?["total_coins"],
        birthdate: data?["birthdate"],
        employmentStatus: data?["employmentStatus"],
        termsAndConditionsAccepted: data?["termsAndConditionsAccepted"],
        universityName: data?["universityName"],
        coachService: data?["coachService"],
        referralCode: data?['referralCode'],
        referredBy: data?['referredBy'],
        photoUrl: data?['photoUrl'],
        colorHistory: data?['colorHistory'],
        notes: data?['notes'],
        practitionerType: data?['practitionerType']
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      if (firstName.isNotEmpty) "firstName": firstName,
      if (lastName.isNotEmpty) "lastName": lastName,
      if (email.isNotEmpty) "email": email,
      "role": role,
      "phone": phone ?? "",
      "address": address ?? "",
      "picture": picture ?? "",
      "total_coins": total_coins ?? "",
      "universityName": universityName ?? "",
      "birthdate": birthdate ?? "",
      "employmentStatus": employmentStatus ?? "",
      "termsAndConditionsAccepted": termsAndConditionsAccepted ?? false, //
      "coachService": coachService ?? "",
      'referralCode': referralCode,
      'referredBy': referredBy,
      'photoUrl': photoUrl,
      'colorHistory': colorHistory,
      'notes': notes,
      'practitionerType': practitionerType,
    };
  }
}
