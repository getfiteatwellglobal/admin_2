import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:gitfit_admin/model/user_model.dart';

class DashboardProvider with ChangeNotifier {
  bool isUserScreen = true;
  bool isRecipeScreen = false;
  bool isLoadingUsers = true;
  bool isEventScreen = false;
  bool isClassScreen = false;
  bool isTournamentScreen = false;
  int selectScreenIndex = 0;

  final List<Widget> screens;
  List<UserModel> users = [];
  List<UserModel> filteredUsers = [];
  UserModel? currentUser;

  DashboardProvider({required this.screens});

  void setUserScreen(bool value) {
    selectScreenIndex = 0;
    isUserScreen = value;
    isRecipeScreen = false;
    isClassScreen = false;
    isEventScreen = false;
    isTournamentScreen = false;
    notifyListeners();
  }

  void setRecipeScreen(bool value) {
    selectScreenIndex = 1;
    isRecipeScreen = value;
    isUserScreen = false;
    isClassScreen = false;
    isEventScreen = false;
    isTournamentScreen = false;
    notifyListeners();
  }

  void setClassScreen(bool value) {
    selectScreenIndex = 2;
    isClassScreen = value;
    isUserScreen = false;
    isRecipeScreen = false;
    isEventScreen = false;
    isTournamentScreen = false;
    notifyListeners();
  }

  void setTournamentScreen(bool value) {
    selectScreenIndex = 3;
    isTournamentScreen = value;
    isUserScreen = false;
    isClassScreen = false;
    isRecipeScreen = false;
    isEventScreen = false;
    notifyListeners();
  }

  int calculateAge(String? birthDate){
    if(birthDate == null || birthDate.isEmpty) return -1;

    try{
      final parts = birthDate.split('-').map((s) => int.parse(s)).toList();
      if(parts.length < 3) return -1;

      final dob = DateTime(parts[0], parts[1], parts[2]);
      final today = DateTime.now();
      int age = today.year - dob.year;
      if (today.month < dob.month || (today.month == dob.month && today.day < dob.day)) {
        age--;
      }
      return age;
    }catch(e){
      return -1;
    }
  }

  String getAgeGroupFromBirthdate(String? birthdate) {
    final age = calculateAge(birthdate);
    if (age < 0) return 'Unknown';
    if (age <= 12) return 'Child (0-12)';
    if (age <= 17) return 'Teen (13-17)';
    if (age <= 24) return 'Young Adult (18-24)';
    if (age <= 34) return 'Adult (25-34)';
    if (age <= 44) return 'Mid Age (35-44)';
    if (age <= 54) return 'Senior Adult (45-54)';
    return 'Older (55+)';
  }

  void filterUsers({
    String? selectedLocation, // country name (e.g. "India")
    List<String>? selectedRoles,
    List<String>? selectedStatuses,
    List<String>? selectedEngagements,
    List<String>? selectedOccupations,
    List<String>? selectedAgeGroups,
    List<String>? selectedDietaryPreferences,
    List<String>? selectedCultureFlags,
    List<String>? selectedUniversities,
  }) {
    filteredUsers = users.where((user) {
      // Role
      final roleMatch = selectedRoles == null || selectedRoles.isEmpty || selectedRoles.contains(user.role);

      // Location by country (robust parsing)
      final locationMatch = (selectedLocation == null || selectedLocation.isEmpty) ||
          (() {
            String userCountry = '';
            if ((user.city ?? '').contains(',')) {
              // assume last comma-separated token is country (e.g. "City, State, Country")
              final parts = user.city!.split(',');
              userCountry = parts.last.trim();
            } else {
              userCountry = user.city ?? '';
            }
            return userCountry.toLowerCase().contains(selectedLocation!.toLowerCase());
          }());

      // Status
      String? statusNote;
      if (user.notes != null) {
        final addNotes = (user.notes!).where((n) => n is Map && n.containsKey('action')).cast<Map<String, dynamic>>().toList();
        statusNote = addNotes.isNotEmpty ? addNotes.first['action'] : null;
      }
      final statusMatch = selectedStatuses == null || selectedStatuses.isEmpty || (statusNote != null && selectedStatuses.contains(statusNote));

      // Engagement
      String? engagementLabel;
      if (user.colorHistory != null) {
        final historyList = (user.colorHistory!).where((c) => c is Map && c.containsKey('label')).cast<Map<String, dynamic>>().toList();
        engagementLabel = historyList.isNotEmpty ? historyList.first['label'] : null;
      }
      final engagementMatch = selectedEngagements == null || selectedEngagements.isEmpty || (engagementLabel != null && selectedEngagements.contains(engagementLabel));

      // Occupation
      final occupationMatch = selectedOccupations == null || selectedOccupations.isEmpty || (user.occupation != null && selectedOccupations.contains(user.occupation));

      // Age Group
      final userAgeGroup = getAgeGroupFromBirthdate(user.birthdate);
      final ageGroupMatch = selectedAgeGroups == null || selectedAgeGroups.isEmpty || selectedAgeGroups.contains(userAgeGroup);

      // Dietary (match if user has at least one selected preference)
      final dietaryMatch = selectedDietaryPreferences == null || selectedDietaryPreferences.isEmpty ||
          (user.dietaryPreferences != null && user.dietaryPreferences!.any((d) => selectedDietaryPreferences.contains(d)));

      // Ethnicity / culture flag
      final cultureMatch = selectedCultureFlags == null || selectedCultureFlags.isEmpty || (user.ethnicity != null && selectedCultureFlags.contains(user.ethnicity));

      // University
      final universityMatch = selectedUniversities == null || selectedUniversities.isEmpty || (user.universityName != null && selectedUniversities.contains(user.universityName));
      return roleMatch &&
          statusMatch &&
          engagementMatch &&
          locationMatch &&
          occupationMatch &&
          ageGroupMatch &&
          dietaryMatch &&
          cultureMatch &&
          universityMatch
      ;
    }).toList();

    notifyListeners();
  }

  void clearFilter() {
    filteredUsers = users;
    notifyListeners();
  }

  void fetchCurrentUser() async {
    // isLoadingCurrentUser = true;
    notifyListeners();

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc('${FirebaseAuth.instance.currentUser?.uid}')
          .get();

      if (doc.exists) {
        var result = doc.data() as Map<String, dynamic>;

        currentUser = UserModel.fromFirestore(doc);

        // Check if the user is an admin
        if (currentUser?.role == "admin") {
          listenToUsers(); // Call listenToUsers() here
        } else {
          isLoadingUsers = false;
        }
      } else {
        isLoadingUsers = false;
        print("Document Not Exist!");
        currentUser = null;
      }
    } catch (e) {
      print('Error fetching user data: $e');
      currentUser = null;
    } finally {
      // isLoadingCurrentUser = false;
      notifyListeners();
    }
  }

  void listenToUsers() {
    // if (currentUser?.role != "admin") {
    //   print("Access Denied: Only admins can listen to user data.");
    //   // isLoadingUsers = false;
    //   notifyListeners();
    //   return;
    // }

    FirebaseFirestore.instance.collection('users').snapshots().listen(
          (querySnapshot) {
        users = querySnapshot.docs
            .map((doc) => UserModel.fromFirestore(doc))
            .toList();
        filteredUsers = users;

        isLoadingUsers = false;
        notifyListeners();
      },
      onError: (error) {
        print("Error listening to users: $error");
      },
    );
  }

  void setSelectedUser(UserModel user) {
    currentUser = user; // or introduce a separate selectedUser if you prefer
    notifyListeners();
  }
}

