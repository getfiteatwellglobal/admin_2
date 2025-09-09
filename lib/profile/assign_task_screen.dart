import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../providers/to_do_list_provider.dart';
import '../model/to_do_list_model.dart';

class AssignTaskScreen extends StatefulWidget {
  final String clientId;
  final String clientName;

  const AssignTaskScreen(
      {super.key, required this.clientId, required this.clientName});

  @override
  State<AssignTaskScreen> createState() => _AssignTaskScreenState();
}

class _AssignTaskScreenState extends State<AssignTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _taskNameController = TextEditingController();
  String _selectedTaskType = 'custom';
  final List<TaskQuestion> _questions = [];
  final _questionController = TextEditingController();
  String _selectedQuestionType = 'text';
  final List<String> _options = [];
  final _optionController = TextEditingController();
  String? _uploadedImageUrl;
  final _driveLinkController = TextEditingController();



  final List<Map<String, String>> predefinedTasks = [
    {'name': 'Daily Water Intake Log', 'screen': 'custom'},
    {'name': 'Weekly Meal Plan Review', 'screen': 'custom'},
    {'name': 'Exercise Log Submission', 'screen': 'custom'},
    {'name': 'Progress Photo Upload', 'screen': 'custom'},
    {'name': 'Mindfulness Practice', 'screen': 'custom'},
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
      options: _selectedQuestionType == 'multiple_choice' ? List.from(_options) : null,
    );

    setState(() {
      _questions.add(newQuestion);
      _questionController.clear();
      _options.clear();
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

  Future<void> _pickAndUploadImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      final file = File(pickedFile.path);
      final fileName = 'progress_photos/${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = FirebaseStorage.instance.ref().child(fileName);
      final uploadTask = await ref.putFile(file);
      final downloadUrl = await ref.getDownloadURL();

      setState(() {
        _uploadedImageUrl = downloadUrl;
      });
    }
  }

  Future<void> _assignTask() async {
    if (_formKey.currentState!.validate()) {
      try {
        final taskProvider = Provider.of<ToDoListProvider>(context, listen: false);
        await taskProvider.addCoachTask(
          widget.clientId,
          _taskNameController.text,
          'custom',
          questions: _questions,
          imageUrl: _uploadedImageUrl,
          driveLink: _driveLinkController.text.trim(),
        );

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Task assigned successfully!')),
        );

        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to assign task: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Assign Task to ${widget.clientName}'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Task Type:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  DropdownButtonFormField(
                    value: _selectedTaskType,
                    items: [
                      const DropdownMenuItem(value: 'custom', child: Text('Custom Task')),
                      ...predefinedTasks.map((task) {
                        return DropdownMenuItem(
                            value: task['name'], child: Text(task['name']!));
                      }).toList()
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedTaskType = value!;
                        if (value != 'custom') {
                          final selectedTask = predefinedTasks.firstWhere((t) => t['name'] == value);
                          _taskNameController.text = selectedTask['name']!;
                        } else {
                          _taskNameController.clear();
                        }
                      });
                    },
                  ),

                  const SizedBox(height: 20),

                  const Text('Task Name:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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

                  if (_taskNameController.text == 'Progress Photo Upload') ...[
                    const SizedBox(height: 20),
                    const Text('Upload Progress Photo or Provide Google Drive Link', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),

                    ElevatedButton.icon(
                      onPressed: _pickAndUploadImage,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white
                      ),
                      icon: const Icon(Icons.image),
                      label: const Text('Upload Image'),
                    ),
                    if (_uploadedImageUrl != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Text('Image uploaded successfully!', style: TextStyle(color: Colors.green)),
                      ),

                    const SizedBox(height: 10),
                    TextField(
                      controller: _driveLinkController,
                      decoration: const InputDecoration(
                        labelText: 'Google Drive Link (optional)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],

                  const SizedBox(height: 20),
                  const Text('Task Questions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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

                  ElevatedButton(
                    onPressed: _addQuestion,
                    child: const Text('Add Question'),
                    style: ElevatedButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: Colors.black,
                    ),
                  ),

                  const SizedBox(height: 20),
                  _buildQuestionsList(),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _assignTask,
                      child: const Text('Assign Task'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        foregroundColor: Colors.white,
                        backgroundColor: Colors.black,
                      ),
                    ),
                  ),
                ],
              )),
        ),
      ),
    );
  }
}
