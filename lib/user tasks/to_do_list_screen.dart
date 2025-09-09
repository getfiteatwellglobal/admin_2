import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../model/to_do_list_model.dart';
import '../providers/to_do_list_provider.dart';

class ToDoListScreen extends StatefulWidget {
  final String userId;
  const ToDoListScreen({super.key, required this.userId});

  @override
  State<ToDoListScreen> createState() => _ToDoListScreenState();
}

class _ToDoListScreenState extends State<ToDoListScreen> {
  @override
  void initState() {
    super.initState();
    // Initialize with user ID (replace with your auth user ID)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ToDoListProvider>(context, listen: false)
          .initialize('${widget.userId}');
    });
  }

  final _taskController = TextEditingController();

  @override
  void dispose() {
    _taskController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = Provider.of<ToDoListProvider>(context);
    final progress = taskProvider.progress;

    if (taskProvider.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Wellness Tasks',
          overflow: TextOverflow.ellipsis,
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10.0),
            child: ElevatedButton(
              onPressed: () {
                final _taskController = TextEditingController();
                final _questionController = TextEditingController();
                final _optionController = TextEditingController();
                final List<TaskQuestion> _questions = [];
                final List<String> _options = [];
                String _selectedQuestionType = 'text';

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
                                  const Text(
                                    "Add Task",
                                    style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold),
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
                                    style:
                                        TextStyle(fontWeight: FontWeight.bold),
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
                                      setState(
                                          () => _selectedQuestionType = value!);
                                    },
                                    decoration: const InputDecoration(
                                      labelText: 'Question Type',
                                      border: OutlineInputBorder(),
                                    ),
                                  ),
                                  if (_selectedQuestionType ==
                                      'multiple_choice') ...[
                                    const SizedBox(height: 10),
                                    const Text('Options:',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold)),
                                    Wrap(
                                      spacing: 8,
                                      children: _options
                                          .map((option) => Chip(
                                                label: Text(option),
                                                onDeleted: () {
                                                  setState(() =>
                                                      _options.remove(option));
                                                },
                                              ))
                                          .toList(),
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
                                            if (_optionController
                                                .text.isNotEmpty) {
                                              setState(() {
                                                _options.add(
                                                    _optionController.text);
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
                                            id: DateTime.now()
                                                .millisecondsSinceEpoch
                                                .toString(),
                                            questionText:
                                                _questionController.text,
                                            questionType: _selectedQuestionType,
                                            options: _selectedQuestionType ==
                                                    'multiple_choice'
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
                                        foregroundColor: Colors.white),
                                    child: const Text('Add Question'),
                                  ),
                                  const SizedBox(height: 10),
                                  if (_questions.isNotEmpty) ...[
                                    const Text(
                                      'Added Questions:',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 5),
                                    ..._questions
                                        .map((question) => Card(
                                              child: ListTile(
                                                title:
                                                    Text(question.questionText),
                                                subtitle: Text(
                                                    'Type: ${question.questionType}'),
                                                trailing: IconButton(
                                                  icon:
                                                      const Icon(Icons.delete),
                                                  onPressed: () {
                                                    setState(() => _questions
                                                        .remove(question));
                                                  },
                                                ),
                                              ),
                                            ))
                                        .toList(),
                                  ],
                                  const SizedBox(height: 20),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: OutlinedButton(
                                          onPressed: () {
                                            Navigator.pop(context);
                                          },
                                          child: const Text("Cancel"),
                                          style: OutlinedButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 15),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: ElevatedButton(
                                          onPressed: () {
                                            if (_taskController
                                                .text.isNotEmpty) {
                                              final taskProvider =
                                                  Provider.of<ToDoListProvider>(
                                                context,
                                                listen: false,
                                              );
                                              taskProvider.addUserTask(
                                                _taskController.text,
                                                'custom',
                                                questions: _questions,
                                              );
                                              _taskController.clear();
                                              Navigator.pop(context);
                                            }
                                          },
                                          child: const Text("Add Task"),
                                          style: ElevatedButton.styleFrom(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 15),
                                              backgroundColor: Colors.black,
                                              foregroundColor: Colors.white),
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
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
              ),
              child: const Text('Add Task'),
            ),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Progress Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Text('Your Progress', style: TextStyle(fontSize: 18)),
                    const SizedBox(height: 10),
                    LinearProgressIndicator(
                      value: progress,
                      minHeight: 10,
                    ),
                    const SizedBox(height: 10),
                    Text('${(progress * 100).round()}% Complete'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Task List
            Expanded(
              child: ListView.builder(
                itemCount: taskProvider.tasks.length,
                itemBuilder: (context, index) {
                  final task = taskProvider.tasks[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text(task.name),
                      subtitle: task.assignedBy != null
                          ? Text(
                              'Assigned by ${_getAssignedByText(task.assignedBy!)}')
                          : null,
                      trailing: task.completed
                          ? const Icon(Icons.check_circle, color: Colors.green)
                          : const Icon(Icons.arrow_forward),
                      onTap: () => task.completed
                          ? null
                          : taskProvider.completeTask(task.id, context),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getAssignedByText(String assignedBy) {
    if (assignedBy == 'user') return 'you';
    if (assignedBy.startsWith('coach:')) {
      return 'your coach';
    }
    if (assignedBy.startsWith('doctor:')) {
      return 'your doctor';
    }
    return 'system';
  }
}
