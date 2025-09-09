// ignore_for_file: use_build_context_synchronously

import 'dart:convert';
import 'dart:io';
import 'dart:js' as js;
import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:gitfit_admin/user_auth/text_input_field.dart';
import 'package:gitfit_admin/widget/ternmandcondtion/termandcondtion.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart' show TapGestureRecognizer;
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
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

  File? _identityImage;
  final ImagePicker _picker = ImagePicker();
  String? _date;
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
      if(referralCode != null && referralCode.isNotEmpty){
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
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(height: 20),
              // Text(
              //   "Not have account?",
              //   style: TextStyle(fontSize: 18.sp, color: AppColors.primaryText),
              // ),
              Text(
                "Signup",
                style: TextStyle(
                    color: AppColors.primaryColor,
                    fontSize: 26,
                    fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 12),
              Padding(
                padding: EdgeInsets.all(10.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.45,
                            child: TextInputField(
                              controller: _firstNameController,
                              // focusNode: _fullNameFocusNode,
                              labelText: 'First Name',
                              hintText: 'Enter Your First Name',
                              prefixIcon: Icons.person,
                              prefixIconColor: AppColors.primaryText,
                              validator: (String? value) {
                                if (value == null || value.isEmpty) {
                                  return 'First name is required';
                                } else if (value.length < 2) {
                                  return 'First name must be at least 2 characters';
                                } else if (value.length > 50) {
                                  return 'First name cannot exceed 50 characters';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 10,),
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.45,
                            child: TextInputField(
                                controller: _lastNameController,
                                labelText: 'Last Name',
                                hintText: 'Enter Your Last Name',
                                prefixIcon: Icons.person,
                                prefixIconColor: AppColors.primaryText,
                                validator: (String? value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Last name is required';
                                  } else if (value.length < 2) {
                                    return 'Last name must be at least 2 characters';
                                  } else if (value.length > 50) {
                                    return 'Last name cannot exceed 50 characters';
                                  }
                                  return null;
                                }),
                          ),
                        ],
                      ),
                      SizedBox(height: 12),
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
                      SizedBox(
                        height: 12,
                      ),

                      _buildDatePicker(
                        context: context,
                        label: "Birth Date",
                        controller: _dateController,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Please select a date";
                          }
                          return null;
                        },
                      ),

                      SizedBox(height: 12),
                      DropdownField(
                        labelText: "Employment Status",
                        hintText: "Select Employment Status",
                        items: ["Student", "Employed", "Unemployed"],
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
                      SizedBox(
                        height: 12,
                      ),

                      TextInputField(
                          obscureText: _obscurePassword,
                          controller: _passwordController,
                          labelText: 'Password',
                          hintText: 'Enter Your Password',
                          prefixIcon: Icons.lock,
                          prefixIconColor: AppColors.primaryText,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: Colors.black, // Icon color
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
                          }),
                      SizedBox(height: 12),
                      DropdownField(
                        labelText: "Role",
                        hintText: "Select Role",
                        items: [
                          "User",
                          "Host",
                          "Judge",
                          "Coach",
                          "Instructor",
                          "Practitioner"
                        ],
                        selectedValue: _selectedRole,
                        onChanged: (String? newValue) {
                          if (newValue != null) {
                            setState(() {
                              _selectedRole = newValue;
                              _isEnableCoachService = _selectedRole == "Coach";
                              _isPractitioner = _selectedRole == "Practitioner";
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
                        validator: (String? value) {},
                      ),
                      // CustomTextField(
                      //   controller: _firstNameController,
                      //   hint: "First Name",
                      // ),
                      // SizedBox(height: 16.h),
                      //  CustomTextField(
                      //    controller: _lastNameController,
                      //   hint: "Last Name",
                      // ),
                      // SizedBox(height: 16.h),
                      //   CustomTextField(
                      //     controller: _emailController,
                      //    hint: "Email",
                      //  ),
                      const SizedBox(height: 12),
                      _isStudent
                          ? RawAutocomplete<String>(
                              textEditingController: _univercityName,
                              focusNode: FocusNode(),
                              optionsBuilder:
                                  (TextEditingValue textEditingValue) {
                                // Filter the list based on user input
                                if (textEditingValue.text.isEmpty) {
                                  return const Iterable<
                                      String>.empty(); // Don't show anything initially
                                }
                                return univercityList.where((String option) {
                                  return option.toLowerCase().contains(
                                      textEditingValue.text.toLowerCase());
                                });
                              },
                              fieldViewBuilder: (BuildContext context,
                                  TextEditingController textController,
                                  FocusNode focusNode,
                                  VoidCallback onFieldSubmitted) {
                                return TextField(
                                  controller: textController,
                                  focusNode: focusNode,
                                  // hintText: "Select Your University",
                                  // labelText: "Select Your University",
                                  // validator: (p0) {},
                                  // prefixIcon: Icons.school,
                                  // prefixIconColor: AppColors.primaryText,

                                  decoration: InputDecoration(
                                    labelText: 'Select Your University',
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    hintText: "Select Your University",
                                  ),
                                );
                              },
                              optionsViewBuilder: (BuildContext context,
                                  AutocompleteOnSelected<String> onSelected,
                                  Iterable<String> options) {
                                return Align(
                                  alignment: Alignment.topLeft,
                                  child: Material(
                                    elevation: 4.0,
                                    child: SizedBox(
                                      height: 200.0, // Height for dropdown list
                                      child: ListView.builder(
                                        padding: EdgeInsets.all(8.0),
                                        itemCount: options.length,
                                        itemBuilder:
                                            (BuildContext context, int index) {
                                          final String option =
                                              options.elementAt(index);
                                          return ListTile(
                                            title: Text(option),
                                            onTap: () {
                                              onSelected(
                                                  option); // When the user selects an item
                                            },
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                );
                              },
                              onSelected: (String selection) {
                                print('You selected: $selection');
                              },
                            )
                          : SizedBox.shrink(),
                      SizedBox(height: 16),
                      _isEnableCoachService
                          ? TextInputField(
                              controller: _coachServiceController,
                              validator: (String? val) {},
                              labelText: 'My Services',
                              prefixIcon: Icons.miscellaneous_services_outlined,
                              prefixIconColor: AppColors.primaryText,
                              hintText: "My Services")
                          : SizedBox.shrink(),
                      SizedBox(height: 16),
                      _isEmployed
                          ? TextInputField(
                              controller: _proficiencyController,
                              validator: (String? val) {},
                              labelText: 'Profession',
                              prefixIcon: Icons.work,
                              prefixIconColor: AppColors.primaryText,
                              hintText: "Enter Profession")
                          : SizedBox.shrink(),
                      SizedBox(height: 16),
                      _isPractitioner
                          ? DropdownField(
                        labelText: "Practitioner Type",
                        hintText: "Select Practitioner Type",
                        items: const [
                          "Chiropractor",
                          "Dentist",
                          "Nurse Practitioner",
                          "Massage Therapist",
                          "Social Worker",
                          "Therapist (Licensed Professional Counselor, LMFT, etc.)",
                          "Medical Doctor",
                          "Doctor of Osteopathy",
                          "Physician Assistant",
                          "Psychiatrist",
                          "Psychologist",
                          "Occupational Therapist",
                          "Physical Therapist",
                          "Speech-Language Pathologist",
                          "Optometrist",
                          "Podiatrist",
                          "Registered Nurse",
                          "Dietitian / Nutritionist",
                          "Acupuncturist",
                          "Audiologist",
                          "Radiologic Technologist",
                          "Respiratory Therapist",
                          "Clinical Laboratory Scientist / Medical Technologist",
                          "Pharmacist",
                          "Home Health Aide",
                          "Art Therapist",
                          "Recreational Therapist",
                          "Addiction Counselor",
                          "Behavior Analyst",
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
                      )
                          : SizedBox.shrink(),
                      // SizedBox(height: 16),
                      // Text(
                      //   "Upload Health Insurance",
                      //   style: TextStyle(
                      //     fontSize: 16,
                      //     fontWeight: FontWeight.w500,
                      //     color: Colors.green,
                      //   ),
                      // ),
                      // SizedBox(height: 8),
                      // ElevatedButton.icon(
                      //   onPressed: () {
                      //     // Implement file picker logic here
                      //     _showImageSourceActionSheet((source) {
                      //       _pickImage(source, (image) {
                      //         setState(() {
                      //           _identityImage = image;
                      //         });
                      //       });
                      //     });
                      //   },
                      //   style: ElevatedButton.styleFrom(
                      //     backgroundColor: Colors.green, // Primary color
                      //     shape: RoundedRectangleBorder(
                      //       borderRadius: BorderRadius.circular(8),
                      //     ),
                      //     padding: EdgeInsets.symmetric(
                      //       vertical: 12,
                      //       horizontal: 16,
                      //     ),
                      //   ),
                      //   icon:
                      //       Icon(Icons.upload_file, color: Colors.white),
                      //   label: Row(
                      //     children: [
                      //       Text(
                      //         "Upload",
                      //         style: TextStyle(color: Colors.white),
                      //       ),
                      //     ],
                      //   ),
                      // ),
                      // _identityImage == null
                      //     ? Container()
                      //     : Container(
                      //         margin: EdgeInsets.symmetric(vertical: 10),
                      //         height: ScreenUtil().setHeight(100),
                      //         width: ScreenUtil().setWidth(100),
                      //         decoration: BoxDecoration(
                      //           border: Border.all(color: Colors.grey),
                      //           borderRadius: BorderRadius.circular(8),
                      //           image: _identityImage != null
                      //               ? DecorationImage(
                      //                   image: FileImage(_identityImage!),
                      //                   fit: BoxFit.cover)
                      //               : null,
                      //         ),
                      //       ),
                      // SizedBox(height: 16),

                      SizedBox(height: 16),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment
                            .center, // Vertically center align the children
                        children: [
                          Checkbox(
                            activeColor: AppColors.primaryColor,
                            value: _isAccepted,
                            onChanged: (bool? value) {
                              setState(() {
                                _isAccepted = value ?? false;
                              });
                            },
                          ),
                          Flexible(
                            child: RichText(
                              text: TextSpan(
                                style: TextStyle(color: Colors.black),
                                children: [
                                  TextSpan(
                                      text: "I agree to the Get Fit Eat Well "),
                                  TextSpan(
                                      text: "User Agreement",
                                      style: TextStyle(
                                        decoration: TextDecoration.none,
                                        color: AppColors.primaryColor,
                                      ),
                                      recognizer: TapGestureRecognizer()
                                        ..onTap = () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                                builder: (context) =>
                                                    TermsAndPrivacyScreen()),
                                          );
                                        }),
                                  TextSpan(text: " and "),
                                  TextSpan(
                                      text: "Privacy Policy",
                                      style: TextStyle(
                                        decoration: TextDecoration.none,
                                        color: AppColors.primaryColor,
                                      ),
                                      recognizer: TapGestureRecognizer()
                                        ..onTap = () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                                builder: (context) =>
                                                    TermsAndPrivacyScreen()),
                                          );
                                        }),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 24),
                      _buildSignUpButton(context),
                      SizedBox(height: 16),
                      // buildLoginOption(context),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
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
          String? referredBy = _referralCodeController.text.trim().toString();

          String? referredByUserId;
          if (referredBy != null) {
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
          Navigator.pushReplacementNamed(
            context, '/onboarding_screen');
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
        return ElevatedButton(
          onPressed: () async {
            await _signUp(context, auth);
          },
          style: ElevatedButton.styleFrom(
            minimumSize: Size(MediaQuery.of(context).size.width, 50),
            maximumSize: Size(MediaQuery.of(context).size.width, 50),
            backgroundColor: Colors.black,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(5)),
            ),
          ),
          child: Text(
            'Sign Up',
            style: TextStyle(color: Colors.white),
          ),
        );
      },
    );
  }

  Future<void> _pickImage(ImageSource source, Function(File?) setImage) async {
    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      setImage(File(pickedFile.path));
    }
  }

  void _showImageSourceActionSheet(Function(ImageSource) onSourceSelected) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Container(
            padding: EdgeInsets.all(10.0),
            height: 150,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                    onSourceSelected(ImageSource.camera);
                  },
                  child: Card(
                    elevation: 3,
                    child: Container(
                      width: 100,
                      padding: EdgeInsets.all(10),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.camera, size: 40),
                          SizedBox(height: 10),
                          Text('Camera', style: TextStyle(fontSize: 16)),
                        ],
                      ),
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                    onSourceSelected(ImageSource.gallery);
                  },
                  child: Card(
                    elevation: 3,
                    child: Container(
                      width: 100,
                      padding: EdgeInsets.all(10),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.photo_library, size: 40),
                          SizedBox(height: 10),
                          Text('Gallery', style: TextStyle(fontSize: 16)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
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
        labelText: "Birth Date",
        hintText: "Please select Birth Date",
        labelStyle: Theme.of(context)
            .textTheme
            .bodyMedium!
            .copyWith(color: AppColors.primaryText),
        hintStyle: Theme.of(context)
            .textTheme
            .bodySmall!
            .copyWith(color: AppColors.primaryText),
        prefixIcon: Icon(
          Icons.cake,
          color: AppColors.primaryText,
        ),
        // suffixIcon: suffixIcon,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: AppColors.primaryText,
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: AppColors.primaryText,
            width: 2,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: AppColors.primaryText,
            width: 1,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: Colors.red,
            width: 2,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: Colors.red,
            width: 2,
          ),
        ),
        errorStyle: TextStyle(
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
