import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class QuestionerProvider extends ChangeNotifier {
  int currentPage = 0;
  int totalPage = 4; // Changed from 4 to 5
  int totalCoins = 0;

  // Screen 1 variables
  String? healthInsuranceAnswer;
  int healthInsuranceCoins = 0;

  String? primaryCarePhysicianAnswer;
  int primaryCarePhysicianCoins = 0;

  // Screen 2 variables
  List<String> preExistingConditionsAnswers = [];
  int preExistingConditionsCoins = 0;

  String? medicationUsageAnswer;
  int medicationUsageCoins = 0;

  // Screen 3 variables
  String? lifestyleAnswer;
  int lifestyleCoins = 0;

  List<String> healthGoalsAnswers = [];
  int healthGoalsCoins = 0;

  // Screen 4 variables
  List<String> healthChallengesAnswers = [];
  int healthChallengesCoins = 0;

  String? emotionalStateAnswer;
  int emotionalStateCoins = 0;

  // Screen 5 variables
  String? readinessAnswer;
  int readinessCoins = 0;

  List<String> supportServicesAnswers = [];
  int supportServicesCoins = 0;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  TextEditingController otherCtrl = TextEditingController();

  // Screen 1 functions
  void selectHealthInsurance(String answer) {
    healthInsuranceAnswer = answer;
    healthInsuranceCoins = _calculateCoins(answer, multiplier: 3);
    _calculateTotalCoins();
    notifyListeners();
  }

  void selectPrimaryCarePhysician(String answer) {
    primaryCarePhysicianAnswer = answer;
    primaryCarePhysicianCoins = _calculateCoins(answer, multiplier: 2);
    _calculateTotalCoins();
    notifyListeners();
  }

  // Screen 2 functions
  void selectPreExistingConditions(List<String> answers) {
    preExistingConditionsAnswers = answers;
    preExistingConditionsCoins = answers.contains('None') ? 5 : 0;
    _calculateTotalCoins();
    notifyListeners();
  }

  void selectMedicationUsage(String answer) {
    medicationUsageAnswer = answer;
    medicationUsageCoins = (answer == 'No') ? 5 : 0;
    _calculateTotalCoins();
    notifyListeners();
  }

  // Screen 3 functions
  void selectLifestyle(String answer) {
    lifestyleAnswer = answer;
    switch (answer) {
      case 'Active (regular exercise)':
        lifestyleCoins = 10;
        break;
      case 'Moderately Active':
        lifestyleCoins = 5;
        break;
      case 'Sedentary (little to no exercise)':
        lifestyleCoins = 1;
        break;
      default:
        lifestyleCoins = 0;
        break;
    }
    _calculateTotalCoins();
    notifyListeners();
  }

  void toggleHealthGoal(String goal, bool isSelected) {
    if (isSelected) {
      if (healthGoalsAnswers.length < 3) {
        healthGoalsAnswers.add(goal);
      }
    } else {
      healthGoalsAnswers.remove(goal);
    }
    healthGoalsCoins = healthGoalsAnswers.length;
    _calculateTotalCoins();
    notifyListeners();
  }

  // Screen 4 functions
  void selectHealthChallenges(List<String> answers) {
    healthChallengesAnswers = answers;
    if (answers.contains('None of the above')) {
      healthChallengesCoins = 5;
    } else {
      healthChallengesCoins = 0;
    }
    _calculateTotalCoins();
    notifyListeners();
  }

  void selectEmotionalState(String answer) {
    emotionalStateAnswer = answer;
    emotionalStateCoins = _calculateEmotionalStateCoins(answer);
    _calculateTotalCoins();
    notifyListeners();
  }

  // Screen 5 functions
  void selectReadiness(String answer) {
    readinessAnswer = answer;
    readinessCoins = _calculateReadinessCoins(answer);
    _calculateTotalCoins();
    notifyListeners();
  }

  void selectSupportServices(List<String> answers) {
    supportServicesAnswers = answers;

    if (answers.contains("Other") && otherCtrl.text.isNotEmpty) {
      if (!supportServicesAnswers.contains(otherCtrl.text)) {
        supportServicesAnswers.add(otherCtrl.text);
      }
    }

    supportServicesCoins =
        supportServicesAnswers.length > 5 ? 5 : supportServicesAnswers.length;
    _calculateTotalCoins();
    notifyListeners();
  }

  // Utility functions
  int _calculateCoins(String answer, {int multiplier = 1}) {
    final Map<String, int> scores = {
      'Private Insurance': 3,
      'Medicare': 3,
      'Medicaid': 3,
      'No Insurance': 0,
      'Other': 3,
      'Yes': 2,
      'No': 0,
    };
    return (scores[answer] ?? 0) * multiplier;
  }

  int _calculateEmotionalStateCoins(String answer) {
    final Map<String, int> scores = {
      'Calm & relaxed': 5,
      'Occasionally stressed': 3,
      'Frequently stressed': 1,
      'Overwhelmed': 0,
    };
    return scores[answer] ?? 0;
  }

  int _calculateReadinessCoins(String answer) {
    final Map<String, int> scores = {
      'Very ready': 5,
      'Somewhat ready': 3,
      'Unsure': 1,
      'Not ready': 0,
    };
    return scores[answer] ?? 0;
  }

  void _calculateTotalCoins() {
    totalCoins = healthInsuranceCoins +
        primaryCarePhysicianCoins +
        preExistingConditionsCoins +
        medicationUsageCoins +
        lifestyleCoins +
        healthGoalsCoins +
        healthChallengesCoins +
        emotionalStateCoins +
        readinessCoins +
        supportServicesCoins;
  }

  // Navigation functions
  void moveNext(BuildContext context) {
    if (currentPage < totalPage - 1) {
      currentPage++;
      notifyListeners();
    } else {
      saveToFirestore(context);
    }
  }

  void moveBack() {
    if (currentPage > 0) {
      currentPage--;
      notifyListeners();
    }
  }

  // Firestore save function
  Future<void> saveToFirestore(BuildContext context) async {
    try {
      // EasyLoading.show(status: 'Saving data...');

      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        throw Exception("User not logged in");
      }

      // Validate required fields
      if (healthInsuranceAnswer == null || 
          primaryCarePhysicianAnswer == null ||
          lifestyleAnswer == null ||
          readinessAnswer == null) {
        throw Exception("Please complete all required questions");
      }

      // Prepare the data
      final data = {
        'personalInfo': {
          'healthInsurance': healthInsuranceAnswer,
          'primaryCarePhysician': primaryCarePhysicianAnswer,
        },
        'medicalHistory': {
          'preExistingConditions': preExistingConditionsAnswers,
          'medicationUsage': medicationUsageAnswer,
        },
        'lifestyle': {
          'lifestyle': lifestyleAnswer,
          'healthGoals': healthGoalsAnswers,
        },
        'healthChallenges': {
          'challenges': healthChallengesAnswers,
          'emotionalState': emotionalStateAnswer,
        },
        'readinessSupport': {
          'readiness': readinessAnswer,
          'supportServices': supportServicesAnswers,
        },
        'coins': {
          'total': totalCoins,
          'breakdown': {
            'healthInsurance': healthInsuranceCoins,
            'primaryCarePhysician': primaryCarePhysicianCoins,
            'preExistingConditions': preExistingConditionsCoins,
            'medicationUsage': medicationUsageCoins,
            'lifestyle': lifestyleCoins,
            'healthGoals': healthGoalsCoins,
            'healthChallenges': healthChallengesCoins,
            'emotionalState': emotionalStateCoins,
            'readiness': readinessCoins,
            'supportServices': supportServicesCoins,
          },
        },
        'lastUpdated': FieldValue.serverTimestamp(),
      };

      // Save to Firestore using batch write
      final batch = _firestore.batch();
      
      final userResponseRef = _firestore.collection('userResponses').doc(userId);
      batch.set(userResponseRef, data, SetOptions(merge: true));
      
      final userCoinsRef = _firestore.collection('usercoins').doc(userId);
      batch.set(userCoinsRef, {'coins': totalCoins}, SetOptions(merge: true));
      
      await batch.commit();

      // EasyLoading.dismiss();
      
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/user_dashboard',
        (route) => false,
      );
      
    } catch (e) {
      // EasyLoading.dismiss();
      // EasyLoading.showError("Failed to save: ${e.toString()}");
      debugPrint("Firestore save error: $e");
    }
  }
}