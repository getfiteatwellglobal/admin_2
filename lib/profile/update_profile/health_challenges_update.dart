import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

import '../../shared/custom_button.dart';

class HealthChallengesUpdate extends StatefulWidget {
  const HealthChallengesUpdate({super.key});

  @override
  _HealthChallengesUpdateState createState() => _HealthChallengesUpdateState();
}

class _HealthChallengesUpdateState extends State<HealthChallengesUpdate> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? userId;
  bool isLoading = true;
  List<String> healthChallengesAnswers = [];
  String? emotionalStateAnswer;
  int totalCoins = 0;

  final Map<String, int> healthChallengesCoins = {
    'Chronic pain': 5,
    'Mobility issues': 4,
    'Mental health challenges': 3,
    'Sleep issues': 2,
    'Fatigue': 4,
    'None of the above': 0,
  };

  final Map<String, int> emotionalStateCoins = {
    'Calm & relaxed': 5,
    'Occasionally stressed': 3,
    'Frequently stressed': 2,
    'Overwhelmed': 1,
  };

  @override
  void initState() {
    super.initState();
    userId = _auth.currentUser?.uid;
    if (userId != null) {
      fetchSavedData();
    }
  }

  Future<void> fetchSavedData() async {
    try {
      DocumentSnapshot snapshot =
      await _firestore.collection("userResponses").doc(userId).get();

      if (snapshot.exists) {
        List<dynamic> responses = snapshot["Health Challenges & Emotional Well-being"];
        setState(() {
          healthChallengesAnswers = List<String>.from(responses[0]["answer"]);
          emotionalStateAnswer = responses[1]["answer"][0];
          totalCoins = snapshot["totalCoins"] ?? 0;
        });
      }
    } catch (e) {
      print("Error fetching data: $e");
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> updateDatabase() async {
    if (userId == null) return;

    try {
      EasyLoading.show(status: 'Updating data...');
      DocumentSnapshot snapshot =
      await _firestore.collection("userResponses").doc(userId).get();

      if (!snapshot.exists) {
        EasyLoading.dismiss();
        return;
      }

      List<dynamic> responses = snapshot["Health Challenges & Emotional Well-being"];
      int oldTotalCoins = snapshot["totalCoins"] ?? 0;

      int oldHealthChallengesCoins =
      responses[0]["answer"].fold(0, (sum, item) => sum + (healthChallengesCoins[item] ?? 0));
      int oldEmotionalStateCoins = emotionalStateCoins[responses[1]["answer"]] ?? 0;

      int newHealthChallengesCoins =
      healthChallengesAnswers.fold(0, (sum, item) => sum + (healthChallengesCoins[item] ?? 0));
      int newEmotionalStateCoins = emotionalStateCoins[emotionalStateAnswer ?? ""] ?? 0;

      int newTotalCoins =
          oldTotalCoins - oldHealthChallengesCoins - oldEmotionalStateCoins + newHealthChallengesCoins + newEmotionalStateCoins;

      responses[0]["answer"] = healthChallengesAnswers;
      responses[0]["coins"] = newHealthChallengesCoins;
      responses[1]["answer"] = emotionalStateAnswer;
      responses[1]["coins"] = newEmotionalStateCoins;

      // Update Firestore
      await _firestore.collection("userResponses").doc(userId).update({
        "Health Challenges & Emotional Well-being": responses,
        "totalCoins": newTotalCoins,
      });

      setState(() {
        totalCoins = newTotalCoins;
      });

      EasyLoading.dismiss();
      Navigator.pop(context,true);
    } catch (e) {
      EasyLoading.dismiss();
      print("Error updating database: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return isLoading
        ? const Center(child: CircularProgressIndicator())
        : Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        centerTitle: true,
        title: const Text(
          'Update',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Health Challenges & Emotional Well-being',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Text(
                'Do you face any current health challenges? (Select all that apply)',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              ...healthChallengesCoins.keys.map(
                    (option) => ListTile(
                  title: Text(option),
                  leading: Checkbox(
                    value: healthChallengesAnswers.contains(option),
                    onChanged: (isChecked) {
                      setState(() {
                        if (isChecked == true) {
                          healthChallengesAnswers.add(option);
                        } else {
                          healthChallengesAnswers.remove(option);
                        }
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'How would you describe your emotional state?',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              ...emotionalStateCoins.keys.map(
                    (option) => RadioListTile<String>(
                  title: Text(option),
                  value: option,
                  groupValue: emotionalStateAnswer,
                  onChanged: (value) {
                    setState(() {
                      emotionalStateAnswer = value!;
                    });
                  },
                ),
              ),
              const SizedBox(height: 30),
              CustomButton(
                onPressed: updateDatabase,
                text: "Update",
              ),
            ],
          ),
        ),
      ),
    );
  }
}
