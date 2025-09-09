import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../utils/colors.dart';
import '../host/createfiness.dart';

class Userfitnesslist extends StatelessWidget {
  final bool isUser;
  const Userfitnesslist({super.key, required this.isUser});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        // foregroundColor: AppColors.primary,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Fitness Challenges",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: Colors.black87,
          ),
        ),
      ),
      body: Column(
        children: [
          // Poll Section
          // _buildPollSection(),
          
          // Challenges Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                const Text(
                  "All Challenges",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // Challenges List
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('fitnessChallenges')
                  .where('isPublic', isEqualTo: true) // Get public challenges
                  .orderBy('startDate', descending: true)
                  .snapshots(),
              builder: (context, publicSnapshot) {
                // Second stream for private challenges specific to this client
                return StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('fitnessChallenges')
                      .where('participants', arrayContains: FirebaseAuth.instance.currentUser!.uid) // Private challenges for this client
                      .orderBy('startDate', descending: true)
                      .snapshots(),
                  builder: (context, privateSnapshot) {
                    // Handle loading states
                    if (publicSnapshot.connectionState == ConnectionState.waiting ||
                        privateSnapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    // Handle errors
                    if (publicSnapshot.hasError || privateSnapshot.hasError) {
                      return Center(child: SelectableText('Error: ${publicSnapshot.error ?? privateSnapshot.error}'));
                    }

                    // Combine and deduplicate challenges
                    final publicChallenges = publicSnapshot.hasData ? publicSnapshot.data!.docs : [];
                    final privateChallenges = privateSnapshot.hasData ? privateSnapshot.data!.docs : [];

                    // Merge lists and remove duplicates
                    final allChallenges = [...publicChallenges, ...privateChallenges];
                    final uniqueChallenges = allChallenges.fold<Map<String, DocumentSnapshot>>(
                      {},
                          (map, doc) => map..putIfAbsent(doc.id, () => doc),
                    ).values.toList();

                    if (uniqueChallenges.isEmpty) {
                      return _buildEmptyState("No challenges available");
                    }

                    return ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: uniqueChallenges.map((doc) {
                        return _buildChallengeCard(doc, context);
                      }).toList(),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const CreateFitnessChallenge(),
            ),
          );
        },
        backgroundColor: Colors.black,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildPollSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
         Text(
            "Daily Poll",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryColor,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            "Have you done yoga before?",
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                    foregroundColor: AppColors.primaryColor,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text("Yes",style: TextStyle(color: Colors.white),),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[200],
                    foregroundColor: Colors.black,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text("No"),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            "42 votes",
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildChallengeCard(DocumentSnapshot doc, BuildContext context) {
    final name = doc['name'] ?? 'Challenge';
    final startDate = (doc['startDate'] as Timestamp).toDate();
    final endDate = (doc['endDate'] as Timestamp).toDate();
    final participants = '${doc['participants'] ?? ''}';
    final user = FirebaseAuth.instance.currentUser;

    final isOngoing = startDate.isBefore(DateTime.now()) && endDate.isAfter(DateTime.now());

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Challenge Image with fallback
          // ClipRRect(
          //   borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
          //   child: Container(
          //     height: 150,
          //     color: Colors.grey[200],
          //     child: imageUrl.isNotEmpty
          //         ? Image.network(
          //             imageUrl,
          //             fit: BoxFit.cover,
          //             errorBuilder: (context, error, stackTrace) => 
          //                 _buildPlaceholderImage(),
          //           )
          //         : _buildPlaceholderImage(),
          //   ),
          // ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isOngoing)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      "Ongoing",
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.whiteColor,
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      '${DateFormat('MMM d').format(startDate)} - ${DateFormat('MMM d, yyyy').format(endDate)}',
                      style: TextStyle(
                        color: Colors.grey[700],
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.people_outline, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      '',
                      style: TextStyle(
                        color: Colors.grey[700],
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _handleJoinChallenge(doc, context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: participants.contains(user!.uid) ? Colors.grey : Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 12,
                      children: [
                        if (participants.contains(user.uid))
                          ...[
                            Icon(Icons.check),
                            Text( 'Joined', style: TextStyle(color: Colors.white))
                          ]
                        else
                            Text( 'Join Challenge', style: TextStyle(color: Colors.white))
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholderImage() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.fitness_center, size: 40, color: Colors.grey[400]),
          const SizedBox(height: 8),
          Text(
            "Fitness Challenge",
            style: TextStyle(color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.fitness_center, size: 50, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(color: Colors.grey[500], fontSize: 16),
          ),
        ],
      ),
    );
  }

  Future<void> _handleJoinChallenge(DocumentSnapshot doc, BuildContext context) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please sign in to join challenges')),
        );
        return;
      }

      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      final data  = userDoc.data();

      if (data == null){
        debugPrint("user not exists in user collection");
        return;
      }

      List joinedChallenges = [];//userDoc['joinedChallenges'] ?? [];
      if (data.containsKey('joinedChallenges')){
        joinedChallenges = data['joinedChallenges'];
      }

      if (joinedChallenges.contains(doc.id) && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('You already joined this challenge')),
        );
        return;
      }

      // Update user's joined challenges
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .update({
        'joinedChallenges': FieldValue.arrayUnion([doc.id])
      });

      // Update challenge participants
      await doc.reference.update({
        'participants': FieldValue.arrayUnion([user.uid])
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Successfully joined challenge!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error joining challenge: ${e.toString()}')),
      );
    }
  }
}