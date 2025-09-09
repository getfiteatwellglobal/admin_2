import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../asset.dart';

class JudgePage extends StatefulWidget {
  @override
  _JudgePageState createState() => _JudgePageState();
}

class _JudgePageState extends State<JudgePage> {
  final List<Map<String, dynamic>> _dishes = [
    {
      "name": "Luka",
      "image": AssetConstants.foodiimage,
      "completionTime": "12:30 PM",
      "platingScore": 0,
      "ingredientScore": 0,
      "votes": 0,
    },
    {
      "name": "Nina",
      "image": AssetConstants.foodiimage,
      "completionTime": "12:45 PM",
      "platingScore": 0,
      "ingredientScore": 0,
      "votes": 0,
    },
  ];

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF76B927),
        centerTitle: true,
        title: Text("Judge Page"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            ..._dishes.map((dish) {
              return Card(
                margin: const EdgeInsets.only(bottom: 16.0),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dish["name"],
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      Image.asset(
                        dish["image"],
                        height: 150,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "Completion Time: ${dish["completionTime"]}",
                        style: TextStyle(fontSize: 16),
                      ),
                      _buildJudgeScoring(dish),
                    ],
                  ),
                ),
              );
            }).toList(),
            const SizedBox(height: 20),
            const SizedBox(height: 10),
            _buildLeaderboard(),
            const SizedBox(height: 20),
            Center(
              child: ElevatedButton(
                onPressed: _submitScores,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                ),
                child: const Text(
                  "Submit Scores",
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildJudgeScoring(Map<String, dynamic> dish) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 10),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: Text("Plating (1-10):"),
            ),
            Expanded(
              child: Slider(
                value: dish["platingScore"].toDouble(),
                min: 0,
                max: 10,
                divisions: 10,
                label: dish["platingScore"].toString(),
                onChanged: (value) {
                  setState(() {
                    dish["platingScore"] = value.toInt();
                  });
                },
              ),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: Text("Ingredient Usage (1-10):"),
            ),
            Expanded(
              child: Slider(
                value: dish["ingredientScore"].toDouble(),
                min: 0,
                max: 10,
                divisions: 10,
                label: dish["ingredientScore"].toString(),
                onChanged: (value) {
                  setState(() {
                    dish["ingredientScore"] = value.toInt();
                  });
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLeaderboard() {
    // Sort dishes by combined score (judges' scores + audience votes)
    _dishes.sort((a, b) {
      int aScore = a["platingScore"] + a["ingredientScore"] + a["votes"];
      int bScore = b["platingScore"] + b["ingredientScore"] + b["votes"];
      return bScore.compareTo(aScore);
    });

    return Column(
      children: _dishes.map((dish) {
        int totalScore =
            dish["platingScore"] + dish["ingredientScore"] + dish["votes"];
        return ListTile(
          title: Text(dish["name"]),
          subtitle: Text("Total Score: $totalScore"),
          trailing: Text("Votes: ${dish["votes"]}"),
        );
      }).toList(),
    );
  }

  Future<void> _submitScores() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        // Save scores to Firestore
        for (var dish in _dishes) {
          await _firestore.collection("dishes").add({
            "name": dish["name"],
            "platingScore": dish["platingScore"],
            "ingredientScore": dish["ingredientScore"],
            "judgeId": user.uid, // Associate scores with the judge
            "timestamp": FieldValue.serverTimestamp(),
          });
        }

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Scores submitted successfully!"),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        // Handle case where user is not logged in
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("You must be logged in to submit scores."),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      // Handle errors
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to submit scores: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
