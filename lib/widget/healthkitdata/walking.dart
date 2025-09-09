import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:gitfit_admin/widget/healthkitdata/steps_log_screen.dart';

class WalkingWidget extends StatefulWidget {
  const WalkingWidget({super.key});

  @override
  State<WalkingWidget> createState() => _WalkingWidgetState();
}

class _WalkingWidgetState extends State<WalkingWidget> {
  int _stepCount = 0;
  TextEditingController steps = TextEditingController(text: '1000');

  void _incrementSteps() {
    setState(() {
      _stepCount++;
    });
  }

  void _decrementSteps() {
    setState(() {
      if (_stepCount > 0) {
        _stepCount--;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Steps Goal',
          style: TextStyle(color: Colors.black, fontSize: 20),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: ElevatedButton(
                onPressed: () {
                  Navigator.push(context,
                      MaterialPageRoute(builder: (context) => StepsLogScreen()));
                },
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white
                ),
                child: Text(
                  'Steps Log',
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
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  _buildStepCounter(
                    label: 'Steps',
                    initialValue: _stepCount,
                    onIncrement: _incrementSteps,
                    onDecrement: _decrementSteps,
                  ),
                ],
              ),
            ),
          ),
          Center(
            child: ElevatedButton(
              onPressed: () async {
                await saveHealthDataToFirestore();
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
    );
  }

  Widget _buildStepCounter({
    required String label,
    required int initialValue,
    required VoidCallback onIncrement,
    required VoidCallback onDecrement,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF333333),
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'Recommended',
              style: TextStyle(
                fontSize: 14,
                color: Colors.black,
              ),
            ),
          ],
        ),
        SizedBox(
          width: 75,
          child: TextField(
            controller: steps,
            decoration: InputDecoration(
                border:
                OutlineInputBorder(borderRadius: BorderRadius.circular(5))),
          ),
        )
        // Row(
        //   children: [
        //     IconButton(
        //       onPressed: onDecrement,
        //       icon: const Icon(Icons.remove),
        //     ),
        //     Container(
        //       width: 80,
        //       height: 40,
        //       alignment: Alignment.center,
        //       decoration: BoxDecoration(
        //         border: Border.all(color: Colors.grey),
        //         borderRadius: BorderRadius.circular(8),
        //       ),
        //       child: Text(
        //         '$initialValue',
        //         style: const TextStyle(fontSize: 16),
        //       ),
        //     ),
        //     IconButton(
        //       onPressed: onIncrement,
        //       icon: const Icon(Icons.add),
        //     ),
        //   ],
        // ),
      ],
    );
  }

  Future<void> saveHealthDataToFirestore() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User not logged in')),
      );
      return;
    }

    try {
      // Prepare health data with only stepsTaken
      final healthData = {
        'stepsTaken': int.tryParse(steps.text), // Use the current step count
        'updatedAt': FieldValue.serverTimestamp(), // Add a timestamp
      };

      // Update only the stepsTaken field in Firestore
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
            content: const Text("Steps data updated successfully!"),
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
            content: Text("Failed to update steps data: $e"),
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
