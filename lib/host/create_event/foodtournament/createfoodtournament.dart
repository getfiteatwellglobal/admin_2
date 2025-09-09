import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fast_contacts/fast_contacts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:gitfit_admin/judge/foodtornament/hoster/eventstep.dart';
import 'package:gitfit_admin/judge/foodtornament/hoster/external_user_screen.dart';
import 'package:gitfit_admin/judge/foodtornament/hoster/judegstep.dart';
import 'package:gitfit_admin/judge/foodtornament/hoster/recipestep.dart';
import 'package:gitfit_admin/judge/foodtornament/hoster/stepindicator.dart';
import 'package:gitfit_admin/judge/selectcontact/selectcontact.dart';
import 'package:gitfit_admin/shared/customtextfield.dart';
import 'package:gitfit_admin/tournament/tournaments_list.dart';
import 'package:image_picker/image_picker.dart';

class HostScreen extends StatefulWidget {
  final List<Contact> initialSelection;
  const HostScreen({super.key, required this.initialSelection});

  @override
  State<HostScreen> createState() => _HostScreenState();
}

class _HostScreenState extends State<HostScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final _formKey = GlobalKey<FormState>();
  int _currentStep = 0;

  // Step 1: Event Info State
  final TextEditingController _hosterName = TextEditingController();
  final TextEditingController _hosterphone = TextEditingController();
  final TextEditingController _battleName = TextEditingController();
  final TextEditingController _hostVenue = TextEditingController();
  final TextEditingController _judgePasscode = TextEditingController();
  final TextEditingController _contestantPasscode = TextEditingController();
  Uint8List? _firstImage, _secondImage;
  List<Contact> selectedInternalJudge = [];
  List<Contact> selectedInternalContest = [];
  List<DocumentSnapshot> selectedExternalJudges = [];
  List<DocumentSnapshot> selectedExternalContestants = [];

  // Step 2: Recipe Challenge State
  final TextEditingController _recipeNameController = TextEditingController();
  List<String> _ingredients = [];
  List<String> _directions = [];
  Uint8List? _recipeImage;

  // Step 3: Judging Criteria State
  String _platingScore = "0";
  String _completionTimeScore = "0";
  String _audienceVotesScore = "0";
  String _ingredientUsageScore = "0";
  final List<Question> _questions = [];

  @override
  void dispose() {
    // Dispose all controllers
    _hosterName.dispose();
    _hosterphone.dispose();
    _battleName.dispose();
    _hostVenue.dispose();
    _judgePasscode.dispose();
    _contestantPasscode.dispose();
    _recipeNameController.dispose();
    super.dispose();
  }

  Future<void> _createEvent() async {
    if (_formKey.currentState!.validate()) {
      try {
        EasyLoading.show(status: 'Creating event...');

        // Upload images if they exist
        String? recipeImageUrl =
        _recipeImage != null ? await _uploadImage(_recipeImage!) : null;

        // Create event data
        DocumentReference docRef = await _firestore.collection("events").add({
          'creatorID': FirebaseAuth.instance.currentUser!.uid,
          'hostName': _hosterName.text,
          'hostPhone': _hosterphone.text,
          'battleName': _battleName.text,
          'venue': _hostVenue.text,
          'judgePasscode': _judgePasscode.text,
          'contestantPasscode': _contestantPasscode.text,
          'recipeName': _recipeNameController.text,
          'ingredients': _ingredients,
          'directions': _directions,
          'recipeImageUrl': recipeImageUrl,
          'platingScore': _platingScore,
          'completionTimeScore': _completionTimeScore,
          'audienceVotesScore': _audienceVotesScore,
          'ingredientUsageScore': _ingredientUsageScore,
          'questions': _questions.map((q) => q.toMap()).toList(),
          'internal_judges': selectedInternalJudge
              .map((j) => {
            'name': j.displayName,
            'phone': j.phones.isNotEmpty ? j.phones.first.number : '',
          })
              .toList(),
          'internal_contestants': selectedInternalContest
              .map((c) => {
            'name': c.displayName,
            'phone': c.phones.isNotEmpty ? c.phones.first.number : '',
          })
              .toList(),
          'external_judges': selectedExternalJudges
              .map((j) => {
            'id': j.id,
            'name': j['firstName'] + " " + j['lastName'],
            'email': j['email'],
          })
              .toList(),
          'external_contestants': selectedExternalContestants
              .map((c) => {
            'id': c.id,
            'name': c['firstName'] + " " + c['lastName'],
            'email': c['email'],
          })
              .toList(),
          'createdAt': FieldValue.serverTimestamp(),
        });

        // Update with the generated ID
        String eventID = docRef.id;
        await docRef.update({"eventID": eventID});

        EasyLoading.showSuccess('Event created successfully!');
        _showSuccessDialog(eventID);
      } catch (e) {
        print('Error creating event: $e');
        EasyLoading.showError('Failed to create event');
      }
    } else {
      EasyLoading.showError('Please fill all required fields');
    }
  }

  Future<String?> _uploadImage(Uint8List image) async {
    try {
      String fileName = DateTime.now().millisecondsSinceEpoch.toString();
      Reference storageRef =
      FirebaseStorage.instance.ref().child('event_images/$fileName');

      UploadTask uploadTask = storageRef.putData(
        image,
        SettableMetadata(contentType: 'image/png'), // or 'image/jpeg'
      );

      TaskSnapshot snapshot = await uploadTask;
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      print('Error uploading image: $e');
      return null;
    }
  }

  void _showSuccessDialog(String eventID) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Event Created'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Your event has been created successfully!'),
            const SizedBox(height: 10),
            Text('Event ID: $eventID',
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => TournamentsListScreen()) );
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _removeJudge(Contact judge) {
    setState(() => selectedInternalJudge.remove(judge));
  }

  void _removeContestant(Contact contestant) {
    setState(() => selectedInternalContest.remove(contestant));
  }

  void _saveRecipeData(
      String name, List<String> ingredients, List<String> directions) {
    if (!mounted) return;
    // setState(() {
    _recipeNameController.text = name;
    _ingredients = ingredients;
    _directions = directions;
    // });
  }

  Future<void> _openExternalJudgesScreen() async{
    final selected = await Navigator.push<List<DocumentSnapshot>>(
        context,
        MaterialPageRoute(builder: (context) => ExternalUserScreen(role: 'Judge', initialSelection: selectedExternalJudges,))
    );

    if(selected != null){
      setState(() {
        selectedExternalJudges = selected;
      });
    }
  }

  Future<void> _openExternalContestantsScreen() async {
    final selected = await Navigator.push<List<DocumentSnapshot>>(
        context,
        MaterialPageRoute(builder: (context) => ExternalUserScreen(role: 'User', initialSelection: selectedExternalContestants,))
    );

    if(selected != null){
      setState(() {
        selectedExternalContestants = selected;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Create Tournament'),
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
            sliver: SliverToBoxAdapter(
              child: SizedBox(
                width: MediaQuery.of(context).size.width * 0.8,
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      StepIndicator(
                        currentStep: _currentStep,
                        onStepTapped: (step) =>
                            setState(() => _currentStep = step),
                      ),
                      const SizedBox(height: 20),
                      if (_currentStep == 0)
                        EventInfoStep(
                          onAddJudge: _openSelectcontactscreen,
                          firstImage: _firstImage,
                          secondImage: _secondImage,
                          onPickFirstImage: _pickFirstImage,
                          onPickSecondImage: _pickSecondImage,
                          onNext: () => setState(() => _currentStep = 1),
                          onRemoveJudge: _removeJudge,
                          hosterNameController: _hosterName,
                          hosterPhoneController: _hosterphone,
                          battleNameController: _battleName,
                          hostVenueController: _hostVenue,
                          selectedJudges: selectedInternalJudge,
                          selectedContestants: selectedInternalContest,
                          onAddContestant: _openSelectcontestscreen,
                          onRemoveContestant: _removeContestant,
                          onAddExternalJudge: _openExternalJudgesScreen,
                          onAddExternalContestant: _openExternalContestantsScreen,
                        ),
                      if (_currentStep == 1)
                        RecipeStep(
                          recipeImage: _recipeImage,
                          onPickImage: _pickRecipeImage,
                          initialRecipeName: _recipeNameController.text,
                          initialIngredients: _ingredients,
                          initialDirections: _directions,
                          onDataChanged: _saveRecipeData,
                          onBack: () => setState(() => _currentStep = 0),
                          onNext: () => setState(() => _currentStep = 2),
                        ),
                      if (_currentStep == 2)
                        JudgingStep(
                          questions: _questions,
                          onAddQuestion: () =>
                              setState(() => _questions.add(Question())),
                          onDeleteQuestion: (question) =>
                              setState(() => _questions.remove(question)),
                          onScoresSaved:
                              (plating, completion, audience, ingredient) {
                            setState(() {
                              _platingScore = plating;
                              _completionTimeScore = completion;
                              _audienceVotesScore = audience;
                              _ingredientUsageScore = ingredient;
                            });
                          },
                          onBack: () => setState(() => _currentStep = 1),
                          onSubmit: _createEvent,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickFirstImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      setState(() => _firstImage = bytes);
    }
  }

  Future<void> _pickSecondImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      setState(() => _secondImage = bytes);
    }
  }

  Future<void> _pickRecipeImage() async {
    final image = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (image != null) {
      final bytes = await image.readAsBytes();
      setState(() => _recipeImage = bytes);
    }
  }

  Future<void> _openSelectcontactscreen() async {
    final contacts = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => Selectcontactscreen()),
    );
    if (contacts != null) {
      setState(() {
        selectedInternalJudge = contacts
            .where((contact) => !selectedInternalJudge.any((existing) =>
        existing.displayName == contact.displayName &&
            existing.phones.firstOrNull?.number ==
                contact.phones.firstOrNull?.number))
            .toList();
      });
    }
  }

  Future<void> _openSelectcontestscreen() async {
    final contacts = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => Selectcontactscreen()),
    );
    if (contacts != null) {
      setState(() {
        selectedInternalContest = contacts
            .where((contact) => !selectedInternalContest.any((existing) =>
        existing.displayName == contact.displayName &&
            existing.phones.firstOrNull?.number ==
                contact.phones.firstOrNull?.number))
            .toList();
      });
    }
  }
}

class Question {
  final TextEditingController questionController = TextEditingController();
  final List<TextEditingController> optionControllers =
  List.generate(4, (index) => TextEditingController());
  int correctOptionIndex = 0;

  Map<String, dynamic> toMap() {
    return {
      'question': questionController.text,
      'options':
      optionControllers.map((controller) => controller.text).toList(),
      'correctOption': correctOptionIndex,
    };
  }
}

class QuestionWidget extends StatefulWidget {
  final Question question;
  final VoidCallback onDelete;

  const QuestionWidget({
    super.key,
    required this.question,
    required this.onDelete,
  });

  @override
  State<QuestionWidget> createState() => _QuestionWidgetState();
}

class _QuestionWidgetState extends State<QuestionWidget> {
  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          children: [
            CustomTextField(
              controller: widget.question.questionController,
              hint: "Question",
            ),
            ...widget.question.optionControllers.asMap().entries.map((entry) {
              int index = entry.key;
              TextEditingController controller = entry.value;
              return ListTile(
                title: CustomTextField(
                  controller: controller,
                  hint: "Option ${index + 1}",
                ),
                leading: Radio<int>(
                  activeColor: Colors.black,
                  fillColor: WidgetStateProperty.all(Colors.black),
                  value: index,
                  groupValue: widget.question.correctOptionIndex,
                  onChanged: (value) {
                    setState(() {
                      widget.question.correctOptionIndex = value!;
                    });
                  },
                ),
              );
            }),
            TextButton(
              onPressed: widget.onDelete,
              child: const Text(
                "Remove Question",
                style: TextStyle(color: Colors.green),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
