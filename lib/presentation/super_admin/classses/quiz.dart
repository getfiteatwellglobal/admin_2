import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gitfit_admin/model/poll.dart';

class AddPoll extends StatefulWidget {
  const AddPoll({super.key});

  @override
  _AddPollState createState() => _AddPollState();
}

class _AddPollState extends State<AddPoll> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _questionController = TextEditingController();
  final List<TextEditingController> _optionControllers = [
    TextEditingController(),
    TextEditingController(),
    TextEditingController(),
    TextEditingController(),
  ];

  void _addOption() {
    setState(() {
      _optionControllers.add(TextEditingController());
    });
  }

  void _removeOption(int index) {
    setState(() {
      if (_optionControllers.length > 2) {
        _optionControllers.removeAt(index);
      }
    });
  }

  void _submitPoll() {
    if (_formKey.currentState!.validate()) {
      final poll = PollModel(
        question: _questionController.text,
        options:
            _optionControllers.map((controller) => controller.text).toList(),
      );

      // Save to Firestore
      FirebaseFirestore.instance
          .collection('polls')
          .add(poll.toMap())
          .then((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Poll added successfully!')),
        );
        Navigator.of(context).pop();
      }).catchError((error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error adding poll: $error')),
        );
      });
    }
  }

  @override
  void dispose() {
    _questionController.dispose();
    for (var controller in _optionControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Poll'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _addOption,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextField(
                controller: _questionController,
                decoration: const InputDecoration(
                  labelText: "Enter Poll Question",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16.0),
              Expanded(
                child: ListView.builder(
                  itemCount: _optionControllers.length,
                  itemBuilder: (context, index) {
                    return Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _optionControllers[index],
                                decoration: InputDecoration(
                                  labelText: "Option ${index + 1}",
                                  border: const OutlineInputBorder(),
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.remove_circle),
                              onPressed: () => _removeOption(index),
                            ),
                          ],
                        ),
                        const SizedBox(
                            height: 10), // Add space between TextFields
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submitPoll,
                style: ElevatedButton.styleFrom(),
                child: const Text("Submit Poll"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
