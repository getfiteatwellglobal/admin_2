import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:gitfit_admin/providers/authprovider.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

class SuperAdminAuthScreen extends StatefulWidget {
  SuperAdminAuthScreen({super.key});

  @override
  State<SuperAdminAuthScreen> createState() => _SuperAdminAuthScreenState();
}

class _SuperAdminAuthScreenState extends State<SuperAdminAuthScreen> {
  static const Color _brandOrange = Color(0xFFF36A10);
  static const Color _brandGreen = Color(0xFF76B927);
  static const Color _brandLime = Color(0xFFB7F34B);
  static const Color _brandInk = Color(0xFF13210F);
  static const Color _brandSurface = Color(0xFFF7FAF3);

  final _emailController = TextEditingController();

  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signInWithGoogle(BuildContext context) async {
    User? user;

    if (kIsWeb) {
      final googleProvider = GoogleAuthProvider();
      final userCredential =
          await FirebaseAuth.instance.signInWithPopup(googleProvider);
      user = userCredential.user;
    } else {
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return;

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential =
          await FirebaseAuth.instance.signInWithCredential(credential);
      user = userCredential.user;
    }

    // if (user != null) {
    //   await _storeUserData(user, user.displayName ?? '', user.photoURL ?? '', 'google',);
    //   Navigator.pushReplacementNamed(context, '/health_score');
    // }

    if (user != null) {
      // Check if the user already exists in Firestore
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (!userDoc.exists) {
        // If the user doesn't exist in Firestore (first time login), store user data
        await _storeUserData(
          user,
          user.displayName ?? '',
          user.photoURL ?? '',
          'google',
        );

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
      scopes: [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName
      ],
    );

    final oauthCredential = OAuthProvider("apple.com").credential(
      idToken: credential.identityToken,
      accessToken: credential.authorizationCode,
    );

    final userCredential =
        await FirebaseAuth.instance.signInWithCredential(oauthCredential);
    final user = userCredential.user;

    if (user != null) {
      // Check if the user already exists in Firestore
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (!userDoc.exists) {
        // If the user doesn't exist in Firestore (first time login), store user data
        await _storeUserData(
          user,
          user.displayName ?? '',
          user.photoURL ?? '',
          'google',
        );

        // Navigate to health score screen (first-time user)
        Navigator.pushReplacementNamed(context, '/health_score');
      } else {
        // If the user already exists, navigate to user dashboard screen
        Navigator.pushReplacementNamed(context, '/user_dashboard');
      }

      final fullName =
          '${credential.givenName ?? ''} ${credential.familyName ?? ''}'.trim();
      await _storeUserData(user, fullName, '', 'apple');
      Navigator.pushReplacementNamed(context, '/health_score');
    }
  }

  // Store User Data in Firestore
  Future<void> _storeUserData(
      User user, String name, String photoUrl, String provider) async {
    final docRef = FirebaseFirestore.instance.collection('users').doc(user.uid);
    final doc = await docRef.get();

    if (!doc.exists) {
      final firstName = name.split(" ").first;
      final lastName = name.split(" ").length > 1
          ? name.split(" ").sublist(1).join(" ")
          : "";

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

  Future<void> _sendPasswordReset() async {
    final emailController = TextEditingController(
      text: _emailController.text.trim(),
    );

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Text(
            'Forgot password?',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w700,
              color: _brandInk,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Enter your email and we will send you a reset link.',
                style: GoogleFonts.inter(
                  color: _brandInk.withOpacity(0.7),
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                style: GoogleFonts.inter(
                  color: _brandInk,
                  fontWeight: FontWeight.w600,
                ),
                decoration: _inputDecoration(
                  hintText: 'Enter your email',
                  prefixIcon: Icons.email_outlined,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                'Cancel',
                style: GoogleFonts.inter(
                  color: _brandInk.withOpacity(0.7),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                final email = emailController.text.trim();
                if (email.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please enter your email address'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }

                try {
                  await FirebaseAuth.instance.sendPasswordResetEmail(
                    email: email,
                  );
                  if (!mounted) {
                    return;
                  }
                  Navigator.pop(dialogContext);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Password reset email sent.'),
                      backgroundColor: Colors.green,
                    ),
                  );
                } on FirebaseAuthException catch (error) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        error.message ?? 'Unable to send reset email.',
                      ),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _brandOrange,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                'Send Link',
                style: GoogleFonts.inter(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        );
      },
    );

    emailController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<FireAuthProvider>(context);

    return Scaffold(
      backgroundColor: _brandSurface,
      body: Stack(
        children: [
          Positioned(
            top: -90,
            right: -70,
            child: _buildGlowCircle(
              color: _brandOrange.withOpacity(0.16),
              size: 260,
            ),
          ),
          Positioned(
            bottom: -120,
            left: -70,
            child: _buildGlowCircle(
              color: _brandLime.withOpacity(0.15),
              size: 280,
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 1080;

                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1180),
                      child: isWide
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 11,
                                  child: _buildBrandPanel(isWide: true),
                                ),
                                const SizedBox(width: 20),
                                Expanded(
                                  flex: 12,
                                  child: _buildFormShell(context, authProvider),
                                ),
                              ],
                            )
                          : Column(
                              children: [
                                _buildBrandPanel(isWide: false),
                                const SizedBox(height: 20),
                                _buildFormShell(context, authProvider),
                              ],
                            ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlowCircle({required Color color, required double size}) {
    return IgnorePointer(
      child: Container(
        height: size,
        width: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
        ),
      ),
    );
  }

  Widget _buildBrandPanel({required bool isWide}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isWide ? 30 : 24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(36),
        gradient: const LinearGradient(
          colors: [Color(0xFFFFF5EC), Color(0xFFF0FAE4)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: Colors.white.withOpacity(0.8)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF203113).withOpacity(0.08),
            blurRadius: 30,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.92),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              'GET FIT EAT WELL',
              style: GoogleFonts.poppins(
                color: _brandInk,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
          ),
          const SizedBox(height: 22),
          Center(
            child: Image.asset(
              'assets/getfit2.png',
              height: isWide ? 130 : 100,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Welcome back to the Get Fit workspace',
            style: GoogleFonts.poppins(
              color: _brandInk,
              fontSize: isWide ? 34 : 28,
              fontWeight: FontWeight.w700,
              height: 1.08,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Sign in with email or continue with Google and Apple to manage admin and member experiences from the same branded portal.',
            style: GoogleFonts.inter(
              color: _brandInk.withOpacity(0.72),
              fontSize: 14,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 24),
          _buildBrandPoint(
            icon: Icons.dashboard_customize_rounded,
            title: 'Admin and user routing',
            subtitle:
                'Keep the existing post-login role routing while presenting it in a cleaner login experience.',
          ),
          const SizedBox(height: 14),
          _buildBrandPoint(
            icon: Icons.verified_user_outlined,
            title: 'Familiar brand system',
            subtitle:
                'Match the orange-and-green identity already used on the new signup and dashboard screens.',
          ),
          const SizedBox(height: 14),
          _buildBrandPoint(
            icon: Icons.login_rounded,
            title: 'Multiple sign-in paths',
            subtitle:
                'Preserve email login, Google sign-in, and Apple sign-in where available without changing the auth flow.',
          ),
        ],
      ),
    );
  }

  Widget _buildBrandPoint({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.7),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withOpacity(0.7)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFFFE8D6),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: _brandOrange, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    color: _brandInk,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: GoogleFonts.inter(
                    color: _brandInk.withOpacity(0.68),
                    fontSize: 13,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormShell(
    BuildContext context,
    FireAuthProvider authProvider,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(36),
        border: Border.all(color: const Color(0xFFE1EAD6)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF203113).withOpacity(0.08),
            blurRadius: 30,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Login',
            style: GoogleFonts.poppins(
              color: _brandInk,
              fontSize: 28,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Enter your credentials to continue into the Get Fit Eat Well admin experience.',
            style: GoogleFonts.inter(
              color: _brandInk.withOpacity(0.66),
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Email Address',
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: _brandInk,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            style: GoogleFonts.inter(
              color: _brandInk,
              fontWeight: FontWeight.w600,
            ),
            decoration: _inputDecoration(
              hintText: 'Enter your email',
              prefixIcon: Icons.email_outlined,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Password',
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: _brandInk,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            style: GoogleFonts.inter(
              color: _brandInk,
              fontWeight: FontWeight.w600,
            ),
            decoration: _inputDecoration(
              hintText: 'Enter your password',
              prefixIcon: Icons.lock_outline_rounded,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility_off : Icons.visibility,
                  color: _brandOrange,
                ),
                onPressed: () {
                  setState(() {
                    _obscurePassword = !_obscurePassword;
                  });
                },
              ),
            ),
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _sendPasswordReset,
              child: Text(
                'Forgot password?',
                style: GoogleFonts.inter(
                  color: _brandOrange,
                  fontWeight: FontWeight.w700,
                ),
              ),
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
                            content: Text('Please fill out all fields'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }

                      final success = await authProvider.login(
                          email: email, password: password);

                      if (success) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Login Successful!'),
                            backgroundColor: Colors.green,
                          ),
                        );
                        final uid = FirebaseAuth.instance.currentUser?.uid;

                        if (uid != null) {
                          final userDoc = await FirebaseFirestore.instance
                              .collection('users')
                              .doc(uid)
                              .get();
                          final role = userDoc.data()?['role'];

                          if (role == 'admin') {
                            Navigator.pushReplacementNamed(
                                context, '/dashboard');
                          } else {
                            Navigator.pushReplacementNamed(
                              context,
                              '/user_dashboard',
                            );
                          }
                        }
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Invalid Email or Password'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(54),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      backgroundColor: _brandOrange,
                      foregroundColor: Colors.white,
                      elevation: 0,
                    ),
                    child: Text(
                      'Login',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.bottomRight,
            child: TextButton(
              onPressed: () {
                Navigator.pushNamed(context, '/sign_up');
              },
              child: Text(
                'Create a new account',
                style: GoogleFonts.inter(
                  color: _brandOrange,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(child: Divider(color: _brandInk.withOpacity(0.12))),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  'or continue with',
                  style: GoogleFonts.inter(
                    color: _brandInk.withOpacity(0.5),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Expanded(child: Divider(color: _brandInk.withOpacity(0.12))),
            ],
          ),
          const SizedBox(height: 14),
          _buildSocialButton(
            label: 'Continue with Google',
            icon: Icons.g_mobiledata,
            onPressed: () => _signInWithGoogle(context),
          ),
          if (!kIsWeb && Platform.isMacOS) ...[
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: SignInWithAppleButton(
                onPressed: () => _signInWithApple(context),
                style: SignInWithAppleButtonStyle.black,
              ),
            ),
          ],
        ],
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hintText,
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      filled: true,
      fillColor: const Color(0xFFF8FBF4),
      hintStyle: GoogleFonts.inter(
        color: _brandInk.withOpacity(0.48),
      ),
      prefixIcon: Icon(prefixIcon, color: _brandGreen),
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: Color(0xFFDDE7D2)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: Color(0xFFDDE7D2)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: _brandGreen, width: 1.6),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
    );
  }

  Widget _buildSocialButton({
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      height: 50,
      width: double.infinity,
      child: OutlinedButton.icon(
        icon: Icon(icon, size: 28, color: Colors.black),
        label: Text(
          label,
          style: GoogleFonts.inter(
            color: _brandInk,
            fontWeight: FontWeight.w700,
          ),
        ),
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          side: const BorderSide(color: Color(0xFFDDE7D2)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        onPressed: onPressed,
      ),
    );
  }
}
