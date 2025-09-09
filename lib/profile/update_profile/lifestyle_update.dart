import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

import '../../shared/custom_button.dart';

class LifeStyleUpdate extends StatefulWidget {
  const LifeStyleUpdate({super.key});

  @override
  _LifeStyleUpdateState createState() => _LifeStyleUpdateState();
}

class _LifeStyleUpdateState extends State<LifeStyleUpdate> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? userId;
  bool isLoading = true;
  String? lifestyleAnswer;
  List<String> healthGoalsAnswers = [];
  int totalCoins = 0;

  final Map<String, int> lifestyleCoins = {
    'Active (regular exercise)': 5,
    'Moderately Active': 4,
    'Sedentary (little to no exercise)': 2,
    'Other': 3,
  };

  final Map<String, int> healthGoalsCoins = {
    'Weight loss': 3,
    'Get Fit': 4,
    'Stress management': 2,
    'Increase Flexibility': 3,
    'Chronic disease management': 5,
    'Eat Well Nutrition improvement': 3,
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
        List<dynamic> responses = snapshot["Lifestyle & Health Goals"];

        // Fetching lifestyle data from the first response
        setState(() {
          lifestyleAnswer = responses[0]["answer"][0]; // lifestyle answer
          healthGoalsAnswers = List<String>.from(responses[1]["answer"]); // health goals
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

      if (!snapshot.exists) return;

      List<dynamic> responses = snapshot["Lifestyle & Health Goals"];
      int oldTotalCoins = snapshot["totalCoins"] ?? 0;

      // Coins for the old selection
      int oldLifestyleCoins = lifestyleCoins[responses[0]["answer"]] ?? 0;
      int oldHealthGoalsCoins = responses[1]["answer"]
          .fold(0, (sum, item) => sum + (healthGoalsCoins[item] ?? 0));

      // Coins for the new selection
      int newLifestyleCoins = lifestyleCoins[lifestyleAnswer ?? ""] ?? 0;
      int newHealthGoalsCoins = healthGoalsAnswers.fold(
          0, (sum, item) => sum + (healthGoalsCoins[item] ?? 0));

      // Recalculate the total coins
      int newTotalCoins = oldTotalCoins -
          oldLifestyleCoins -
          oldHealthGoalsCoins +
          newLifestyleCoins +
          newHealthGoalsCoins;

      // Update the Firestore data
      responses[0]["answer"] = lifestyleAnswer;
      responses[0]["coins"] = newLifestyleCoins;
      responses[1]["answer"] = healthGoalsAnswers;
      responses[1]["coins"] = newHealthGoalsCoins;

      await _firestore.collection("userResponses").doc(userId).update({
        "Lifestyle & Health Goals": responses,
        "totalCoins": newTotalCoins,
      });

      setState(() {
        totalCoins = newTotalCoins;
      });
      EasyLoading.dismiss();
      Navigator.pop(context,true);
    } catch (e) {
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
        centerTitle: true,
        backgroundColor: Colors.white,
        title: const Text(
          'Update',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Lifestyle & Health Goals',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              // Lifestyle question
              const Text(
                'Which of the following best describes your lifestyle?',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              ...lifestyleCoins.keys.map(
                    (option) => RadioListTile<String>(
                  title: Text(option),
                  value: option,
                  groupValue: lifestyleAnswer, // pre-selected option
                  onChanged: (value) {
                    setState(() {
                      lifestyleAnswer = value!;
                    });
                  },
                ),
              ),

              const SizedBox(height: 16),

              // Health goals question
              const Text(
                'What are your primary health goals? (Select up to 3)',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              ...healthGoalsCoins.keys.map(
                    (option) => ListTile(
                  title: Text(option),
                  leading: Checkbox(
                    value: healthGoalsAnswers.contains(option), // pre-select based on stored answers
                    onChanged: (isChecked) {
                      setState(() {
                        if (isChecked == true) {
                          if (healthGoalsAnswers.length < 3) {
                            healthGoalsAnswers.add(option);
                          }
                        } else {
                          healthGoalsAnswers.remove(option);
                        }
                      });
                    },
                  ),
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
