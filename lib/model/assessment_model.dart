import 'package:cloud_firestore/cloud_firestore.dart';

class FitnessAssessment {
  final double weight;
  final String weightUnit; // 'lbs' or 'kg'
  final double armMeasurement;
  final double waistMeasurement;
  final double bmi;
  final double abdominalMeasurement;
  final double thighMeasurement;
  final double armsMeasurement;
  final double bodyFatPercentage;
  final String flexibilityScore;
  final String hipMobilityScore;
  final bool hasKneePain;
  final bool hasBackPain;
  final int plankHoldTime;
  final String squatAssessmentScore;
  final String userId;

  FitnessAssessment({
    required this.weight,
    required this.weightUnit,
    required this.armMeasurement,
    required this.waistMeasurement,
    required this.bmi,
    required this.abdominalMeasurement,
    required this.thighMeasurement,
    required this.armsMeasurement,
    required this.bodyFatPercentage,
    required this.flexibilityScore,
    required this.hipMobilityScore,
    required this.hasKneePain,
    required this.hasBackPain,
    required this.plankHoldTime,
    required this.squatAssessmentScore,
    required this.userId,
  });

  Map<String, dynamic> toMap() {
    return {
      'weight': weight,
      'weightUnit': weightUnit,
      'armMeasurement': armMeasurement,
      'waistMeasurement': waistMeasurement,
      'bmi': bmi,
      'abdominalMeasurement': abdominalMeasurement,
      'thighMeasurement': thighMeasurement,
      'armsMeasurement': armsMeasurement,
      'bodyFatPercentage': bodyFatPercentage,
      'flexibilityScore': flexibilityScore,
      'hipMobilityScore': hipMobilityScore,
      'hasKneePain': hasKneePain,
      'hasBackPain': hasBackPain,
      'plankHoldTime': plankHoldTime,
      'squatAssessmentScore': squatAssessmentScore,
      'timestamp': FieldValue.serverTimestamp(),
      'userId': userId,
    };
  }
}

class CulinaryAssessment {
  final String cookingExperience;
  final int hoursAvailable;
  final List<String> cuisines;
  final List<String> equipmentUsed;
  final String? otherEquipment;
  final String userId;

  CulinaryAssessment({
    required this.cookingExperience,
    required this.hoursAvailable,
    required this.cuisines,
    required this.equipmentUsed,
    this.otherEquipment,
    required this.userId,
  });

  Map<String, dynamic> toMap() {
    return {
      'cookingExperience': cookingExperience,
      'hoursAvailable': hoursAvailable,
      'cuisines': cuisines,
      'equipmentUsed': equipmentUsed,
      'otherEquipment': otherEquipment,
      'timestamp': FieldValue.serverTimestamp(),
      'userId': userId,
    };
  }
}

class MoodWellnessAssessment {
  final bool smokes;
  final String? smokingFrequency;
  final bool practicesMeditation;
  final bool practicesYoga;
  final int stressLevel;
  final String mood;
  final String sleepQuality;
  final String energyLevel;
  final List<String> additionalPractices;
  final String userId;

  MoodWellnessAssessment({
    required this.smokes,
    this.smokingFrequency,
    required this.practicesMeditation,
    required this.practicesYoga,
    required this.stressLevel,
    required this.mood,
    required this.sleepQuality,
    required this.energyLevel,
    required this.additionalPractices,
    required this.userId,
  });

  Map<String, dynamic> toMap() {
    return {
      'smokes': smokes,
      'smokingFrequency': smokingFrequency,
      'practicesMeditation': practicesMeditation,
      'practicesYoga': practicesYoga,
      'stressLevel': stressLevel,
      'mood': mood,
      'sleepQuality': sleepQuality,
      'energyLevel': energyLevel,
      'additionalPractices': additionalPractices,
      'timestamp': FieldValue.serverTimestamp(),
      'userId': userId,
    };
  }
}

class MedicalAssessment {
  final DateTime lastDoctorVisit;
  final String? insuranceProvider;
  final String? policyNumber;
  final String? insuranceCardUrl;
  final bool isTakingMedications;
  final bool hasChronicConditions;
  final AppointmentReason reason;
  final String userId;

  MedicalAssessment({
    required this.lastDoctorVisit,
    this.insuranceProvider,
    this.policyNumber,
    this.insuranceCardUrl,
    required this.isTakingMedications,
    required this.hasChronicConditions,
    required this.reason,
    required this.userId,
  });

  Map<String, dynamic> toMap() {
    return {
      'lastDoctorVisit': lastDoctorVisit,
      'insuranceProvider': insuranceProvider,
      'policyNumber': policyNumber,
      'insuranceCardUrl': insuranceCardUrl,
      'isTakingMedications': isTakingMedications,
      'hasChronicConditions': hasChronicConditions,
      'reason': reason.toString().split('.').last,
      'timestamp': FieldValue.serverTimestamp(),
      'userId': userId,
    };
  }
}

enum AppointmentReason {
  annualWellness,
  telehealthScreening,
  nutritionCounseling,
  other
}

class InterestAssessment {
  final List<String> selectedInterests;
  final String? additionalNotes;
  final String userId;

  InterestAssessment({
    required this.selectedInterests,
    this.additionalNotes,
    required this.userId,
  });

  Map<String, dynamic> toMap() {
    return {
      'selectedInterests': selectedInterests,
      'additionalNotes': additionalNotes,
      'timestamp': FieldValue.serverTimestamp(),
      'userId': userId,
    };
  }
}