import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../utils/colors.dart';

class FitnessChallenge {
  final String name;
  final String type;
  final String description;
  final DateTime startDate;
  final DateTime endDate;
  final int minAge;
  final String gender;
  final String fitnessLevel;
  final String leaderboardType;
  final double? entryFee;
  final String rewards;
  final String rules;
  final String submissionMethod;
  final bool isPublic;

  FitnessChallenge({
    required this.name,
    required this.type,
    required this.description,
    required this.startDate,
    required this.endDate,
    required this.minAge,
    required this.gender,
    required this.fitnessLevel,
    required this.leaderboardType,
    this.entryFee,
    required this.rewards,
    required this.rules,
    required this.submissionMethod,
    required this.isPublic,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'type': type,
      'description': description,
      'startDate': startDate,
      'endDate': endDate,
      'minAge': minAge,
      'gender': gender,
      'fitnessLevel': fitnessLevel,
      'leaderboardType': leaderboardType,
      'entryFee': entryFee,
      'rewards': rewards,
      'rules': rules,
      'submissionMethod': submissionMethod,
      'isPublic': isPublic,
    };
  }
}

class CreateFitnessChallenge extends StatefulWidget {
  final String? participantsId;
  const CreateFitnessChallenge({super.key, this.participantsId});

  @override
  _CreateFitnessChallengeState createState() => _CreateFitnessChallengeState();
}

class _CreateFitnessChallengeState extends State<CreateFitnessChallenge> {
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();

  // Form fields
  String? _challengeName;
  String? _challengeType;
  String? _description;
  DateTime? _startDate;
  DateTime? _endDate;
  int? _minAge;
  String _gender = 'Any';
  String? _fitnessLevel;
  String? _leaderboardType;
  double? _entryFee;
  String? _rewards;
  String? _rules;
  String? _submissionMethod;
  bool _isPublic = true;

  final List<String> _challengeTypes = [
    'Max Rep Challenge',
    '1 Mile Run',
    'Plank Hold',
    'Pull-Up Push-Up',
    'Max Strength (Lift More Than Body Weight)',
    'Weight Loss',
  ];

  final List<String> _genders = ['Any', 'Male', 'Female'];
  final List<String> _fitnessLevels = ['Beginner', 'Intermediate', 'Advanced'];
  final List<String> _leaderboardTypes = [
    'Total Score',
    'Time-Based',
    'Strength-Based (Reps/Weight)'
  ];
  final List<String> _submissionMethods = [
    'Auto-tracked (HealthKit/Strava/Fitbit)',
    'Video Proof Required',
    'Judge Verification'
  ];

  void _selectStartDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
        _startDate = picked;
      });
    }
  }

  void _selectEndDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: _startDate ?? DateTime.now(),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
        _endDate = picked;
      });
    }
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      if (_startDate == null || _endDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Please select both start and end dates')),
        );
        return;
      }

      FitnessChallenge challenge = FitnessChallenge(
        name: _challengeName!,
        type: _challengeType!,
        description: _description!,
        startDate: _startDate!,
        endDate: _endDate!,
        minAge: _minAge ?? 0,
        gender: _gender,
        fitnessLevel: _fitnessLevel!,
        leaderboardType: _leaderboardType!,
        entryFee: _entryFee,
        rewards: _rewards!,
        rules: _rules!,
        submissionMethod: _submissionMethod!,
        isPublic: widget.participantsId != null ? false : _isPublic,
      );

      try {
        DocumentReference docRef = await FirebaseFirestore.instance
            .collection('fitnessChallenges')
            .add(challenge.toJson());

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Fitness challenge created successfully!')),
        );

        if (widget.participantsId != null && widget.participantsId!.isNotEmpty) {
          await docRef.update({
            'participants': FieldValue.arrayUnion([widget.participantsId])
          });
        }
        Navigator.of(context).pop();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to create fitness challenge: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: GestureDetector(
          onTap: () {
            Navigator.pop(context);
          },
          child: Icon(
          Icons.arrow_back_ios,
          color: Colors.black
          ,
          ),
        ),
        title: const Text(
          'Create Fitness Challenge',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      foregroundColor: AppColors.primaryColor,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Container(
        decoration: const BoxDecoration(
          // gradient: LinearGradient(
          //   begin: Alignment.topCenter,
          //   end: Alignment.bottomCenter,
          //   colors: [
          //     Color(0xfff5f5f5),
          //     Color(0xffe8f5e9),
          //   ],
          // ),
        ),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
            
              Expanded(
                child: SingleChildScrollView(
                  controller: _scrollController,
                  padding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionHeader(
                        icon: Icons.fitness_center,
                        title: 'Challenge Name',
                        subtitle: 'Give your challenge a catchy name',
                      ),
                      _buildTextField(
                        label: 'e.g., "30-Day Plank Challenge"',
                        onSaved: (value) => _challengeName = value,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter challenge name';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 16),
                      _buildSectionHeader(
                        icon: Icons.category,
                        title: 'Challenge Type',
                        subtitle: 'Select the type of challenge',
                      ),
                      _buildSelectionGrid(
                        items: _challengeTypes,
                        selectedItem: _challengeType,
                        onChanged: (value) {
                          setState(() {
                            _challengeType = value;
                          });
                        },
                      ),
                      SizedBox(height: 16),
                      _buildSectionHeader(
                        icon: Icons.description,
                        title: 'Description',
                        subtitle: 'Describe your challenge in detail',
                      ),
                      _buildTextArea(
                        hintText:
                            'What is this challenge about? What will participants do?',
                        onSaved: (value) => _description = value,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter description';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 16),
                      _buildSectionHeader(
                        icon: Icons.calendar_today,
                        title: 'Challenge Duration',
                        subtitle: 'When does the challenge start and end?',
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: _buildDatePicker(
                              label: 'Start Date',
                              selectedDate: _startDate,
                              onTap: _selectStartDate,
                            ),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: _buildDatePicker(
                              label: 'End Date',
                              selectedDate: _endDate,
                              onTap: _selectEndDate,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16),
                      _buildSectionHeader(
                        icon: Icons.assignment_ind,
                        title: 'Entry Requirements',
                        subtitle: 'Who can participate in this challenge?',
                      ),
                      _buildTextField(
                        label: 'Minimum Age (e.g., 18)',
                        keyboardType: TextInputType.number,
                        onSaved: (value) =>
                            _minAge = int.tryParse(value ?? '0'),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter minimum age';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 8),
                      _buildSectionSubtitle('Gender'),
                      _buildSegmentedControl(
                        options: _genders,
                        selectedOption: _gender,
                        onChanged: (value) {
                          setState(() {
                            _gender = value;
                          });
                        },
                      ),
                      SizedBox(height: 8),
                      _buildSectionSubtitle('Fitness Level'),
                      _buildSegmentedControl(
                        options: _fitnessLevels,
                        selectedOption: _fitnessLevel,
                        onChanged: (value) {
                          setState(() {
                            _fitnessLevel = value;
                          });
                        },
                      ),
                      SizedBox(height: 16),
                      _buildSectionHeader(
                        icon: Icons.leaderboard,
                        title: 'Leaderboard Type',
                        subtitle: 'How will participants be ranked?',
                      ),
                      _buildSelectionGrid(
                        items: _leaderboardTypes,
                        selectedItem: _leaderboardType,
                        onChanged: (value) {
                          setState(() {
                            _leaderboardType = value;
                          });
                        },
                      ),
                      SizedBox(height: 16),
                      _buildSectionHeader(
                        icon: Icons.attach_money,
                        title: 'Entry Fee (Optional)',
                        subtitle: 'Is there a fee to join this challenge?',
                      ),
                      _buildTextField(
                        label: 'Amount in \$ (e.g., 10.00)',
                        keyboardType: TextInputType.number,
                        onSaved: (value) =>
                            _entryFee = double.tryParse(value ?? '0'),
                        prefixIcon:
                            Icon(Icons.attach_money, color: Colors.grey[600]),
                      ),
                      SizedBox(height: 16),
                      _buildSectionHeader(
                        icon: Icons.card_giftcard,
                        title: 'Rewards & Prizes',
                        subtitle: 'What will winners receive?',
                      ),
                      _buildTextArea(
                        hintText:
                            'Describe prizes, trophies, badges, or other rewards',
                        onSaved: (value) => _rewards = value,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter rewards';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 16),
                      _buildSectionHeader(
                        icon: Icons.rule,
                        title: 'Challenge Rules',
                        subtitle:
                            'What are the rules participants must follow?',
                      ),
                      _buildTextArea(
                        hintText: 'List all important rules and guidelines',
                        onSaved: (value) => _rules = value,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter rules';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 16),
                      _buildSectionHeader(
                        icon: Icons.cloud_upload,
                        title: 'Submission Method',
                        subtitle: 'How will participants submit their results?',
                      ),
                      _buildSelectionList(
                        items: _submissionMethods,
                        selectedItem: _submissionMethod,
                        onChanged: (value) {
                          setState(() {
                            _submissionMethod = value;
                          });
                        },
                      ),
                      SizedBox(height: 16),
                      _buildSectionHeader(
                        icon: Icons.visibility,
                        title: 'Challenge Visibility',
                        subtitle: 'Who can see and join this challenge?',
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 6,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: SwitchListTile(
                          title: Text(
                            _isPublic
                                ? 'Public Challenge'
                                : 'Private Challenge',
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              color: Colors.grey[800],
                            ),
                          ),
                          subtitle: Text(
                            _isPublic
                                ? 'Anyone can discover and join this challenge'
                                : 'Only invited users can join this challenge',
                          ),
                          value: _isPublic,
                          onChanged: (value) {
                            setState(() {
                              _isPublic = value;
                            });
                          },
                          activeColor: const Color(0xff64b231),
                        ),
                      ),
                      SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 10,
                      offset: Offset(0, -2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // Expanded(
                    //   child: _buildActionButton(
                    //     text: 'Preview',
                    //     icon: Icons.remove_red_eye,
                    //     onPressed: () {
                    //       // Preview functionality
                    //     },
                    //     backgroundColor: Colors.grey[600]!,
                    //   ),
                    // ),
                    SizedBox(width: 16),
                    Expanded(
                      child: _buildActionButton(
                        text: 'Create',
                      
                        onPressed: _submitForm,
                        backgroundColor: const Color(0xff64b231),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: const Color(0xff64b231),
            size: 24,
          ),
          SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionSubtitle(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 4),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: Colors.grey[700],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    String? hintText,
    TextInputType? keyboardType,
    Widget? prefixIcon,
    required void Function(String?) onSaved,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        labelStyle: TextStyle(color: Colors.grey[600]),
        hintStyle: TextStyle(color: Colors.grey[400]),
        prefixIcon: prefixIcon,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: const Color(0xff64b231),
            width: 1.5,
          ),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      keyboardType: keyboardType,
      onSaved: onSaved,
      validator: validator,
      style: TextStyle(
        fontSize: 14,
        color: Colors.grey[800],
      ),
    );
  }

  Widget _buildTextArea({
    String? hintText,
    required void Function(String?) onSaved,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      maxLines: 4,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(color: Colors.grey[400]),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: const Color(0xff64b231),
            width: 1.5,
          ),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
      ),
      onSaved: onSaved,
      validator: validator,
      style: TextStyle(
        fontSize: 14,
        color: Colors.grey[800],
      ),
    );
  }

  Widget _buildDatePicker({
    required String label,
    required DateTime? selectedDate,
    required void Function() onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              selectedDate != null
                  ? "${selectedDate.toLocal()}".split(' ')[0]
                  : label,
              style: TextStyle(
                fontSize: 14,
                color:
                    selectedDate != null ? Colors.grey[800] : Colors.grey[500],
              ),
            ),
            Icon(
              Icons.calendar_today,
              color: const Color(0xff64b231),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectionGrid({
    required List<String> items,
    required String? selectedItem,
    required void Function(String) onChanged,
  }) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 3,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return InkWell(
          onTap: () => onChanged(item),
          child: Container(
            decoration: BoxDecoration(
              color: selectedItem == item
                  ? const Color(0xff64b231).withOpacity(0.1)
                  : Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: selectedItem == item
                    ? const Color(0xff64b231)
                    : Colors.grey[300]!,
                width: selectedItem == item ? 1.5 : 1,
              ),
            ),
            padding: EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 8,
            ),
            child: Center(
              child: Text(
                item,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: selectedItem == item
                      ? FontWeight.bold
                      : FontWeight.normal,
                  color: selectedItem == item
                      ? const Color(0xff64b231)
                      : Colors.grey[700],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSelectionList({
    required List<String> items,
    required String? selectedItem,
    required void Function(String) onChanged,
  }) {
    return Column(
      children: items.map((item) {
        return Padding(
          padding: EdgeInsets.only(bottom: 8),
          child: InkWell(
            onTap: () => onChanged(item),
            child: Container(
              decoration: BoxDecoration(
                color: selectedItem == item
                    ? const Color(0xff64b231).withOpacity(0.1)
                    : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: selectedItem == item
                      ? const Color(0xff64b231)
                      : Colors.grey[300]!,
                  width: selectedItem == item ? 1.5 : 1,
                ),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              child: Row(
                children: [
                  Icon(
                    selectedItem == item
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: selectedItem == item
                        ? const Color(0xff64b231)
                        : Colors.grey[500],
                    size: 20,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[800],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSegmentedControl({
    required List<String> options,
    required String? selectedOption,
    required void Function(String) onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      padding: EdgeInsets.all(4),
      child: Row(
        children: options.map((option) {
          final isSelected = selectedOption == option;
          return Expanded(
            child: InkWell(
              onTap: () => onChanged(option),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 2,
                            offset: Offset(0, 1),
                          ),
                        ]
                      : null,
                ),
                child: Center(
                  child: Text(
                    option,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected
                          ? const Color(0xff64b231)
                          : Colors.grey[600],
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildActionButton({
    required String text,
   
    required void Function() onPressed,
    required Color backgroundColor,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor,
        padding: EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 2,
        shadowColor: Colors.black12,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
       
          SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
