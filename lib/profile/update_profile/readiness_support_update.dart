import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

import '../../shared/custom_button.dart';
import '../../shared/customtextfield.dart';

class ReadinessSupportUpdate extends StatefulWidget {
  const ReadinessSupportUpdate({super.key});

  @override
  State<ReadinessSupportUpdate> createState() => _ReadinessSupportUpdateState();
}

class _ReadinessSupportUpdateState extends State<ReadinessSupportUpdate> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? userId;
  bool isLoading = true;
  String? readinessAnswer;
  List<String> supportServicesAnswers = [];
  String otherSupport = "";
  int totalCoins = 0;

  final Map<String, int> readinessCoins = {
    'Very ready': 5,
    'Somewhat ready': 3,
    'Unsure': 2,
    'Not ready': 1,
  };

  final Map<String, int> supportServicesCoins = {
    'Nutrition coaching': 4,
    'Fitness programs': 5,
    'Mental health support': 3,
    'Stress management techniques': 3,
    'Group activities (e.g., classes, support groups)': 2,
    'Other': 0,
  };

  final TextEditingController otherCtrl = TextEditingController();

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
      DocumentSnapshot snapshot = await _firestore.collection("userResponses").doc(userId).get();

      if (snapshot.exists) {
        List<dynamic> responses = snapshot["Readiness & Support"];
        setState(() {
          readinessAnswer = responses[0]["answer"][0];
          supportServicesAnswers = List<String>.from(responses[1]["answer"]);
          otherSupport = responses[1]["other"] ?? "";
          totalCoins = snapshot["totalCoins"] ?? 0;
          otherCtrl.text = otherSupport;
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
      DocumentSnapshot snapshot = await _firestore.collection("userResponses").doc(userId).get();

      if (!snapshot.exists) {
        EasyLoading.dismiss();
        return;
      }

      List<dynamic> responses = snapshot["Readiness & Support"];
      int oldTotalCoins = snapshot["totalCoins"] ?? 0;

      int oldReadinessCoins = readinessCoins[responses[0]["answer"]] ?? 0;
      int oldSupportServicesCoins = responses[1]["answer"]
          .fold(0, (sum, item) => sum + (supportServicesCoins[item] ?? 0));

      int newReadinessCoins = readinessCoins[readinessAnswer ?? ""] ?? 0;
      int newSupportServicesCoins = supportServicesAnswers.fold(
          0, (sum, item) => sum + (supportServicesCoins[item] ?? 0));

      int newTotalCoins = oldTotalCoins - oldReadinessCoins - oldSupportServicesCoins + newReadinessCoins + newSupportServicesCoins;

      responses[0]["answer"] = readinessAnswer;
      responses[0]["coins"] = newReadinessCoins;
      responses[1]["answer"] = supportServicesAnswers;
      responses[1]["other"] = otherCtrl.text;
      responses[1]["coins"] = newSupportServicesCoins;

      await _firestore.collection("userResponses").doc(userId).update({
        "Readiness & Support": responses,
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
                'Readiness & Support',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Text(
                'How ready are you to make changes to improve your health?',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              ...readinessCoins.keys.map(
                    (option) => RadioListTile<String>(
                  title: Text(option),
                  value: option,
                  groupValue: readinessAnswer,
                  onChanged: (value) {
                    setState(() {
                      readinessAnswer = value!;
                    });
                  },
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Which of the following services or support do you need? (Select all that apply)',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              ...supportServicesCoins.keys.map(
                    (option) => ListTile(
                  title: Text(option),
                  leading: Checkbox(
                    value: supportServicesAnswers.contains(option),
                    onChanged: (isChecked) {
                      setState(() {
                        if (isChecked == true) {
                          supportServicesAnswers.add(option);
                        } else {
                          supportServicesAnswers.remove(option);
                        }
                      });
                    },
                  ),
                ),
              ),
              if (supportServicesAnswers.contains('Other'))
                CustomTextField(
                  controller: otherCtrl,
                  hint: "Write Message",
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