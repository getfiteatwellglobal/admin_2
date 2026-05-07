// ignore_for_file: use_build_context_synchronously

import 'dart:convert';
import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:gitfit_admin/user_auth/text_input_field.dart';
import 'package:gitfit_admin/widget/ternmandcondtion/termandcondtion.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart' show TapGestureRecognizer;
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../model/profilemodel.dart';
import '../providers/authprovider.dart';
import '../utils/colors.dart';
import 'dropdown_field.dart';

class SignUp extends StatefulWidget {
  const SignUp({super.key});

  @override
  State<SignUp> createState() => _SignUpState();
}

class _SignUpState extends State<SignUp> {
  static const Color _brandOrange = Color(0xFFF36A10);
  static const Color _brandGreen = Color(0xFF76B927);
  static const Color _brandLime = Color(0xFFB7F34B);
  static const Color _brandInk = Color(0xFF13210F);
  static const Color _brandSurface = Color(0xFFF7FAF3);

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _proficiencyController = TextEditingController();
  final TextEditingController _coachServiceController = TextEditingController();
  final TextEditingController _referralCodeController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _univercityName = TextEditingController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String _selectedRole = 'User';
  String _employmentStatus = 'Student'; // Default value
  bool _isStudent = true;
  bool _isEmployed = false; //}
  bool _isEnableCoachService = false;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;
  bool _isAccepted = false;
  bool showDropdown = false;
  List<String> univercityList = [];
  String? _selectedPractitioner;
  bool _isPractitioner = false;

  @override
  void dispose() {
    _emailController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<Position> getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Location services are disabled.');
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Location permissions are denied.');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception('Location permissions are permanently denied.');
      }

      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      throw Exception('Error fetching location: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getNearbyUniversities(
      double lat, double lng) async {
    final apiKey = 'AIzaSyDW5iaBxFFZRwpY5vkM1zEELD_ZhV85uc0';
    final url =
        'https://maps.googleapis.com/maps/api/place/nearbysearch/json?location=$lat,$lng&radius=5000&type=university&key=$apiKey';
    SharedPreferences preferences = await SharedPreferences.getInstance();
    preferences.setDouble('latitude', lat);
    preferences.setDouble('longitude', lng);

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      final List universities = jsonData['results'];

      return universities
          .map((u) => {
                'name': u['name'],
                'address': u['vicinity'],
                'lat': u['geometry']['location']['lat'],
                'lng': u['geometry']['location']['lng'],
              })
          .toList();
    } else {
      throw Exception('Failed to fetch universities');
    }
  }

  void fetchAndShowUniversities() async {
    try {
      Position pos = await getCurrentLocation();
      List<Map<String, dynamic>> nearbyUnis =
          await getNearbyUniversities(pos.latitude, pos.longitude);

      univercityList = nearbyUnis.map((u) => u['name'] as String).toList();
      setState(() {});

      print('Nearby University Names: $univercityList');
    } catch (e) {
      print('Error: $e');
    }
  }

  String generateReferralCode(String firstName) {
    final random = DateTime.now().millisecondsSinceEpoch.remainder(10000);
    return '${firstName.toUpperCase()}$random';
  }

  Future<void> handleIncomingLink() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? referralCode = prefs.getString('referral_code');
      if (referralCode != null && referralCode.isNotEmpty) {
        _referralCodeController.text = referralCode;
      }
    } catch (e) {
      print('Error handling referral link: $e');
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    fetchAndShowUniversities();
    handleIncomingLink();
  }

  @override
  Widget build(BuildContext context) {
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
                                  child: _buildFormShell(context),
                                ),
                              ],
                            )
                          : Column(
                              children: [
                                _buildBrandPanel(isWide: false),
                                const SizedBox(height: 20),
                                _buildFormShell(context),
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
            'Create a stronger Get Fit account experience',
            style: GoogleFonts.poppins(
              color: _brandInk,
              fontSize: isWide ? 34 : 28,
              fontWeight: FontWeight.w700,
              height: 1.08,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Bring coaches, hosts, instructors, practitioners, and members into one polished signup flow with the same brand language users see across the app.',
            style: GoogleFonts.inter(
              color: _brandInk.withOpacity(0.72),
              fontSize: 14,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 24),
          _buildBrandPoint(
            icon: Icons.groups_rounded,
            title: 'Multi-role onboarding',
            subtitle:
                'Register users, hosts, judges, coaches, instructors, and practitioners from the same screen.',
          ),
          const SizedBox(height: 14),
          _buildBrandPoint(
            icon: Icons.local_fire_department_rounded,
            title: 'Aligned brand experience',
            subtitle:
                'Use the same orange and green identity users already recognize across the dashboard.',
          ),
          const SizedBox(height: 14),
          _buildBrandPoint(
            icon: Icons.shield_outlined,
            title: 'Clear account setup',
            subtitle:
                'Keep legal acknowledgement, practitioner type, and referral capture visible and organized.',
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

  Widget _buildFormShell(BuildContext context) {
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
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sign up',
              style: GoogleFonts.poppins(
                color: _brandInk,
                fontSize: 28,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Complete the profile details below to create a branded Get Fit Eat Well account.',
              style: GoogleFonts.inter(
                color: _brandInk.withOpacity(0.66),
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < 540;
                if (compact) {
                  return Column(
                    children: [
                      _buildNameField(
                        controller: _firstNameController,
                        label: 'First Name',
                        hint: 'Enter Your First Name',
                      ),
                      const SizedBox(height: 12),
                      _buildNameField(
                        controller: _lastNameController,
                        label: 'Last Name',
                        hint: 'Enter Your Last Name',
                      ),
                    ],
                  );
                }

                return Row(
                  children: [
                    Expanded(
                      child: _buildNameField(
                        controller: _firstNameController,
                        label: 'First Name',
                        hint: 'Enter Your First Name',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildNameField(
                        controller: _lastNameController,
                        label: 'Last Name',
                        hint: 'Enter Your Last Name',
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 12),
            TextInputField(
              controller: _emailController,
              labelText: 'Email',
              hintText: 'Enter Your Email',
              prefixIcon: Icons.email,
              prefixIconColor: AppColors.primaryText,
              validator: (String? value) {
                if (value == null || value.isEmpty) {
                  return 'Email is required';
                } else if (!RegExp(r'\S+@\S+\.\S+').hasMatch(value)) {
                  return 'Enter a valid email address';
                } else if (value.length > 100) {
                  return 'Email cannot exceed 100 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            _buildDatePicker(
              context: context,
              label: 'Birth Date',
              controller: _dateController,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please select a date';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            DropdownField(
              labelText: 'Employment Status',
              hintText: 'Select Employment Status',
              items: const ['Student', 'Employed', 'Unemployed'],
              selectedValue: _employmentStatus,
              onChanged: (String? newValue) {
                setState(() {
                  _employmentStatus = newValue!;
                  _isEmployed = _employmentStatus == 'Employed';
                  _isStudent = _employmentStatus == 'Student';
                });
              },
              prefixIcon: Icons.work,
              prefixIconColor: AppColors.primaryText,
            ),
            const SizedBox(height: 12),
            TextInputField(
              obscureText: _obscurePassword,
              controller: _passwordController,
              labelText: 'Password',
              hintText: 'Enter Your Password',
              prefixIcon: Icons.lock,
              prefixIconColor: AppColors.primaryText,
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
              validator: (String? value) {
                if (value == null || value.isEmpty) {
                  return 'Password is required';
                } else if (value.length < 6) {
                  return 'Password must be at least 6 characters';
                } else if (value.length > 100) {
                  return 'Password cannot exceed 100 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            DropdownField(
              labelText: 'Role',
              hintText: 'Select Role',
              items: const [
                'User',
                'Host',
                'Judge',
                'Coach',
                'Instructor',
                'Practitioner',
              ],
              selectedValue: _selectedRole,
              onChanged: (String? newValue) {
                if (newValue != null) {
                  setState(() {
                    _selectedRole = newValue;
                    _isEnableCoachService = _selectedRole == 'Coach';
                    _isPractitioner = _selectedRole == 'Practitioner';
                  });
                }
              },
              prefixIcon: Icons.person,
              prefixIconColor: AppColors.primaryText,
            ),
            const SizedBox(height: 12),
            TextInputField(
              controller: _referralCodeController,
              labelText: 'Referral Code',
              hintText: 'Enter Referral Code',
              prefixIcon: Icons.card_giftcard,
              prefixIconColor: AppColors.primaryText,
              validator: (String? value) => null,
            ),
            const SizedBox(height: 12),
            if (_isStudent)
              RawAutocomplete<String>(
                textEditingController: _univercityName,
                focusNode: FocusNode(),
                optionsBuilder: (TextEditingValue textEditingValue) {
                  if (textEditingValue.text.isEmpty) {
                    return const Iterable<String>.empty();
                  }
                  return univercityList.where((String option) {
                    return option.toLowerCase().contains(
                          textEditingValue.text.toLowerCase(),
                        );
                  });
                },
                fieldViewBuilder: (
                  BuildContext context,
                  TextEditingController textController,
                  FocusNode focusNode,
                  VoidCallback onFieldSubmitted,
                ) {
                  return TextField(
                    controller: textController,
                    focusNode: focusNode,
                    decoration: InputDecoration(
                      labelText: 'Select Your University',
                      hintText: 'Select Your University',
                      labelStyle: GoogleFonts.inter(
                        color: _brandInk,
                        fontWeight: FontWeight.w600,
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF8FBF4),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: const BorderSide(
                          color: Color(0xFFDDE7D2),
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: const BorderSide(
                          color: Color(0xFFDDE7D2),
                        ),
                      ),
                    ),
                  );
                },
                optionsViewBuilder: (
                  BuildContext context,
                  AutocompleteOnSelected<String> onSelected,
                  Iterable<String> options,
                ) {
                  return Align(
                    alignment: Alignment.topLeft,
                    child: Material(
                      elevation: 6.0,
                      borderRadius: BorderRadius.circular(16),
                      child: SizedBox(
                        height: 220.0,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(8.0),
                          itemCount: options.length,
                          itemBuilder: (BuildContext context, int index) {
                            final String option = options.elementAt(index);
                            return ListTile(
                              title: Text(option),
                              onTap: () {
                                onSelected(option);
                              },
                            );
                          },
                        ),
                      ),
                    ),
                  );
                },
                onSelected: (String selection) {
                  debugPrint('You selected: $selection');
                },
              ),
            if (_isEnableCoachService) ...[
              const SizedBox(height: 16),
              TextInputField(
                controller: _coachServiceController,
                validator: (String? val) => null,
                labelText: 'My Services',
                prefixIcon: Icons.miscellaneous_services_outlined,
                prefixIconColor: AppColors.primaryText,
                hintText: 'My Services',
              ),
            ],
            if (_isEmployed) ...[
              const SizedBox(height: 16),
              TextInputField(
                controller: _proficiencyController,
                validator: (String? val) => null,
                labelText: 'Profession',
                prefixIcon: Icons.work,
                prefixIconColor: AppColors.primaryText,
                hintText: 'Enter Profession',
              ),
            ],
            if (_isPractitioner) ...[
              const SizedBox(height: 16),
              DropdownField(
                labelText: 'Practitioner Type',
                hintText: 'Select Practitioner Type',
                items: const [
                  'Chiropractor',
                  'Dentist',
                  'Nurse Practitioner',
                  'Massage Therapist',
                  'Social Worker',
                  'Therapist (Licensed Professional Counselor, LMFT, etc.)',
                  'Medical Doctor',
                  'Doctor of Osteopathy',
                  'Physician Assistant',
                  'Psychiatrist',
                  'Psychologist',
                  'Occupational Therapist',
                  'Physical Therapist',
                  'Speech-Language Pathologist',
                  'Optometrist',
                  'Podiatrist',
                  'Registered Nurse',
                  'Dietitian / Nutritionist',
                  'Acupuncturist',
                  'Audiologist',
                  'Radiologic Technologist',
                  'Respiratory Therapist',
                  'Clinical Laboratory Scientist / Medical Technologist',
                  'Pharmacist',
                  'Home Health Aide',
                  'Art Therapist',
                  'Recreational Therapist',
                  'Addiction Counselor',
                  'Behavior Analyst',
                ],
                selectedValue: _selectedPractitioner,
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    setState(() {
                      _selectedPractitioner = newValue;
                    });
                  }
                },
                prefixIcon: Icons.shopping_bag_sharp,
                prefixIconColor: AppColors.primaryText,
              ),
            ],
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  activeColor: _brandOrange,
                  value: _isAccepted,
                  onChanged: (bool? value) {
                    setState(() {
                      _isAccepted = value ?? false;
                    });
                  },
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 11),
                    child: RichText(
                      text: TextSpan(
                        style: GoogleFonts.inter(
                          color: _brandInk,
                          fontSize: 13,
                          height: 1.45,
                        ),
                        children: [
                          const TextSpan(
                            text: 'I agree to the Get Fit Eat Well ',
                          ),
                          TextSpan(
                            text: 'User Agreement',
                            style: GoogleFonts.inter(
                              color: _brandOrange,
                              fontWeight: FontWeight.w700,
                            ),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        TermsAndPrivacyScreen(),
                                  ),
                                );
                              },
                          ),
                          const TextSpan(text: ' and '),
                          TextSpan(
                            text: 'Privacy Policy',
                            style: GoogleFonts.inter(
                              color: _brandOrange,
                              fontWeight: FontWeight.w700,
                            ),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        TermsAndPrivacyScreen(),
                                  ),
                                );
                              },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildSignUpButton(context),
          ],
        ),
      ),
    );
  }

  Widget _buildNameField({
    required TextEditingController controller,
    required String label,
    required String hint,
  }) {
    return TextInputField(
      controller: controller,
      labelText: label,
      hintText: hint,
      prefixIcon: Icons.person,
      prefixIconColor: AppColors.primaryText,
      validator: (String? value) {
        if (value == null || value.isEmpty) {
          return '$label is required';
        } else if (value.length < 2) {
          return '$label must be at least 2 characters';
        } else if (value.length > 50) {
          return '$label cannot exceed 50 characters';
        }
        return null;
      },
    );
  }

  Future<void> _signUp(BuildContext context, FireAuthProvider auth) async {
    if (_formKey.currentState?.validate() ?? false) {
      if (!_isAccepted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text("You must accept the terms and conditions to sign up."),
          ),
        );
        return; // Stop the sign-up process
      }
      bool success = await auth.register(
        email: _emailController.text,
        password: _passwordController.text,
      );
      if (success) {
        try {
          print("User UID: ${auth.currentUser?.uid}");
          // SharedPreferences prefs = await SharedPreferences.getInstance();
          final referredBy = _referralCodeController.text.trim();

          String? referredByUserId;
          if (referredBy.isNotEmpty) {
            final refSnapshot = await _firestore
                .collection("users")
                .where("referralCode", isEqualTo: referredBy)
                .limit(1)
                .get();

            if (refSnapshot.docs.isNotEmpty) {
              referredByUserId = refSnapshot.docs.first.id;
            }
          }

          await _firestore.collection("users").doc(auth.currentUser?.uid).set(
                ProfileModel(
                  firstName: _firstNameController.text,
                  lastName: _lastNameController.text,
                  email: _emailController.text,
                  role: _selectedRole.toString(),
                  total_coins: 25,
                  birthdate: _dateController.text,
                  employmentStatus: _proficiencyController.text,
                  coachService: _coachServiceController.text,
                  universityName: _univercityName.text,
                  referralCode: generateReferralCode(_firstNameController.text),
                  referredBy: referredByUserId ?? "",
                  photoUrl: '',
                  colorHistory: [],
                  notes: [],
                  practitionerType: _selectedPractitioner,
                ).toFirestore(),
              );
          Navigator.pushReplacementNamed(context, '/onboarding_screen');
        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("An error occurred: ${e.toString()}")),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("An error occurred: ${auth.errorMessage}")),
        );
      }
    }
  }

  Widget _buildSignUpButton(BuildContext context) {
    return Consumer<FireAuthProvider>(
      builder: (context, auth, child) {
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () async {
              await _signUp(context, auth);
            },
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(54),
              backgroundColor: _brandOrange,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            child: auth.isLoading
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.2,
                    ),
                  )
                : Text(
                    'Create Account',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
          ),
        );
      },
    );
  }

  void _selectDate(BuildContext context) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) {
        DateTime selectedDate = DateTime.now();
        return Container(
          height: 250,
          color: Colors.white,
          child: Column(
            children: [
              SizedBox(
                height: 200,
                child: CupertinoDatePicker(
                  initialDateTime: DateTime(2000, 1, 1),
                  mode: CupertinoDatePickerMode.date,
                  onDateTimeChanged: (dateValue) {
                    selectedDate = dateValue;
                  },
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _dateController.text =
                        "${selectedDate.year}-${selectedDate.month}-${selectedDate.day}";
                  });
                  Navigator.pop(context);
                },
                child: Text("Confirm"),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDatePicker({
    required BuildContext context,
    required String label,
    required TextEditingController controller,
    required String? Function(String?) validator,
  }) {
    return TextFormField(
      readOnly: true,
      decoration: InputDecoration(
        labelText: label,
        hintText: 'Please select Birth Date',
        filled: true,
        fillColor: const Color(0xFFF8FBF4),
        labelStyle: GoogleFonts.inter(
          color: _brandInk,
          fontWeight: FontWeight.w600,
        ),
        hintStyle: GoogleFonts.inter(
          color: _brandInk.withOpacity(0.55),
        ),
        prefixIcon: Icon(
          Icons.cake,
          color: _brandGreen,
        ),
        suffixIcon: const Icon(
          Icons.calendar_today_rounded,
          color: _brandOrange,
          size: 20,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: Color(0xFFDDE7D2),
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: _brandGreen,
            width: 1.6,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: Color(0xFFDDE7D2),
            width: 1,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: Colors.red,
            width: 2,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: Colors.red,
            width: 2,
          ),
        ),
        errorStyle: const TextStyle(
          color: Colors.red,
          fontWeight: FontWeight.bold,
        ),
      ),
      onTap: () => _selectDate(context),
      controller: controller,
      validator: validator,
    );
  }
}
