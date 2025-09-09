


import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../utils/colors.dart';

class FitnessEventList extends StatelessWidget {
  final bool isUser;
  const FitnessEventList({super.key, required this.isUser});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        foregroundColor: const Color(0xFF76B927),
        centerTitle: true,
        title: const Text("Fitness Challenges"),
      ),
      body: Stack(
        alignment: Alignment.bottomRight,
        children: [
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('fitnessChallenges') // Updated collection name
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return const Center(
                    child: Text('No fitness challenges available.'));
              }

              return ListView(
                padding: const EdgeInsets.all(8),
                children: snapshot.data!.docs.map((doc) {
                  // Fetch challenge fields
                  final name = doc['name'] ?? '';
                  final type = doc['type'] ?? '';
                  final startDate = (doc['startDate'] as Timestamp).toDate();
                  final endDate = (doc['endDate'] as Timestamp).toDate();
                  final minAge = doc['minAge'] ?? '';
                  final fitnessLevel = doc['fitnessLevel'] ?? '';
                  final leaderboardType = doc['leaderboardType'] ?? '';
                  final entryFee = doc['entryFee'] ?? 0.0;
                  final isPublic = doc['isPublic'] ?? true;

                  return GestureDetector(
                    onTap: () async {
                      // Navigate to challenge details
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 10, horizontal: 20),
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border:
                              Border.all(color: Colors.grey.withOpacity(0.5))),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                name,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Chip(
                                label: Text(
                                  type,
                                  style: const TextStyle(color: Colors.white),
                                ),
                                backgroundColor: AppColors.primaryColor ,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(
                                Icons.calendar_today,
                                size: 16,
                                color: Colors.grey,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${DateFormat('MMM dd, yyyy').format(startDate)} - ${DateFormat('MMM dd, yyyy').format(endDate)}',
                                style: TextStyle(
                                  color: Colors.grey[700],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(
                                Icons.leaderboard,
                                size: 16,
                                color: Colors.grey,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                leaderboardType,
                                style: TextStyle(
                                  color: Colors.grey[700],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(
                                Icons.fitness_center,
                                size: 16,
                                color: Colors.grey,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Level: $fitnessLevel',
                                style: TextStyle(
                                  color: Colors.grey[700],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(
                                Icons.attach_money,
                                size: 16,
                                color: Colors.grey,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                entryFee > 0 ? '\$$entryFee' : 'Free',
                                style: TextStyle(
                                  color: Colors.grey[700],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerRight,
                            child: ElevatedButton(
                              onPressed: () async {
                                // Add your join challenge logic here
                                DocumentSnapshot userSnapshot =
                                    await FirebaseFirestore.instance
                                        .collection('users')
                                        .doc(FirebaseAuth
                                            .instance.currentUser!.uid)
                                        .get();

                                List joinedChallenges = [];
                                try {
                                  joinedChallenges =
                                      userSnapshot['joinedChallenges'] ?? [];
                                } catch (e) {
                                  joinedChallenges = [];
                                }

                                if (joinedChallenges.contains(doc.id)) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text(
                                            'You already joined this challenge')),
                                  );
                                  return;
                                }

                                // Add to user's joined challenges
                                await FirebaseFirestore.instance
                                    .collection('users')
                                    .doc(FirebaseAuth.instance.currentUser!.uid)
                                    .update({
                                  'joinedChallenges':
                                      FieldValue.arrayUnion([doc.id])
                                });

                                // Update challenge participants
                                await doc.reference.update({
                                  'participants': FieldValue.arrayUnion(
                                      [FirebaseAuth.instance.currentUser!.uid])
                                });

                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text(
                                          'Successfully joined challenge')),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.black,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(25),
                                ),
                              ),
                              child: const Text(
                                'View Challenge',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
