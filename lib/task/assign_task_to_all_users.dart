import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:gitfit_admin/task/superadmin_task_provider.dart';
import 'package:provider/provider.dart';

import 'completed_task_model.dart';

class AssignTaskToAllUsersScreen extends StatefulWidget {
  const AssignTaskToAllUsersScreen({Key? key}) : super(key: key);

  @override
  _AssignTaskToAllUsersScreenState createState() => _AssignTaskToAllUsersScreenState();
}

class _AssignTaskToAllUsersScreenState extends State<AssignTaskToAllUsersScreen> {
  final _formKey = GlobalKey<FormState>();
  final _taskNameController = TextEditingController();
  String _selectedTaskType = 'custom';
  final List<TaskQuestion> _questions = [];
  final _questionController = TextEditingController();
  String _selectedQuestionType = 'text';
  final List<String> _options = [];
  final _optionController = TextEditingController();
  bool _isSubmitting = false;
  bool _assignToAllUsers = true;

  final List<Map<String, String>> predefinedTasks = [
    {'name': 'Daily Wellness Check-in', 'screen': 'custom'},
    {'name': 'Weekly Progress Report', 'screen': 'custom'},
    {'name': 'Monthly Goal Setting', 'screen': 'custom'},
    {'name': 'Health Assessment', 'screen': 'custom'},
    {'name': 'Feedback Survey', 'screen': 'custom'},
  ];

  @override
  void dispose() {
    _taskNameController.dispose();
    _questionController.dispose();
    _optionController.dispose();
    super.dispose();
  }

  Widget _buildQuestionTypeSelector() {
    return DropdownButtonFormField<String>(
      value: _selectedQuestionType,
      items: const [
        DropdownMenuItem(value: 'text', child: Text('Text Answer')),
        DropdownMenuItem(value: 'multiple_choice', child: Text('Multiple Choice')),
        DropdownMenuItem(value: 'yes_no', child: Text('Yes/No')),
        DropdownMenuItem(value: 'scale', child: Text('Scale (1-10)')),
      ],
      onChanged: (value) => setState(() => _selectedQuestionType = value!),
      decoration: const InputDecoration(
        labelText: 'Question Type',
        border: OutlineInputBorder(),
      ),
    );
  }

  Widget _buildOptionsInput() {
    if (_selectedQuestionType != 'multiple_choice') return const SizedBox();

    return Column(
      children: [
        const Text('Options:', style: TextStyle(fontWeight: FontWeight.bold)),
        Wrap(
          spacing: 8,
          children: _options.map((option) => Chip(
            label: Text(option),
            onDeleted: () => setState(() => _options.remove(option)),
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
    );
  }

  void _addQuestion() {
    if (_questionController.text.isEmpty) return;

    final newQuestion = TaskQuestion(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      questionText: _questionController.text,
      questionType: _selectedQuestionType,
      options: _selectedQuestionType == 'multiple_choice' ? _options : null,
    );

    setState(() {
      _questions.add(newQuestion);
      _questionController.clear();
      _options.clear();
      _selectedQuestionType = 'text'; // Reset to default
    });
  }

  Widget _buildQuestionsList() {
    if (_questions.isEmpty) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Task Questions:', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ..._questions.map((question) => Card(
          child: ListTile(
            title: Text(question.questionText),
            subtitle: Text('Type: ${question.questionType}'),
            trailing: IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () => setState(() => _questions.remove(question)),
            ),
          ),
        )).toList(),
      ],
    );
  }

  Widget _buildUserSelectionSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Assign To:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        Row(
          children: [
            Radio<bool>(
              value: true,
              groupValue: _assignToAllUsers,
              onChanged: (value) => setState(() => _assignToAllUsers = value!),
            ),
            const Text('All Users'),
            const SizedBox(width: 20),
            Radio<bool>(
              value: false,
              groupValue: _assignToAllUsers,
              onChanged: (value) => setState(() => _assignToAllUsers = value!),
            ),
            const Text('Select Users'),
          ],
        ),
        if (!_assignToAllUsers) ...[
          const SizedBox(height: 10),
          const Text('Select Users:', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          // In a real app, you would fetch users from your database/provider
          // Here's a mock implementation
          _buildSingleUserDropdown(),
        ],
      ],
    );
  }

  String? _selectedUserId;
  Map<String, String> _userIdNameMap = {}; // Store userId -> fullName

  Widget _buildSingleUserDropdown() {
    return FutureBuilder<QuerySnapshot>(
      future: FirebaseFirestore.instance.collection('users').get(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const CircularProgressIndicator();
        }

        if (snapshot.hasError) {
          return Text('Error: ${snapshot.error}');
        }

        final users = snapshot.data?.docs ?? [];

        // Map users into DropdownMenuItem list
        final dropdownItems = users.map((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final id = doc.id;
          final name =
          '${data['firstName'] ?? ''} ${data['lastName'] ?? ''}'.trim();
          _userIdNameMap[id] = name.isNotEmpty ? name : 'No Name';

          return DropdownMenuItem<String>(
            value: id,
            child: Text(_userIdNameMap[id]!),
          );
        }).toList();

        return DropdownButtonFormField<String>(
          value: _selectedUserId,
          items: dropdownItems,
          onChanged: (value) {
            setState(() {
              _selectedUserId = value;
            });
          },
          decoration: InputDecoration(
            labelText: 'Select a User',
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Assign Task to All Users')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildUserSelectionSection(),
                const SizedBox(height: 20),
                const Text('Task Type:',
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
                DropdownButtonFormField(
                  value: _selectedTaskType,
                  decoration: InputDecoration(
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(5)
                      )
                  ),
                  items: [
                    const DropdownMenuItem(
                        value: 'custom', child: Text('Custom Task')),
                    ...predefinedTasks.map((task) {
                      return DropdownMenuItem(
                          value: task['name'], child: Text(task['name']!));
                    }).toList()
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedTaskType = value!;
                      if (value != 'custom') {
                        final selectedTask = predefinedTasks
                            .firstWhere((t) => t['name'] == value);
                        _taskNameController.text = selectedTask['name']!;
                      } else {
                        _taskNameController.clear();
                      }
                    });
                  },
                ),
                const SizedBox(height: 20),

                const Text('Task Name:',
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
                TextFormField(
                  controller: _taskNameController,
                  decoration: const InputDecoration(
                    hintText: 'Enter task name',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a task name';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 20),
                const Text('Task Questions',
                    style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),

                TextField(
                  controller: _questionController,
                  decoration: const InputDecoration(
                    labelText: 'Question Text',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),

                _buildQuestionTypeSelector(),
                const SizedBox(height: 10),

                _buildOptionsInput(),
                const SizedBox(height: 10),

                SizedBox(
                  height: 45,
                  child: ElevatedButton(
                    onPressed: _addQuestion,
                    child: const Text('Add Question'),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5)
                        )
                    ),
                  ),
                ),

                const SizedBox(height: 20),
                _buildQuestionsList(),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 45,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _submit,
                    child: _isSubmitting
                        ? const CircularProgressIndicator()
                        : const Text('Assign Task'),
                    style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5)
                        )
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      final taskProvider = Provider.of<SuperAdminTaskProvider>(context, listen: false);

      if (_assignToAllUsers) {
        await taskProvider.assignTaskToAllUsers(
          name: _taskNameController.text,
          screen: 'custom',
          questions: _questions,
        );
      } else {
        await taskProvider.assignTaskToSelectedUser(
          userId: _selectedUserId!,
          name: _taskNameController.text,
          screen: 'custom',
          questions: _questions,
        );
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_assignToAllUsers
            ? 'Task assigned to all users successfully!'
            : 'Task assigned to selected users successfully!')),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to assign task: ${e.toString()}')),
      );
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }
}