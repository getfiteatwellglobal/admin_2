import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../model/usermodel/usermodel.dart';

class FireAuthProvider extends ChangeNotifier {
  bool isLoading = false;
  String errorMessage = "";

  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final CollectionReference _userRef =
      FirebaseFirestore.instance.collection('Classes');

  List<UserData> _user = [];

  User? get currentUser => _firebaseAuth.currentUser;

  Future<bool> register({required String email, required String password}) async {
    try {
      isLoading = true;
      errorMessage = "";
      notifyListeners();

      await _firebaseAuth.createUserWithEmailAndPassword(
          email: email, password: password);

      isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      errorMessage = e.message ?? "An error occurred";
      isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      log(e.toString());
      errorMessage = "An error occurred";
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> login({required String email, required String password}) async {
    try {
      isLoading = true;
      errorMessage = ""; // Clear previous error messages
      notifyListeners();

      UserCredential result = await _firebaseAuth.signInWithEmailAndPassword(
          email: email, password: password);

      // store  data local database
      final prefs = await SharedPreferences.getInstance();
      prefs.setBool('isLoggedIn', true);

      isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      errorMessage = e.message ?? "An error occurred";
      isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      log(e.toString());
      errorMessage = "An error occurred";
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> logout() async {
    try {
      await _firebaseAuth.signOut();
      notifyListeners();
      return true;
    } catch (e) {
      log(e.toString());
      return false;
    }
  }

  List<UserData> get users => _user; // Accessor for user list

  Future<void> updateFcmToken(String fcmToken) async {
    if (currentUser != null){
      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(currentUser!.uid)
            .update({'fcmtoken': fcmToken});

        debugPrint("FCM Token updated successfully!");
      } catch (e) {
        debugPrint("Error updating FCM Token: $e");
      }
    }
  }

 Future<void> fetchUserInfo(String uid) async {
  isLoading = true;
  notifyListeners(); // Notify UI that loading has started

  try {
    // Fetch the document for the specific UID
    final docSnapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();

    if (docSnapshot.exists) {
      // Clear the list before adding new data
      _user.clear();

      // Extract data from the document
      var ref = docSnapshot.data() as Map<String, dynamic>?;

      if (ref != null) {
        // Add the user data to the list
        _user.add(UserData.fromFirestore(docSnapshot.id, ref));
      }
    } else {
      print("User with UID $uid does not exist.");
    }
  } catch (e) {
    print("Error fetching user info: $e");
  } finally {
    isLoading = false;
    notifyListeners(); // Notify UI that loading has ended
  }
}
}
