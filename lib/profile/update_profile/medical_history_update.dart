import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

import '../../shared/custom_button.dart';

class MedicalHistoryUpdate extends StatefulWidget {
  const MedicalHistoryUpdate({super.key});

  @override
  _MedicalHistoryUpdateState createState() => _MedicalHistoryUpdateState();
}

class _MedicalHistoryUpdateState extends State<MedicalHistoryUpdate> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? userId;
  bool isLoading = true;
  String? preExistingCondition;
  String? medicationUsage;
  int totalCoins = 0;

  final Map<String, int> conditionCoins = {
    'Diabetes': 5,
    'Hypertension (High Blood Pressure)': 6,
    'Heart Disease': 7,
    'Respiratory Issues': 4,
    'Depression, Anxiety)': 5,
    'Addiction  (Alcohol Smoking)': 3,
    'Other': 2,
    'None': 1,
  };

  final Map<String, int> medicationCoins = {
    'Yes': 4,
    'No': 2,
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
        List<dynamic> responses = snapshot["Medical History"];

        setState(() {
          preExistingCondition = responses[0]["answer"][0]; // Assuming the answer is an array
          medicationUsage = responses[1]["answer"][0]; // Assuming answer is an array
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

      List<dynamic> responses = snapshot["Medical History & Current Health"];
      int oldTotalCoins = snapshot["totalCoins"] ?? 0;

      // Get old coins
      int oldConditionCoins = conditionCoins[responses[0]["answer"][0]] ?? 0;
      int oldMedicationCoins = medicationCoins[responses[1]["answer"][0]] ?? 0;

      // Calculate new coins based on updated selections
      int newConditionCoins = conditionCoins[preExistingCondition ?? ""] ?? 0;
      int newMedicationCoins = medicationCoins[medicationUsage ?? ""] ?? 0;

      // Calculate new total coins
      int newTotalCoins = oldTotalCoins - oldConditionCoins - oldMedicationCoins + newConditionCoins + newMedicationCoins;

      // Update the responses with the new answers and coins
      responses[0]["answer"] = [preExistingCondition];
      responses[0]["coins"] = newConditionCoins;
      responses[1]["answer"] = [medicationUsage];
      responses[1]["coins"] = newMedicationCoins;

      await _firestore.collection("userResponses").doc(userId).update({
        "Medical History ": responses,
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
        title: const Text(
          'Update',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Medical History',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Text(
                'Do you have any pre-existing conditions?',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              ...conditionCoins.keys.map(
                    (option) => RadioListTile<String>(
                  title: Text(option),
                  value: option,
                  groupValue: preExistingCondition,
                  onChanged: (value) {
                    setState(() {
                      preExistingCondition = value!;
                    });
                  },
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Are you currently taking any medications?',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              ...medicationCoins.keys.map(
                    (option) => RadioListTile<String>(
                  title: Text(option),
                  value: option,
                  groupValue: medicationUsage,
                  onChanged: (value) {
                    setState(() {
                      medicationUsage = value!;
                    });
                  },
                ),
              ),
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
