import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminCreateWorkoutScreen extends StatefulWidget {
  const AdminCreateWorkoutScreen({super.key});

  @override
  State<AdminCreateWorkoutScreen> createState() =>
      _AdminCreateWorkoutScreenState();
}

class _AdminCreateWorkoutScreenState extends State<AdminCreateWorkoutScreen> {
  final TextEditingController _bodyPartController = TextEditingController();
  final TextEditingController _exerciseController = TextEditingController();

  String? _selectedBodyPartId;

  Future<void> _showBodyPartDialog({String? docId, String? existingName}) async {
    _bodyPartController.text = existingName ?? '';
    final isEdit = existingName != null;

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(isEdit ? 'Edit Body Part' : 'Add Body Part'),
        content: TextField(
          controller: _bodyPartController,
          decoration: const InputDecoration(hintText: 'Body Part Name'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final name = _bodyPartController.text.trim();
              if (name.isEmpty) return;
              if (isEdit) {
                await FirebaseFirestore.instance
                    .collection('workoutData')
                    .doc(docId)
                    .update({'name': name});
              } else {
                await FirebaseFirestore.instance.collection('workoutData').add({
                  'name': name,
                  'exercises': [],
                  'timestamp': FieldValue.serverTimestamp(),
                });
              }
              _bodyPartController.clear();
              Navigator.pop(context);
            },
            child: Text(isEdit ? 'Update' : 'Add'),
          ),
        ],
      ),
    );
  }

  Future<void> _showExerciseDialog(String bodyPartId, {String? currentExercise}) async {
    _exerciseController.text = currentExercise ?? '';
    final isEdit = currentExercise != null;

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(isEdit ? 'Edit Exercise' : 'Add Exercise'),
        content: TextField(
          controller: _exerciseController,
          decoration: const InputDecoration(hintText: 'Exercise Name'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final name = _exerciseController.text.trim();
              if (name.isEmpty) return;

              final docRef = FirebaseFirestore.instance.collection('workoutData').doc(bodyPartId);
              final doc = await docRef.get();
              final exercises = List<String>.from(doc['exercises']);

              if (isEdit) {
                exercises.remove(currentExercise);
              }

              exercises.add(name);
              await docRef.update({'exercises': exercises});
              _exerciseController.clear();
              Navigator.pop(context);
            },
            child: Text(isEdit ? 'Update' : 'Add'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete({
    required String title,
    required String content,
    required VoidCallback onConfirm,
  }) async {
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              onConfirm();
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Widget _buildBodyPartsList() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('workoutData')
          .orderBy('timestamp', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

        final bodyParts = snapshot.data!.docs;

        return ListView.builder(
          itemCount: bodyParts.length,
          itemBuilder: (context, index) {
            final doc = bodyParts[index];
            final id = doc.id;
            final name = doc['name'];
            final exercises = List<String>.from(doc['exercises']);

            return Card(
              margin: const EdgeInsets.symmetric(vertical: 8),
              elevation: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Body Part Header
                  ListTile(
                    title: Row(
                      children: [
                        const Icon(Icons.fitness_center),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Body Part: $name',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () => _showBodyPartDialog(docId: id, existingName: name),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _confirmDelete(
                            title: 'Delete Body Part?',
                            content: 'This will remove "$name" and all its exercises.',
                            onConfirm: () async {
                              await FirebaseFirestore.instance
                                  .collection('workoutData')
                                  .doc(id)
                                  .delete();
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0),
                    child: Text(
                      'Exercises:',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(height: 4),
                  ...exercises.map((exercise) => Padding(
                    padding: const EdgeInsets.only(left: 24, right: 8),
                    child: ListTile(
                      title: Text(exercise),
                      leading: const Icon(Icons.circle, size: 12),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () => _showExerciseDialog(id, currentExercise: exercise),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _confirmDelete(
                              title: 'Delete Exercise?',
                              content: 'Are you sure you want to delete "$exercise"?',
                              onConfirm: () async {
                                await FirebaseFirestore.instance
                                    .collection('workoutData')
                                    .doc(id)
                                    .update({
                                  'exercises': FieldValue.arrayRemove([exercise])
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  )),
                  Padding(
                    padding: const EdgeInsets.only(left: 16, right: 16, bottom: 10),
                    child: OutlinedButton.icon(
                      onPressed: () => _showExerciseDialog(id),
                      icon: const Icon(Icons.add),
                      label: const Text("Add Exercise"),
                    ),
                  )
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _bodyPartController.dispose();
    _exerciseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Manage Workouts")),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showBodyPartDialog(),
        icon: const Icon(Icons.add),
        label: const Text("Add Body Part"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _buildBodyPartsList(),
      ),
    );
  }
}

