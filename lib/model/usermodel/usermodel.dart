class UserData {
  final String id;
  final List<String> dietaryPreferences;
  final String ethnicity;
  final String city;
  final String email;
  final String firstName;
  final String lastName;
  final String gender;
  final double height; // Nullable field
  final String phone;
  final String picture;
  final String role;
  final double weight; // New weight property
  final String? fcmtoken;

  UserData({
    required this.id,
    required this.dietaryPreferences,
    required this.ethnicity,
    required this.city,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.gender,
    required this.height,
    required this.phone,
    required this.picture,
    required this.role,
    required this.weight, // Include in the constructor
    this.fcmtoken
  });

  // Convert Firestore data to UserData model
  factory UserData.fromFirestore(String id, Map<String, dynamic> json) {
    return UserData(
      id: id,
      dietaryPreferences: List<String>.from(json['dietaryPreferences'] ?? []),
      ethnicity: json['ethnicity'] ?? '',
      city: json['city'] ?? '',
      email: json['email'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      gender: json['gender'] ?? '',
      height: json['height'], // Nullable field
      phone: json['phone'] ?? '',
      picture: json['photoUrl'] ?? '',
      role: json['role'] ?? '',
      weight: json['weight'] ?? '', // New weight property
      fcmtoken: json['fcmtoken'] ?? '',
    );
  }
}
