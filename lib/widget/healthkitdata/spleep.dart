// widgets/sleep_widget.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:gitfit_admin/widget/healthkitdata/sleep_log_screen.dart';

class SleepWidget extends StatefulWidget {
  const SleepWidget({super.key});

  @override
  State<SleepWidget> createState() => _SleepWidgetState();
}

class _SleepWidgetState extends State<SleepWidget> {
  double _sleepHours = 0;

  void _incrementSleep() {
    setState(() {
      _sleepHours += 0.5;
    });
  }

  void _decrementSleep() {
    setState(() {
      if (_sleepHours > 0) {
        _sleepHours -= 0.5;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Sleep Goal',
          style: TextStyle(color: Colors.black, fontSize: 20),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: ElevatedButton(
                onPressed: () {
                  Navigator.push(context,
                      MaterialPageRoute(builder: (context) => SleepLogScreen()));
                },
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white
                ),
                child: Text(
                  'Sleep Log',
                  style: TextStyle(color: Colors.white),
                )),
          )
        ],
      ),
      body: Stack(
        children: [
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 10),
                  _buildSleepTracker(
                    label: 'Sleep Hours',
                    initialValue: _sleepHours,
                    onIncrement: _incrementSleep,
                    onDecrement: _decrementSleep,
                  ),
                ],
              ),
            ),
          ),
          Center(
            child: ElevatedButton(
              onPressed: () async {
                await saveSleepDataToFirestore();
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
                'Save Sleep Data',
                style: TextStyle(fontSize: 16), // Responsive font size
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSleepTracker({
    required String label,
    required double initialValue,
    required VoidCallback onIncrement,
    required VoidCallback onDecrement,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF333333),
                )),
            const SizedBox(height: 5),
            const Text(
              'Recommended: 7-9 hours',
              style: TextStyle(
                fontSize: 14,
                color: Colors.black,
              ),
            ),
          ],
        ),
        Row(
          children: [
            IconButton(
              onPressed: onDecrement,
              icon: const Icon(Icons.remove),
            ),
            Container(
              width: 65,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                initialValue.toStringAsFixed(1),
                style: TextStyle(fontSize: 16),
              ),
            ),
            IconButton(
              onPressed: onIncrement,
              icon: const Icon(Icons.add),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> saveSleepDataToFirestore() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User not logged in')),
      );
      return;
    }

    try {
      // Prepare sleep data
      final sleepData = {
        'sleepHours': _sleepHours, // Use the current sleep hours
        'updatedAt': FieldValue.serverTimestamp(), // Add a timestamp
      };

      // Update only the sleepHours field in Firestore
      await FirebaseFirestore.instance
          .collection('healthkittarget')
          .doc(user.uid) // Use user ID as the document ID
          .set(sleepData, SetOptions(merge: true)); // Merge with existing data

      // Show success dialog
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text("Success"),
            content: const Text("Sleep data updated successfully!"),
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
            content: Text("Failed to update sleep data: $e"),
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
