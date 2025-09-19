import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

// class OnboardingProvider extends ChangeNotifier {
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
//   final FirebaseAuth _auth = FirebaseAuth.instance;

//   // User selections
//   String? selectedEthnicity;
//   String? selectedCity;
//   String? selectedGender;
//   int? selectedHeight;
//   int? selectedWeight;

//   // Multi-selection preferences
//   final List<String> selectedDietaryPreferences = [];
//   final List<String> selectedPreferences = [];

//   // Navigation state
//   int currentPage = 0;
//   final int totalPage = 6;

//   // Height state
//   bool isCmSelected = true;
//   double selectedHeightCm = 170; // Default height in cm
//   double selectedHeightFt = 5.7; // Default height in ft

//   // Weight state
//   bool isKgSelected = true;
//   double selectedWeightKg = 70; // Default weight in kg
//   double selectedWeightLbs = 154; // Default weight in lbs

//   // =======================
//   //    Selection Methods
//   // =======================

//   void selectEthnicity(String ethnicity) {
//     if (selectedEthnicity != ethnicity) {
//       selectedEthnicity = ethnicity;
//       notifyListeners();
//     }
//   }

//   void selectCity(String city) {
//     if (selectedCity != city) {
//       selectedCity = city;
//       notifyListeners();
//     }
//   }

//   void selectGender(String gender) {
//     if (selectedGender != gender) {
//       selectedGender = gender;
//       notifyListeners();
//     }
//   }

//   void toggleDietaryPreference(String preference) {
//     if (selectedDietaryPreferences.contains(preference)) {
//       selectedDietaryPreferences.remove(preference);
//     } else {
//       selectedDietaryPreferences.add(preference);
//     }
//     notifyListeners();
//   }

//   void togglePreference(String preference) {
//     if (selectedPreferences.contains(preference)) {
//       selectedPreferences.remove(preference);
//     } else {
//       selectedPreferences.add(preference);
//     }
//     notifyListeners();
//   }

//   // =======================
//   //   Height & Weight Toggles
//   // =======================

//   void toggleHeightUnit(bool isCm) {
//     isCmSelected = isCm;
//     notifyListeners();
//   }

//   void updateHeight(double height) {
//     if (isCmSelected) {
//       selectedHeightCm = height;
//       selectedHeightFt = height / 30.48; // Convert cm to ft
//     } else {
//       selectedHeightFt = height;
//       selectedHeightCm = height * 30.48; // Convert ft to cm
//     }
//     notifyListeners();
//   }

//   void toggleWeightUnit(bool isKg) {
//     isKgSelected = isKg;
//     notifyListeners();
//   }

//   void updateWeight(double weight) {
//     if (isKgSelected) {
//       selectedWeightKg = weight;
//       selectedWeightLbs = weight * 2.205; // Convert kg to lbs
//     } else {
//       selectedWeightLbs = weight;
//       selectedWeightKg = weight / 2.205; // Convert lbs to kg
//     }
//     notifyListeners();
//   }

//   // =======================
//   //   Navigation Methods
//   // =======================

//   void moveNext() {
//     // Restrict the currentPage to not exceed totalPage - 1
//     if (currentPage < totalPage - 1) {
//       currentPage++;
//       notifyListeners();
//     }
//   }

//   void moveBack() {
//     // Restrict the currentPage to not go below 0
//     if (currentPage > 0) {
//       currentPage--;
//       notifyListeners();
//     }
//   }

//   // =======================
//   //   Firestore Operations
//   // =======================

//   Future<void> saveToFirestore(BuildContext context) async {
//     try {
//       EasyLoading.show(status: 'Saving...'); // Show loading indicator

//       final String? userId = _auth.currentUser?.uid;
//       if (userId == null) return;

//       final userData = {
//         'dietaryPreferences': selectedDietaryPreferences,
//         'ethnicity': selectedEthnicity,
//         'city': selectedCity,
//         'height': selectedHeight,
//         'weight': selectedWeight,
//         'gender': selectedGender,
//       };

//       await _firestore
//           .collection('users')
//           .doc(userId)
//           .set(userData, SetOptions(merge: true));

//       EasyLoading.dismiss(); // Dismiss loading
//       debugPrint("User data saved successfully!");

//       // Navigate to MainScreen after successful save
//       Navigator.pushReplacement(
//         context,
//         MaterialPageRoute(builder: (context) => const MainScreen()),
//       );
//     } catch (e) {
//       EasyLoading.dismiss();
//       EasyLoading.showError("Failed to save data: $e");
//       debugPrint("Error saving user data: $e");
//     }
//   }

// }

class OnboardingProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // User selections
  String? selectedEthnicity;
  String? selectedCity = "Mumbai";
  String? selectedGender;

  // Multi-selection preferences
  final List<String> selectedDietaryPreferences = [];
  final List<String> selectedPreferences = [];
  final List<String> selectedGoals = [];

  // Navigation state
  int currentPage = 0;
  final int totalPage = 6;

  // Height state
  bool isCmSelected = true;
  // bool toggleGoal = false;
  double selectedHeightCm = 170; // Default height in cm
  double selectedHeightFt = 5.7; // Default height in ft

  // Weight state
  bool isKgSelected = true;
  double selectedWeightKg = 70; // Default weight in kg
  double selectedWeightLbs = 154; // Default weight in lbs

  // inside OnboardingProvider

  String? weightChangeChoice; // Yes / No
  String? weightChangeType; // Gain / Lose
  double weightChangeAmount = 5.0;

  // =======================
  //    Selection Methods
  // =======================

  void setWeightChangeChoice(String choice) {
    weightChangeChoice = choice;
    // reset if "No"
    if (choice == "No") {
      weightChangeType = null;
      weightChangeAmount = 0;
    }
    notifyListeners();
  }

  void setWeightChangeType(String type) {
    weightChangeType = type;
    notifyListeners();
  }

  void setWeightChangeAmount(double amount) {
    weightChangeAmount = amount;
    notifyListeners();
  }

  void toggleGoal(String goal) {
    if (selectedGoals.contains(goal)) {
      selectedGoals.remove(goal);
    } else {
      selectedGoals.add(goal);
    }
    notifyListeners();
  }

  void selectEthnicity(String ethnicity) {
    if (selectedEthnicity != ethnicity) {
      selectedEthnicity = ethnicity;
      notifyListeners();
    }
  }

  void selectCity(String city) {
    if (selectedCity != city) {
      selectedCity = city;
      notifyListeners();
    }
  }

  void selectGender(String gender) {
    if (selectedGender != gender) {
      selectedGender = gender;
      notifyListeners();
    }
  }

  void toggleDietaryPreference(String preference) {
    if (selectedDietaryPreferences.contains(preference)) {
      selectedDietaryPreferences.remove(preference);
    } else {
      selectedDietaryPreferences.add(preference);
    }
    notifyListeners();
  }

  void togglePreference(String preference) {
    if (selectedPreferences.contains(preference)) {
      selectedPreferences.remove(preference);
    } else {
      selectedPreferences.add(preference);
    }
    notifyListeners();
  }

  // =======================
  //   Height & Weight Toggles
  // =======================

  void toggleHeightUnit(bool isCm) {
    isCmSelected = isCm;
    notifyListeners();
  }

  void updateHeight(double height) {
    if (isCmSelected) {
      selectedHeightCm = height;
      selectedHeightFt = height / 30.48; // Convert cm to ft
    } else {
      selectedHeightFt = height;
      selectedHeightCm = height * 30.48; // Convert ft to cm
    }
    notifyListeners();
  }

  void setHeight(double height, bool isCm) {
    if (isCm) {
      selectedHeightCm = height;
      selectedHeightFt = height / 30.48; // Convert cm to ft
    } else {
      selectedHeightFt = height;
      selectedHeightCm = height * 30.48; // Convert ft to cm
    }
    print(selectedHeightCm);
    notifyListeners();
  }

  void toggleWeightUnit(bool isKg) {
    isKgSelected = isKg;
    notifyListeners();
  }

  void updateWeight(double weight) {
    if (isKgSelected) {
      selectedWeightKg = weight;
      selectedWeightLbs = weight * 2.205; // Convert kg to lbs
    } else {
      selectedWeightLbs = weight;
      selectedWeightKg = weight / 2.205; // Convert lbs to kg
    }
    notifyListeners();
  }

  void setWeight(double weight, bool isKg) {
    if (isKg) {
      selectedWeightKg = weight;
      selectedWeightLbs = weight * 2.205; // Convert kg to lbs
    } else {
      selectedWeightLbs = weight;
      selectedWeightKg = weight / 2.205; // Convert lbs to kg
    }
    notifyListeners();
  }

  // =======================
  //   Navigation Methods
  // =======================

  void moveNext() {
    // Restrict the currentPage to not exceed totalPage - 1
    if (currentPage < totalPage - 1) {
      currentPage++;
      notifyListeners();
    }
  }

  void moveBack() {
    // Restrict the currentPage to not go below 0
    if (currentPage > 0) {
      currentPage--;
      notifyListeners();
    }
  }

  // =======================
  //   Firestore Operations
  // =======================

  Future<void> saveToFirestore(BuildContext context) async {
    try {
      // EasyLoading.show(status: 'Saving...'); // Show loading indicator

      final String? userId = _auth.currentUser?.uid;
      if (userId == null) return;

      final userData = {
        'dietaryPreferences': selectedDietaryPreferences,
        'ethnicity': selectedEthnicity,
        'city': selectedCity,
        'height': selectedHeightCm,
        'weight': selectedWeightKg,
        'gender': selectedGender,
      };
      print("hello  data to  fire" + "${userData}");
      await _firestore
          .collection('users')
          .doc(userId)
          .set(userData, SetOptions(merge: true));

      // EasyLoading.dismiss(); // Dismiss loading
      debugPrint("User data saved successfully!");

      // Navigate to MainScreen after successful save
      Navigator.pushReplacementNamed(context, '/health_score');
    } catch (e) {
      // EasyLoading.dismiss();
      // EasyLoading.showError("Failed to save data: $e");
      debugPrint("Error saving user data: $e");
    }
  }
}
