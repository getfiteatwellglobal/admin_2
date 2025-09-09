import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gitfit_admin/judge/foodtornament/hoster/external_user_screen.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';

import '../../../model/foodtornament_model.dart';

class Editfoodtornament extends StatefulWidget {
  final EventModel event;
  final Function(EventModel) onSave;

  const Editfoodtornament({
    super.key,
    required this.event,
    required this.onSave,
  });

  @override
  State<Editfoodtornament> createState() => _EditfoodtornamentState();
}

class _EditfoodtornamentState extends State<Editfoodtornament> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _battleNameController;
  late TextEditingController _venueController;
  late TextEditingController _hostNameController;
  late TextEditingController _hostPhoneController;
  late TextEditingController _judgePasscodeController;
  late TextEditingController _contestantPasscodeController;
  File? _imageFile;
  String? _imageUrl;
  List<Map<String, dynamic>> _contestants = [];
  List<Map<String, dynamic>> _judges = [];
  List<Map<String, dynamic>> _contestants2 = [];
  List<Map<String, dynamic>> _judges2 = [];

  @override
  void initState() {
    super.initState();
    _battleNameController =
        TextEditingController(text: widget.event.battleName);
    _venueController = TextEditingController(text: widget.event.venue);
    _hostNameController = TextEditingController(text: widget.event.hostName);
    _hostPhoneController = TextEditingController(text: widget.event.hostPhone);
    _judgePasscodeController =
        TextEditingController(text: widget.event.judgePasscode);
    _contestantPasscodeController =
        TextEditingController(text: widget.event.contestantPasscode);
    _imageUrl = widget.event.recipeImageUrl;
    _contestants = List.from(widget.event.internalContestants);
    _judges = List.from(widget.event.internalJudges);
  }

  @override
  void dispose() {
    _battleNameController.dispose();
    _venueController.dispose();
    _hostNameController.dispose();
    _hostPhoneController.dispose();
    _judgePasscodeController.dispose();
    _contestantPasscodeController.dispose();
    super.dispose();
  }

  Future<void> _openExternalJudgesScreen() async {
    final selected = await Navigator.push<List<DocumentSnapshot>>(
      context,
      MaterialPageRoute(
        builder: (context) => ExternalUserScreen(
          role: 'Judge',
          initialSelection: [],
        ),
      ),
    );

    if (selected != null) {
      setState(() {
        _judges2 = selected.map((j) => {
          'id': j.id,
          'name': j['firstName'] + " " + j['lastName'],
        }).toList();
      });
    }
  }

  Future<void> _openExternalContestantsScreen() async {
    final selected = await Navigator.push<List<DocumentSnapshot>>(
      context,
      MaterialPageRoute(
        builder: (context) => ExternalUserScreen(
          role: 'User',
          initialSelection: [],
        ),
      ),
    );

    if (selected != null) {
      setState(() {
        _contestants2 = selected.map((j) => {
          'id': j.id,
          'name': j['firstName'] + " " + j['lastName'],
        }).toList();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Event'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveChanges,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Event Image
              GestureDetector(
                onTap: _pickImage,
                child: Center(
                  child: Container(
                    height: 200,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey),
                    ),
                    child: _imageFile != null
                        ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        _imageFile!,
                        fit: BoxFit.cover,
                      ),
                    )
                        : _imageUrl != null && _imageUrl!.isNotEmpty
                        ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        _imageUrl!,
                        fit: BoxFit.cover,
                      ),
                    )
                        : const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_a_photo, size: 50),
                        Text('Tap to add image'),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Event Details Section
              _buildSectionTitle('Event Details'),
              TextFormField(
                controller: _battleNameController,
                decoration: const InputDecoration(
                  labelText: 'Battle Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a battle name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _venueController,
                decoration: const InputDecoration(
                  labelText: 'Venue',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a venue';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _hostNameController,
                decoration: const InputDecoration(
                  labelText: 'Host Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter host name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _hostPhoneController,
                decoration: const InputDecoration(
                  labelText: 'Host Phone',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter host phone';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              const SizedBox(height: 20),

              // Judges Section
              _buildSectionTitle('Judges'),
              ..._buildParticipantList(_judges, 'judge'),
              ElevatedButton(
                onPressed: _openExternalJudgesScreen,
                child: const Text('Add Judge'),
              ),
              const SizedBox(height: 20),

              // Contestants Section
              _buildSectionTitle('Contestants'),
              ..._buildParticipantList(_contestants, 'contestant'),
              const SizedBox(height: 10,),
              ElevatedButton(
                onPressed: _openExternalContestantsScreen,
                child: const Text('Add Contestant'),
              ),
              const SizedBox(height: 30),

              // Save Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveChanges,
                  style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white
                  ),
                  child: const Text(
                    'SAVE CHANGES',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
      ),
    );
  }

  List<Widget> _buildParticipantList(
      List<Map<String, dynamic>> participants, String type) {
    return participants.asMap().entries.map((entry) {
      final index = entry.key;
      final participant = entry.value;
      return Card(
        margin: const EdgeInsets.symmetric(vertical: 4),
        child: ListTile(
          title: Text(participant['name'] ?? 'No name'),
          subtitle:
          participant['phone'] != null && participant['phone'].isNotEmpty
              ? Text(participant['phone'])
              : null,
          trailing: IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () => _removeParticipant(index, type),
          ),
          onTap: () => _editParticipant(index, type),
        ),
      );
    }).toList();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  Future<String?> _uploadImage() async {
    if (_imageFile == null) return null;

    try {
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('event_images/${DateTime.now().millisecondsSinceEpoch}.jpg');

      await storageRef.putFile(_imageFile!);
      return await storageRef.getDownloadURL();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to upload image: $e')),
      );
      return null;
    }
  }

  Future<void> _addParticipant(String type) async {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add ${type.capitalize()}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: '${type.capitalize()} Name',
              ),
            ),
            TextField(
              controller: phoneController,
              decoration: InputDecoration(
                labelText: '${type.capitalize()} Phone',
              ),
              keyboardType: TextInputType.phone,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (nameController.text.isNotEmpty) {
                final participant = {
                  'name': nameController.text,
                  'phone': phoneController.text,
                };
                setState(() {
                  if (type == 'judge') {
                    _judges.add(participant);
                  } else {
                    _contestants.add(participant);
                  }
                });
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Future<void> _editParticipant(int index, String type) async {
    final participant = type == 'judge' ? _judges[index] : _contestants[index];
    final nameController = TextEditingController(text: participant['name']);
    final phoneController = TextEditingController(text: participant['phone']);

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit ${type.capitalize()}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: '${type.capitalize()} Name',
              ),
            ),
            TextField(
              controller: phoneController,
              decoration: InputDecoration(
                labelText: '${type.capitalize()} Phone',
              ),
              keyboardType: TextInputType.phone,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (nameController.text.isNotEmpty) {
                setState(() {
                  if (type == 'judge') {
                    _judges[index] = {
                      'name': nameController.text,
                      'phone': phoneController.text,
                    };
                  } else {
                    _contestants[index] = {
                      'name': nameController.text,
                      'phone': phoneController.text,
                    };
                  }
                });
                Navigator.pop(context);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _removeParticipant(int index, String type) {
    setState(() {
      if (type == 'judge') {
        _judges.removeAt(index);
      } else {
        _contestants.removeAt(index);
      }
    });
  }

  Future<void> _saveChanges() async {
    if (_formKey.currentState!.validate()) {
      try {
        // Upload new image if selected
        String? newImageUrl =
        _imageFile != null ? await _uploadImage() : _imageUrl;

        // Create updated event object
        final updatedEvent = EventModel(
          eventID: widget.event.eventID,
          creatorID: widget.event.creatorID,
          hostName: _hostNameController.text,
          hostPhone: _hostPhoneController.text,
          battleName: _battleNameController.text,
          venue: _venueController.text,
          judgePasscode: _judgePasscodeController.text,
          contestantPasscode: _contestantPasscodeController.text,
          recipeName: widget.event.recipeName,
          ingredients: widget.event.ingredients,
          directions: widget.event.directions,
          recipeImageUrl: newImageUrl,
          platingScore: widget.event.platingScore,
          completionTimeScore: widget.event.completionTimeScore,
          audienceVotesScore: widget.event.audienceVotesScore,
          ingredientUsageScore: widget.event.ingredientUsageScore,
          questions: widget.event.questions,
          internalJudges: _judges,
          internalContestants: _contestants,
          createdAt: widget.event.createdAt,
          externalJudges: _judges2,
          externalContestants: _contestants2,
        );

        // Call the onSave callback
        widget.onSave(updatedEvent);

        // Update Firestore
        await FirebaseFirestore.instance
            .collection('events')
            .doc(widget.event.eventID)
            .update({
          'battleName': _battleNameController.text,
          'venue': _venueController.text,
          'hostName': _hostNameController.text,
          'hostPhone': _hostPhoneController.text,
          'judgePasscode': _judgePasscodeController.text,
          'contestantPasscode': _contestantPasscodeController.text,
          'judges': _judges,
          'contestants': _contestants,
          'external_judges': _judges2,
          'external_contestants': _contestants2,
          if (newImageUrl != null) 'recipeImageUrl': newImageUrl,
        });

        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Event updated successfully')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update event: $e')),
        );
      }
    }
  }
}

extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}