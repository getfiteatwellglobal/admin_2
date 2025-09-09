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

  void filterUsers({
    List<String>? selectedRoles,
    List<String>? selectedStatuses,
    List<String>? selectedEngagements,
  }) {
    filteredUsers = users.where((user) {
      // Match Role
      final roleMatch = selectedRoles == null || selectedRoles.isEmpty || selectedRoles.contains(user.role);

      // Match Status
      String? statusNote;
      if (user.notes != null) {
        final addNotes = user.notes!
            .where((n) => n is Map && n.containsKey('action'))
            .cast<Map<String, dynamic>>()
            .toList();
        statusNote = addNotes.firstOrNull?['action'];
      }
      final statusMatch = selectedStatuses == null || selectedStatuses.isEmpty || (statusNote != null && selectedStatuses.contains(statusNote));

      // Match Engagement
      String? engagementLabel;
      if (user.colorHistory != null) {
        final historyList = user.colorHistory!
            .where((c) => c is Map && c.containsKey('label'))
            .cast<Map<String, dynamic>>()
            .toList();
        engagementLabel = historyList.firstOrNull?['label'];
      }
      final engagementMatch = selectedEngagements == null || selectedEngagements.isEmpty || (engagementLabel != null && selectedEngagements.contains(engagementLabel));

      return roleMatch && statusMatch && engagementMatch;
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

