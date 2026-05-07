import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EditChallengeScreen extends StatefulWidget {
  final String challengeId;
  const EditChallengeScreen({super.key, required this.challengeId});

  @override
  State<EditChallengeScreen> createState() => _EditChallengeScreenState();
}

class _EditChallengeScreenState extends State<EditChallengeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  List<TextEditingController> _taskControllers = [];
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadChallenge();
  }

  Future<void> _loadChallenge() async {
    final doc = await FirebaseFirestore.instance
        .collection("challenges")
        .doc(widget.challengeId)
        .get();

    if (doc.exists) {
      final data = doc.data()!;
      _titleController.text = data["title"];
      _descController.text = data["description"];

      List tasks = data["dailyTasks"] ?? [];
      _taskControllers =
          tasks.map((t) => TextEditingController(text: t["task"])).toList();
    }

    setState(() => _isLoading = false);
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    List<Map<String, dynamic>> updatedTasks = [];
    for (int i = 0; i < _taskControllers.length; i++) {
      updatedTasks.add({
        "day": i + 1,
        "task": _taskControllers[i].text.trim(),
      });
    }

    await FirebaseFirestore.instance
        .collection("challenges")
        .doc(widget.challengeId)
        .update({
      "title": _titleController.text.trim(),
      "description": _descController.text.trim(),
      "dailyTasks": updatedTasks,
    });

    setState(() => _isSaving = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Challenge updated successfully!")),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Edit Challenge")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: "Title"),
                validator: (val) =>
                    val == null || val.isEmpty ? "Enter title" : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _descController,
                maxLines: 2,
                decoration: const InputDecoration(labelText: "Description"),
                validator: (val) =>
                    val == null || val.isEmpty ? "Enter description" : null,
              ),
              const SizedBox(height: 20),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _taskControllers.length,
                itemBuilder: (context, index) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: TextFormField(
                    controller: _taskControllers[index],
                    decoration:
                        InputDecoration(labelText: "Day ${index + 1} Task"),
                  ),
                ),
              ),
              const SizedBox(height: 30),
              ElevatedButton.icon(
                icon: _isSaving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Icon(Icons.save),
                label: Text(_isSaving ? "Saving..." : "Save Changes"),
                onPressed: _isSaving ? null : _saveChanges,
                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
