import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class SleepLogScreen extends StatefulWidget {
  const SleepLogScreen({super.key});

  @override
  State<SleepLogScreen> createState() => _SleepLogScreenState();
}

class _SleepLogScreenState extends State<SleepLogScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  double? sleeps;
  DateTime? _updatedAt;

  Future<void> _fetchSleepLog() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      final doc = await _firestore.collection('healthkittarget').doc(user.uid).get();

      if (doc.exists) {
        final data = doc.data();
        setState(() {
          sleeps = data?['sleepHours'];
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
    _fetchSleepLog();
  }

  @override
  Widget build(BuildContext context) {
    final formattedDate = _updatedAt != null
        ? DateFormat('MMM d, yyyy – h:mm a').format(_updatedAt!)
        : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Steps Log'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: sleeps != null
            ? Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 3,
          child: ListTile(
            leading: const Icon(Icons.bed, color: Colors.black),
            title: const Text("Sleeps Hours"),
            subtitle: Text(
              "Total : $sleeps Hours \nCreated on: $formattedDate",
              style: const TextStyle(height: 1.5),
            ),
          ),
        )
            : const Center(child: Text("No steps log available.")),
      ),
    );
  }
}
