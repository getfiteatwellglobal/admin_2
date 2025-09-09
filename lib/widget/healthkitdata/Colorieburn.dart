
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'log_workout_screen.dart';

class CalorieBurnWidget extends StatefulWidget {
  final double userWeight;
  final Function(double totalCaloriesBurned) onCaloriesCalculated;

  const CalorieBurnWidget({
    super.key,
    required this.userWeight,
    required this.onCaloriesCalculated,
  });

  @override
  State<CalorieBurnWidget> createState() => _CalorieBurnWidgetState();
}

class _CalorieBurnWidgetState extends State<CalorieBurnWidget> {
  final List<Map<String, dynamic>> _activities = [];
  final List<String> _selectedActivities = [];
  final Map<String, TextEditingController> _activityDurationControllers = {};
  final TextEditingController _heightController = TextEditingController();
  double currentWeightKg = 0.0;

  // MET values for activities
  final Map<String, double> _metValues = {
    'Walking': 3.5,
    'Running': 7.0,
    'Bicycling': 6.0,

    // Sports Activities
    'Sports': 7.0,
    'Basketball': 6.5,
    'Soccer': 7.0,
    'Tennis': 7.3,
    'Volleyball': 4.0,
    'Cricket': 5.0,
    'Golf': 4.8,
    'Baseball': 5.0,
    'Rugby': 8.3,

    // Fitness Activities
    'Running (Fast)': 9.8,
    'Cycling (Intense)': 8.0,
    'Swimming': 7.0,
    'Yoga': 3.0,
    'Weightlifting': 6.0,
    'Walking (Brisk)': 3.8,
    'Dancing': 5.5,
    'Hiking': 6.0,
    'Pilates': 3.5,
    'CrossFit': 8.0,
    'Aerobics': 7.3,
    'Zumba': 6.5,
    'Jump Rope': 10.0,
    'Rowing': 7.0,
    'Elliptical Trainer': 5.0,
    'Stair Climbing': 8.0,
    'Kickboxing': 8.5,
    'Martial Arts': 7.5,

    // Mind & Relaxation Activities
    'Meditation': 2.5,
    'Tai Chi': 3.0,
    'Breathing Exercises': 2.0,
    'Journaling': 1.5, // Estimated MET value
    'Reading': 1.3, // Estimated MET value
  };

  @override
  void dispose() {
    for (var controller in _activityDurationControllers.values) {
      controller.dispose();
    }
    _heightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Add Workout',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20, // Responsive font size
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => LogWorkoutScreen()));
                },
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white),
                child: Text(
                  'Workout Log',
                  style: TextStyle(color: Colors.white),
                )),
          )
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(8), // Responsive padding
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Activity Selection
              _buildActivitySelection(),
              SizedBox(height: 20), // Responsive height

              // Duration Input for Selected Activities
              if (_selectedActivities.isNotEmpty) ...[
                ..._selectedActivities.map((activity) {
                  return _buildInputField(
                    'Duration for $activity (minutes)',
                    'Enter duration...',
                    controller: _activityDurationControllers[activity],
                  );
                }),
                SizedBox(height: 20), // Responsive height
              ],

              // Add Activities Button
              Center(
                child: ElevatedButton(
                  onPressed: _addActivities,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(
                      vertical: 12, // Responsive padding
                      horizontal: 24, // Responsive padding
                    ),
                  ),
                  child: Text(
                    'Add Activities',
                    style: TextStyle(fontSize: 16), // Responsive font size
                  ),
                ),
              ),
              SizedBox(height: 20), // Responsive height

              // Tracked Activities List
              _buildActivityList(),

              // Save Health Data Button
              Center(
                child: ElevatedButton(
                  onPressed: () async {
                    await saveHealthDataToFirestore(
                      double.tryParse(_heightController.text) ?? 0.0,
                      widget.userWeight,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(
                      vertical: 12, // Responsive padding
                      horizontal: 24, // Responsive padding
                    ),
                  ),
                  child: Text(
                    'Save Health Data',
                    style: TextStyle(fontSize: 16), // Responsive font size
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActivitySelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Activity',
          style: TextStyle(
            fontSize: 16, // Responsive font size
            fontWeight: FontWeight.bold,
            color: const Color(0xFF333333),
          ),
        ),
        SizedBox(height: 10), // Responsive height

        DropdownButtonHideUnderline(
          child: DropdownButton2<String>(
            isExpanded: true,
            hint: Text(
              'Select an activity',
              style: TextStyle(fontSize: 14),
            ),
            value: _selectedActivities.isNotEmpty
                ? _selectedActivities.first
                : null,
            items: _metValues.keys.map((String activity) {
              return DropdownMenuItem<String>(
                value: activity,
                child: Text(
                  activity,
                  style: TextStyle(fontSize: 14),
                ),
              );
            }).toList(),
            onChanged: (String? selectedActivity) {
              if (selectedActivity != null) {
                setState(() {
                  _selectedActivities.clear();
                  _selectedActivities.add(selectedActivity);
                  _activityDurationControllers[selectedActivity] =
                      TextEditingController();
                });
              }
            },
            dropdownStyleData: DropdownStyleData(
              offset: const Offset(0, 20), // Offset dropdown downwards
              maxHeight: 400,
            ),
          ),
        )
      ],
    );
  }

  Widget _buildInputField(
      String label,
      String placeholder, {
        TextEditingController? controller,
      }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 16, // Responsive font size
            fontWeight: FontWeight.bold,
            color: const Color(0xFF333333),
          ),
        ),
        SizedBox(height: 5), // Responsive height
        TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: placeholder,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8), // Responsive radius
              borderSide: const BorderSide(color: Color(0xFFD3D3D3)),
            ),
            contentPadding: EdgeInsets.symmetric(
              vertical: 12, // Responsive padding
              horizontal: 16, // Responsive padding
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActivityList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 10), // Responsive height
        if (_activities.isEmpty)
          Text(
            '',
            style: TextStyle(
              fontSize: 14, // Responsive font size
              color: const Color(0xFF333333),
            ),
          ),
        if (_activities.isNotEmpty)
          ..._activities.map((activity) {
            return ListTile(
              title: Text(
                activity['activity'],
                style: TextStyle(fontSize: 16), // Responsive font size
              ),
              subtitle: Text(
                'Duration: ${activity['duration']} mins | Calories Burned: ${activity['caloriesBurned'].toStringAsFixed(1)} kcal',
                style: TextStyle(fontSize: 14), // Responsive font size
              ),
              trailing: IconButton(
                icon: Icon(
                  Icons.delete,
                  size: 24, // Responsive icon size
                  color: Colors.red,
                ),
                onPressed: () {
                  setState(() {
                    _activities.remove(activity);
                  });
                },
              ),
            );
          }),
      ],
    );
  }

  void _addActivities() {
    if (_selectedActivities.isEmpty) {
      return;
    }

    double totalCaloriesBurned = 0.0;

    for (var activity in _selectedActivities) {
      final durationController = _activityDurationControllers[activity];
      final duration = double.tryParse(durationController?.text ?? '') ?? 0.0;
      final metValue = _metValues[activity] ?? 0.0;

      // Calories Burned Formula: MET * weight (kg) * duration (hours)
      final caloriesBurned = metValue * widget.userWeight * (duration / 60);
      totalCaloriesBurned += caloriesBurned;

      setState(() {
        _activities.add({
          'activity': activity,
          'duration': duration,
          'caloriesBurned': caloriesBurned,
          'date': DateTime.now()
        });
      });
    }

    // Notify parent about total calories burned
    widget.onCaloriesCalculated(totalCaloriesBurned);

    // Show total calories burned
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Total Calories Burned: ${totalCaloriesBurned.toStringAsFixed(1)} kcal',
          style: TextStyle(fontSize: 14), // Responsive font size
        ),
      ),
    );

    setState(() {
      _selectedActivities.clear();
      for (var controller in _activityDurationControllers.values) {
        controller.clear();
      }
    });
  }

  Future<void> saveHealthDataToFirestore(double height, double weight) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User not logged in')),
      );
      return;
    }

    try {
      // Calculate total calories burned from activities
      double totalCaloriesBurned = _activities.fold(
        0.0,
            (sum, activity) => sum + activity['caloriesBurned'],
      );

      // Prepare health data with only the fields you want to update
      final healthData = {
        'totalCaloriesBurned': totalCaloriesBurned,
        'activities': FieldValue.arrayUnion(_activities),
        'weight': weight,
        'height': height,
        'createdAt': FieldValue.serverTimestamp(),
      };

      // Save or update health data in Firestore
      await FirebaseFirestore.instance
          .collection('healthkittarget')
          .doc(user.uid) // Use user ID as the document ID
          .set(healthData, SetOptions(merge: true)); // Merge with existing data

      // Show success dialog
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text("Success"),
            content: const Text("Health data saved successfully!"),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context); // Close dialog
                },
                child: const Text("OK"),
              ),
            ],
          );
        },
      );
    } catch (e) {
      // Show error message
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text("Error"),
            content: Text("Failed to save health data: $e"),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("OK"),
              ),
            ],
          );
        },
      );
    }
  }
}
