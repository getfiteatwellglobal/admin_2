import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class WaterLogScreen extends StatefulWidget {
  const WaterLogScreen({super.key});

  @override
  State<WaterLogScreen> createState() => _WaterLogScreenState();
}

class _WaterLogScreenState extends State<WaterLogScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  int? _waterIntake;
  DateTime? _updatedAt;

  Future<void> _fetchWaterLog() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      final doc = await _firestore.collection('healthkittarget').doc(user.uid).get();

      if (doc.exists) {
        final data = doc.data();
        setState(() {
          _waterIntake = data?['waterIntake'];
          _updatedAt = (data?['updatedAt'] as Timestamp?)?.toDate();
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to fetch water log: $e')),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchWaterLog();
  }

  @override
  Widget build(BuildContext context) {
    final formattedDate = _updatedAt != null
        ? DateFormat('MMM d, yyyy – h:mm a').format(_updatedAt!)
        : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Water Log'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _waterIntake != null
            ? Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 3,
          child: ListTile(
            leading: const Icon(Icons.local_drink, color: Colors.blueAccent),
            title: const Text("Water Intake"),
            subtitle: Text(
              "Amount: $_waterIntake glasses\nCreated on: $formattedDate",
              style: const TextStyle(height: 1.5),
            ),
          ),
        )
            : const Center(child: Text("No water log available.")),
      ),
    );
  }
}
