import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import '../../shared/custom_button.dart';

class PersonalInfoUpdate extends StatefulWidget {
  const PersonalInfoUpdate({super.key});

  @override
  _PersonalInfoUpdateState createState() => _PersonalInfoUpdateState();
}

class _PersonalInfoUpdateState extends State<PersonalInfoUpdate> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? userId;
  bool isLoading = true;
  String? healthInsuranceAnswer;
  String? primaryCarePhysicianAnswer;
  int totalCoins = 0;

  final Map<String, int> healthInsuranceCoins = {
    'Private Insurance': 5,
    'Medicare': 7,
    'Medicaid': 6,
    'No Insurance': 3,
    'Other': 4,
  };

  final Map<String, int> primaryCarePhysicianCoins = {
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
        List<dynamic> responses = snapshot["Personal & Insurance Information"];

        if (responses.isNotEmpty && responses[0] is Map<String, dynamic>) {
          List<dynamic> healthInsuranceAnswers = responses[0]["answer"];
          List<dynamic> primaryCareAnswers = responses[1]["answer"];

          String fetchedHealthInsurance = healthInsuranceAnswers.isNotEmpty
              ? healthInsuranceAnswers[0].toString()
              : '';

          String fetchedPrimaryCarePhysician = primaryCareAnswers.isNotEmpty
              ? primaryCareAnswers[0].toString()
              : '';

          if (mounted) {
            setState(() {
              healthInsuranceAnswer = fetchedHealthInsurance;
              primaryCarePhysicianAnswer = fetchedPrimaryCarePhysician;
              totalCoins = snapshot["totalCoins"] ?? 0;
              isLoading = false;
            });
          }

          print("Fetched Data: ${snapshot.data()}");
          print("Health Insurance Answer: $fetchedHealthInsurance");
          print("Primary Care Physician Answer: $fetchedPrimaryCarePhysician");
        } else {
          print("Unexpected Firestore format: $responses");
          if (mounted) {
            setState(() => isLoading = false);
          }
        }
      } else {
        if (mounted) {
          setState(() => isLoading = false);
        }
      }
    } catch (e) {
      print("Error fetching data: $e");
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> updateDatabase() async {
    if (userId == null) return;

    try {
      EasyLoading.show(status: 'Updating...');

      DocumentSnapshot snapshot =
      await _firestore.collection("userResponses").doc(userId).get();

      if (!snapshot.exists) return;

      List<dynamic> responses = snapshot["Personal & Insurance Information"];
      int oldTotalCoins = snapshot["totalCoins"] ?? 0;

      int oldHealthCoins = healthInsuranceCoins[responses[0]["answer"][0]] ?? 0;
      int oldPrimaryCoins =
          primaryCarePhysicianCoins[responses[1]["answer"][0]] ?? 0;

      int newHealthCoins =
          healthInsuranceCoins[healthInsuranceAnswer ?? ""] ?? 0;
      int newPrimaryCoins =
          primaryCarePhysicianCoins[primaryCarePhysicianAnswer ?? ""] ?? 0;

      int newTotalCoins = oldTotalCoins -
          oldHealthCoins -
          oldPrimaryCoins +
          newHealthCoins +
          newPrimaryCoins;

      responses[0]["answer"] = [healthInsuranceAnswer]; // Store as array
      responses[0]["coins"] = newHealthCoins;
      responses[1]["answer"] = [primaryCarePhysicianAnswer]; // Store as array
      responses[1]["coins"] = newPrimaryCoins;

      await _firestore.collection("userResponses").doc(userId).update({
        "Personal & Insurance Information": responses,
        "totalCoins": newTotalCoins,
      });

      if (mounted) {
        setState(() {
          totalCoins = newTotalCoins;
        });
      }

      EasyLoading.dismiss();
      Navigator.pop(context,true);
    } catch (e) {
      print("Error updating database: $e");
      EasyLoading.dismiss();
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
                'Personal & Insurance Information',
                style:
                TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Text(
                'What type of health insurance do you have?',
                style:
                TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              ...healthInsuranceCoins.keys.map(
                    (option) => RadioListTile<String>(
                  title: Text(option),
                  value: option,
                  groupValue: healthInsuranceAnswer,
                  onChanged: (value) {
                    if (mounted) {
                      setState(() {
                        healthInsuranceAnswer = value!;
                      });
                    }
                  },
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Do you currently have a primary care physician (PCP)?',
                style:
                TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              ...primaryCarePhysicianCoins.keys.map(
                    (option) => RadioListTile<String>(
                  title: Text(option),
                  value: option,
                  groupValue: primaryCarePhysicianAnswer,
                  onChanged: (value) {
                    if (mounted) {
                      setState(() {
                        primaryCarePhysicianAnswer = value!;
                      });
                    }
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
