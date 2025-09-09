import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../providers/to_do_list_provider.dart';
import '../model/doctor_appointment_model.dart';
import '../model/to_do_list_model.dart';

class MyPatientsScreen extends StatefulWidget {
  const MyPatientsScreen({super.key});

  @override
  State<MyPatientsScreen> createState() => _MyPatientsScreenState();
}

class _MyPatientsScreenState extends State<MyPatientsScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> _updateAppointmentStatus(
      String appointmentId, String status) async {
    try {
      await _firestore
          .collection('doctor_appointments')
          .doc(appointmentId)
          .update({'status': status});
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update status: ${e.toString()}')),
      );
    }
  }

  void _showStatusDialog(BuildContext context, String appointmentId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Update Appointment Status"),
        content: const Text("Select the new status for this appointment"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              _updateAppointmentStatus(appointmentId, 'confirmed');
              Navigator.pop(context);
            },
            child: const Text("Accept", style: TextStyle(color: Colors.green)),
          ),
          TextButton(
            onPressed: () {
              _updateAppointmentStatus(appointmentId, 'cancelled');
              Navigator.pop(context);
            },
            child: const Text("Reject", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showAssignTaskDialog(BuildContext context, String patientId, String patientName) {
    final _taskController = TextEditingController();
    final List<TaskQuestion> _questions = [];
    final _questionController = TextEditingController();
    String _selectedQuestionType = 'text';
    final List<String> _options = [];
    final _optionController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                padding: const EdgeInsets.all(20),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "Assign Task to $patientName",
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        controller: _taskController,
                        decoration: const InputDecoration(
                          labelText: 'Task Name',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Add Questions (Optional)',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _questionController,
                        decoration: const InputDecoration(
                          labelText: 'Question Text',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        value: _selectedQuestionType,
                        items: const [
                          DropdownMenuItem(
                            value: 'text',
                            child: Text('Text Answer'),
                          ),
                          DropdownMenuItem(
                            value: 'multiple_choice',
                            child: Text('Multiple Choice'),
                          ),
                          DropdownMenuItem(
                            value: 'yes_no',
                            child: Text('Yes/No'),
                          ),
                          DropdownMenuItem(
                            value: 'scale',
                            child: Text('Scale (1-10)'),
                          ),
                        ],
                        onChanged: (value) {
                          setState(() => _selectedQuestionType = value!);
                        },
                        decoration: const InputDecoration(
                          labelText: 'Question Type',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      if (_selectedQuestionType == 'multiple_choice') ...[
                        const SizedBox(height: 10),
                        const Text('Options:', style: TextStyle(fontWeight: FontWeight.bold)),
                        Wrap(
                          spacing: 8,
                          children: _options.map((option) => Chip(
                            label: Text(option),
                            onDeleted: () {
                              setState(() => _options.remove(option));
                            },
                          )).toList(),
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _optionController,
                                decoration: const InputDecoration(
                                  hintText: 'Add option',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add),
                              onPressed: () {
                                if (_optionController.text.isNotEmpty) {
                                  setState(() {
                                    _options.add(_optionController.text);
                                    _optionController.clear();
                                  });
                                }
                              },
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: () {
                          if (_questionController.text.isNotEmpty) {
                            setState(() {
                              _questions.add(TaskQuestion(
                                id: DateTime.now().millisecondsSinceEpoch.toString(),
                                questionText: _questionController.text,
                                questionType: _selectedQuestionType,
                                options: _selectedQuestionType == 'multiple_choice'
                                    ? List.from(_options)
                                    : null,
                              ));
                              _questionController.clear();
                              _options.clear();
                            });
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          foregroundColor: Colors.white
                        ),
                        child: const Text('Add Question'),
                      ),
                      const SizedBox(height: 10),
                      if (_questions.isNotEmpty) ...[
                        const Text(
                          'Added Questions:',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 5),
                        ..._questions.map((question) => Card(
                          child: ListTile(
                            title: Text(question.questionText),
                            subtitle: Text('Type: ${question.questionType}'),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () {
                                setState(() => _questions.remove(question));
                              },
                            ),
                          ),
                        )).toList(),
                      ],
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text("Cancel"),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 15),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                if (_taskController.text.isNotEmpty) {
                                  final taskProvider = Provider.of<ToDoListProvider>(
                                    context,
                                    listen: false,
                                  );
                                  taskProvider.addDoctorTask(
                                    patientId,
                                    _taskController.text,
                                    'custom',
                                    questions: _questions,
                                  );
                                  _taskController.clear();
                                  Navigator.pop(context);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Task assigned successfully!')),
                                  );
                                }
                              },
                              child: const Text("Assign Task"),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 15),
                                backgroundColor: Colors.black,
                                foregroundColor: Colors.white
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<int?> fetchHealthScore(String userId) async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('usercoins')
          .doc(userId)
          .get();

      if (snapshot.exists) {
        final data = snapshot.data();
        return data?['coins'] ?? 0;
      }
    } catch (e) {
      debugPrint('Error fetching health score: $e');
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      appBar: AppBar(title: const Text("My Patients")),
      body: StreamBuilder<QuerySnapshot>(
        stream: currentUserId != null
            ? _firestore
            .collection('doctor_appointments')
            .where('doctorId', isEqualTo: currentUserId)
            .orderBy('createdAt', descending: true)
            .snapshots()
            : null,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No appointments found"));
          }

          return ListView.builder(
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final doc = snapshot.data!.docs[index];
              final appointment = AppointmentModel.fromMap(
                  doc.data() as Map<String, dynamic>);

              return Card(
                margin: const EdgeInsets.all(8),
                child: FutureBuilder(
                    future: fetchHealthScore(appointment.patientId),
                  builder: (context, snapshot) {
                    final healthScoreText = snapshot.connectionState == ConnectionState.waiting
                        ? 'Loading health score...'
                        : 'Health Score: ${snapshot.data ?? 'N/A'}';
                      
                      return ListTile(
                        title: Text(appointment.patientName),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Status: ${appointment.status}"),
                            Text("Date: ${DateFormat('MMM dd, yyyy').format(appointment.createdAt)}"),
                            if (appointment.message != null)
                              Text("Message: ${appointment.message}"),
                            Text(healthScoreText)
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Chip(
                              label: Text(appointment.status),
                              backgroundColor: _getStatusColor(appointment.status),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add),
                              onPressed: () => _showAssignTaskDialog(
                                context,
                                appointment.patientId,
                                appointment.patientName,
                              ),
                            ),
                          ],
                        ),
                        onTap: () => appointment.status == 'confirmed' ? null : _showStatusDialog(context, appointment.id!),
                      );
                    },)
              );
            },
          );
        },
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'confirmed':
        return Colors.green[100]!;
      case 'cancelled':
        return Colors.red[100]!;
      default:
        return Colors.orange[100]!;
    }
  }
}
