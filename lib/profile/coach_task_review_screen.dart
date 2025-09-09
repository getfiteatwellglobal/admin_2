import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../model/to_do_list_model.dart';


class CoachTaskReviewScreen extends StatelessWidget {
  final String clientId;
  final String clientName;

  const CoachTaskReviewScreen({
    super.key,
    required this.clientId,
    required this.clientName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Tasks for $clientName'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users_task')
            .doc(clientId)
            .collection('wellness_tasks')
            .where('assignedBy', isEqualTo: 'coach:${FirebaseAuth.instance.currentUser!.uid}')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final tasks = snapshot.data!.docs.map((doc) => Task.fromMap(doc.data() as Map<String, dynamic>)).toList();

          if (tasks.isEmpty) {
            return const Center(child: Text('No tasks assigned yet'));
          }

          return ListView.builder(
            itemCount: tasks.length,
            itemBuilder: (context, index) {
              final task = tasks[index];
              return Card(
                margin: const EdgeInsets.all(8),
                child: ExpansionTile(
                  title: Text(task.name),
                  subtitle: Text(task.completed ? 'Completed' : 'Pending'),
                  trailing: task.completed
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : const Icon(Icons.pending, color: Colors.orange),
                  children: [
                    if (task.questions.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Questions & Answers:',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 10),
                            ...task.questions.map((question) => Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    question.questionText,
                                    style: const TextStyle(fontWeight: FontWeight.w500),
                                  ),
                                  Text(
                                    question.answer ?? 'Not answered',
                                    style: TextStyle(
                                      color: question.answer != null
                                          ? Colors.green
                                          : Colors.grey,
                                    ),
                                  ),
                                  const Divider(),
                                ],
                              ),
                            )).toList(),
                          ],
                        ),
                      )
                    else
                      const Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Text('No questions for this task'),
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}