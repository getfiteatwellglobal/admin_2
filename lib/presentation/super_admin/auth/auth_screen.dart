import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gitfit_admin/providers/authprovider.dart';
import 'package:gitfit_admin/user_auth/signup.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import '../../../model/profilemodel.dart';
import 'auth_provider.dart';

class SuperAdminAuthScreen extends StatefulWidget {
  SuperAdminAuthScreen({super.key});

  @override
  State<SuperAdminAuthScreen> createState() => _SuperAdminAuthScreenState();
}

class _SuperAdminAuthScreenState extends State<SuperAdminAuthScreen> {
  final _emailController = TextEditingController();

  final _passwordController = TextEditingController();

  Future<void> _signInWithGoogle(BuildContext context) async {
    User? user;

    if (kIsWeb) {
      final googleProvider = GoogleAuthProvider();
      final userCredential = await FirebaseAuth.instance.signInWithPopup(googleProvider);
      user = userCredential.user;
    } else {
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return;

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await FirebaseAuth.instance.signInWithCredential(credential);
      user = userCredential.user;
    }

    // if (user != null) {
    //   await _storeUserData(user, user.displayName ?? '', user.photoURL ?? '', 'google',);
    //   Navigator.pushReplacementNamed(context, '/health_score');
    // }

    if (user != null) {
      // Check if the user already exists in Firestore
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();

      if (!userDoc.exists) {
        // If the user doesn't exist in Firestore (first time login), store user data
        await _storeUserData(user, user.displayName ?? '', user.photoURL ?? '', 'google',);

        // Navigate to health score screen (first-time user)
        Navigator.pushReplacementNamed(context, '/health_score');
      } else {
        // If the user already exists, navigate to user dashboard screen
        Navigator.pushReplacementNamed(context, '/user_dashboard');
      }
    }
  }

  // Apple Sign-In (macOS/iOS)
  Future<void> _signInWithApple(BuildContext context) async {
    final credential = await SignInWithApple.getAppleIDCredential(
      scopes: [AppleIDAuthorizationScopes.email, AppleIDAuthorizationScopes.fullName],
    );

    final oauthCredential = OAuthProvider("apple.com").credential(
      idToken: credential.identityToken,
      accessToken: credential.authorizationCode,
    );

    final userCredential = await FirebaseAuth.instance.signInWithCredential(oauthCredential);
    final user = userCredential.user;

    if (user != null) {
      // Check if the user already exists in Firestore
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();

      if (!userDoc.exists) {
        // If the user doesn't exist in Firestore (first time login), store user data
        await _storeUserData(user, user.displayName ?? '', user.photoURL ?? '', 'google',);

        // Navigate to health score screen (first-time user)
        Navigator.pushReplacementNamed(context, '/health_score');
      } else {
        // If the user already exists, navigate to user dashboard screen
        Navigator.pushReplacementNamed(context, '/user_dashboard');
      }
    }
  }

  // Store User Data in Firestore
  Future<void> _storeUserData(User user, String name, String photoUrl, String provider) async {
    final docRef = FirebaseFirestore.instance.collection('users').doc(user.uid);
    final doc = await docRef.get();

    if (!doc.exists) {
      final firstName = name.split(" ").first;
      final lastName = name.split(" ").length > 1 ? name.split(" ").sublist(1).join(" ") : "";

      await docRef.set({
        'uid': user.uid,
        'firstName': firstName,
        'lastName': lastName,
        'email': user.email ?? '',
        'role': 'User',
        'photoUrl': photoUrl,
        'referralCode': generateReferralCode(firstName),
        'referredBy': '', // populate from SharedPreferences if using referral
        'total_coins': 25,
        'birthdate': '',
        'employmentStatus': '',
        'coachService': '',
        'universityName': '',
        'createdAt': FieldValue.serverTimestamp(),
        'signUpProvider': provider,
        'colorHistory': [],
        'notes': [],
        'practitionerType': '',
      });
    }
  }

  // Generate Referral Code
  String generateReferralCode(String name) {
    final timestamp = DateTime.now().millisecondsSinceEpoch.remainder(10000);
    return '${name.toLowerCase()}$timestamp';
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<FireAuthProvider>(context);

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            width: 400,
            padding: const EdgeInsets.all(24.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Text(
                    'Login',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.blueGrey.shade800,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Email Address',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.blueGrey.shade600,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    hintText: 'Enter your email',
                    filled: true,
                    fillColor: Colors.grey.shade100,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    prefixIcon: const Icon(Icons.email, color: Colors.blueGrey),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Password',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.blueGrey.shade600,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    hintText: 'Enter your password',
                    filled: true,
                    fillColor: Colors.grey.shade100,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    prefixIcon: const Icon(Icons.lock, color: Colors.blueGrey),
                  ),
                ),
                const SizedBox(height: 24),
                authProvider.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      final email = _emailController.text.trim();
                      final password = _passwordController.text.trim();

                      if (email.isEmpty || password.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Please fill out all fields',
                            ),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }

                      final success =
                      await authProvider.login(email: email, password: password);

                      if (success) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Login Successful!'),
                            backgroundColor: Colors.green,
                          ),
                        );
                        final uid = FirebaseAuth.instance.currentUser?.uid;

                        if(uid != null){
                          final userDoc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
                          final role = userDoc.data()?['role'];

                          if (role == 'admin') {
                            Navigator.pushReplacementNamed(context, '/dashboard');
                          } else {
                            Navigator.pushReplacementNamed(context, '/user_dashboard');
                          }
                        }
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Invalid Email or Password',
                            ),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      backgroundColor: Colors.blueGrey.shade800,
                    ),
                    child: const Text(
                      'Login',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // GestureDetector(
                //   onTap: () {
                //     // Add forgot password functionality here
                //     ScaffoldMessenger.of(context).showSnackBar(
                //       const SnackBar(
                //         content: Text('Forgot Password Clicked'),
                //       ),
                //     );
                //   },
                //   child: Center(
                //     child: Text(
                //       'Forgot Password?',
                //       style: TextStyle(
                //         color: Colors.blueGrey.shade600,
                //         fontWeight: FontWeight.w600,
                //         fontSize: 14,
                //       ),
                //     ),
                //   ),
                // ),
                Align(
                  alignment: Alignment.bottomRight,
                  child: TextButton(onPressed: (){
                    Navigator.pushNamed(context, '/sign_up');
                  }, child: Text('Sign Up')),
                ),
                Divider(thickness: 2,),
                SizedBox(height: 5,),
                SizedBox(
                  height: 45,
                  width: MediaQuery.of(context).size.width,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.g_mobiledata,size: 26,color: Colors.black,),
                    label: const Text('Continue with Google',),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5)
                        )
                    ),




                    onPressed: () => _signInWithGoogle(context),
                  ),
                ),
                const SizedBox(height: 16),

                // Apple Sign Up Button
                if (!kIsWeb && Platform.isMacOS) ...[
                  SignInWithAppleButton(
                    onPressed: () => _signInWithApple(context),
                    style: SignInWithAppleButtonStyle.black,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}