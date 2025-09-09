import 'dart:developer';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AuthProvider with ChangeNotifier {
  String errorMessage = "";
  final FirebaseAuth _auth = FirebaseAuth.instance;

  User? _user;
  bool _isLoading = false;

  // Getter for the currently logged-in user
  User? get currentUser => _user;

  // Getter for the loading state
  bool get isLoading => _isLoading;

  // Login function
  Future<bool> login(String email, String password) async {
    _setLoading(true);
    try {
      // Firebase sign-in with email and password
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      _user = userCredential.user;
      _setLoading(false);
      return true; // Login successful
    } on FirebaseAuthException catch (e) {
      _setLoading(false);
      debugPrint('Login Error: ${e.message}');
      return false; // Login failed
    }
  }

  // Logout function
  Future<void> logout() async {
    _setLoading(true);
    await _auth.signOut();
    _user = null;
    notifyListeners();
    _setLoading(false);
  }

  //signup function
  Future<bool> register({required String email, required String password}) async {
    try {
      _isLoading = true;
      errorMessage = "";
      notifyListeners();

      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      errorMessage = e.message ?? "An error occurred";
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      log(e.toString());
      errorMessage = "An error occurred";
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Private function to update loading state
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  // Check if the user is already logged in
  void checkAuthStatus() {
    _user = _auth.currentUser;
    notifyListeners();
  }
}
