import 'dart:async';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:health/health.dart';
import 'package:intl/intl.dart';

import '../comingsoon/my_pantry_screen.dart';
import '../model/assessment_model.dart';
import '../model/to_do_list_model.dart';
import '../notification/notification.dart';
import '../profile/task_question_screen.dart';
import '../widget/healthkitdata/Colorieburn.dart';

class ToDoListProvider with ChangeNotifier {
  List<Task> _tasks = [];
  String? _userId;

  List<Task> get tasks => _tasks;
  bool get isLoading => _userId == null;

  double get progress {
    if (_tasks.isEmpty) return 0.0;
    final completedCount = _tasks.where((task) => task.completed).length;
    return completedCount / _tasks.length;
  }

  Future<void> initialize(String userId) async {
    _userId = userId;
    await _ensureDefaultTasksExist();
    await fetchTasks();
  }

  Future<void> addUserTask(String name, String screen,
      {List<TaskQuestion> questions = const []}) async {
    final docRef = FirebaseFirestore.instance
        .collection('users_task')
        .doc(_userId)
        .collection('wellness_tasks')
        .doc();

    await docRef.set({
      'id': docRef.id,
      'name': name,
      'completed': false,
      'screen': screen,
      'createdAt': FieldValue.serverTimestamp(),
      'assignedBy': 'user', // Mark as user-created
      'questions': questions.map((q) => q.toMap()).toList(),
      'hasAnswers': false,
    });

    await fetchTasks();
  }

  Future<void> addCoachTask(
    String userId,
    String name,
    String screen, {
    List<TaskQuestion> questions = const [],
    String? imageUrl,
    String? driveLink,
  }) async {
    final docRef = FirebaseFirestore.instance
        .collection('users_task')
        .doc(userId)
        .collection('wellness_tasks')
        .doc();

    await docRef.set({
      'id': docRef.id,
      'name': name,
      'completed': false,
      'screen': screen,
      'createdAt': FieldValue.serverTimestamp(),
      'assignedBy': 'coach:${FirebaseAuth.instance.currentUser!.uid}',
      'questions': questions.map((q) => q.toMap()).toList(),
      'hasAnswers': false,
      if (imageUrl != null) 'imageUrl': imageUrl,
      if (driveLink != null && driveLink.isNotEmpty) 'driveLink': driveLink,
    });

    final notificationService = NotificationService();
    await notificationService.sendTaskNotification(
      userId: userId,
      title: 'New Task Assigned',
      body: '$name has been assigned to you',
      taskId: docRef.id,
      senderId: FirebaseAuth.instance.currentUser!.uid,
      senderType: 'coach',
    );
  }

  Future<void> addDoctorTask(String patientId, String name, String screen,
      {List<TaskQuestion> questions = const []}) async {
    final docRef = FirebaseFirestore.instance
        .collection('users_task')
        .doc(patientId)
        .collection('wellness_tasks')
        .doc();

    await docRef.set({
      'id': docRef.id,
      'name': name,
      'completed': false,
      'screen': screen,
      'createdAt': FieldValue.serverTimestamp(),
      'assignedBy':
          'doctor:${FirebaseAuth.instance.currentUser!.uid}', // Mark as doctor-assigned
      'questions': questions.map((q) => q.toMap()).toList(),
      'hasAnswers': false,
    });

    final notificationService = NotificationService();

    // After successfully assigning a task:
    await notificationService.sendTaskNotification(
      userId: patientId, // The user receiving the task
      title: 'New Task Assigned',
      body: '$name has been assigned to you',
      taskId: docRef.id,
      senderId: FirebaseAuth.instance.currentUser!.uid,
      senderType: 'doctor', // or 'coach'
    );
  }

  // In your ToDoListProvider class
  Future<void> completePantryAssessment(String userId) async {
    await FirebaseFirestore.instance
        .collection('users_task')
        .doc(userId)
        .collection('wellness_tasks')
        .doc('pantry')
        .update({'completed': true});

    // Refresh tasks if needed
    await fetchTasks();
  }

  Future<void> saveFitnessAssessment(
      String userId, FitnessAssessment assessment) async {
    await FirebaseFirestore.instance
        .collection('user_assessments')
        .doc(userId)
        .collection('fitness_assessments')
        .add(assessment.toMap());
  }

  Future<void> saveCulinaryAssessment(
      String userId, CulinaryAssessment assessment) async {
    await FirebaseFirestore.instance
        .collection('user_assessments')
        .doc(userId)
        .collection('culinary_assessments')
        .add(assessment.toMap());
  }

  Future<void> saveMoodWellnessAssessment(
      String userId, MoodWellnessAssessment assessment) async {
    await FirebaseFirestore.instance
        .collection('user_assessments')
        .doc(userId)
        .collection('mood_wellness_assessments')
        .add(assessment.toMap());
  }

  Future<void> saveMedicalAssessment(
      String userId, MedicalAssessment assessment) async {
    await FirebaseFirestore.instance
        .collection('user_assessments')
        .doc(userId)
        .collection('medical_assessments')
        .add(assessment.toMap());
  }

  Future<void> saveInterestsAssessment(
      String userId, InterestAssessment assessment) async {
    await FirebaseFirestore.instance
        .collection('user_assessments')
        .doc(userId)
        .collection('interest_assessments')
        .add(assessment.toMap());
  }

  Future<void> _ensureDefaultTasksExist() async {
    final collection = FirebaseFirestore.instance
        .collection('users_task')
        .doc(_userId)
        .collection('wellness_tasks');

    final snapshot = await collection.get();

    if (snapshot.docs.isEmpty) {
      await collection.doc('pantry').set({
        'name': 'Pantry Assessment',
        'completed': false,
        'screen': 'pantry',
        'createdAt': FieldValue.serverTimestamp()
      });

      await collection.doc('movement').set({
        'name': 'Physical Movement Assessment',
        'completed': false,
        'screen': 'movement',
        'createdAt': FieldValue.serverTimestamp()
      });

      await collection.doc('cooking').set({
        'name': 'Culinary Assessment',
        'completed': false,
        'screen': 'cooking',
        'createdAt': FieldValue.serverTimestamp()
      });

      // await collection.doc('mental').set({
      //   'name': 'Mental Wellness Check',
      //   'completed': false,
      //   'screen': 'mental',
      //   'createdAt': FieldValue.serverTimestamp()
      // });

      await collection.doc('fitness').set({
        'name': 'Fitness Assessment',
        'completed': false,
        'screen': 'fitness',
        'createdAt': FieldValue.serverTimestamp()
      });
      await collection.doc('meditation').set({
        'name': 'Mood & Wellness Assessment',
        'completed': false,
        'screen': 'meditation',
        'createdAt': FieldValue.serverTimestamp()
      });

      await collection.doc('medical').set({
        'name': 'Medical Assessment',
        'completed': false,
        'screen': 'medical',
        'createdAt': FieldValue.serverTimestamp()
      });

      await collection.doc('interest').set({
        'name': 'Interest Assessment',
        'completed': false,
        'screen': 'interest',
        'createdAt': FieldValue.serverTimestamp()
      });
    }
  }

  Future<void> fetchTasks() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('users_task')
        .doc(_userId)
        .collection('wellness_tasks')
        .orderBy('createdAt')
        .get();

    _tasks = snapshot.docs.map((doc) => Task.fromMap(doc.data())).toList();
    notifyListeners();
  }

  Future<void> completeTask(String taskId, BuildContext context) async {
    // Before the notification code, add:
    final currentUserDoc =
        await FirebaseFirestore.instance.collection('users').doc(_userId).get();
    final currentUserName = currentUserDoc.data()?['name'] ?? 'the user';
    final task = _tasks.firstWhere((t) => t.id == taskId);

    if (task.questions.isNotEmpty) {
      final answers = await Navigator.push<List<TaskQuestion>>(
        context,
        MaterialPageRoute(
          builder: (context) => TaskQuestionsScreen(
            task: task,
            onComplete: (answers) => Navigator.pop(context, answers),
          ),
        ),
      );

      if (answers == null) return; // User cancelled

      // Update task with answers
      await FirebaseFirestore.instance
          .collection('users_task')
          .doc(_userId)
          .collection('wellness_tasks')
          .doc(taskId)
          .update({
        'questions': answers.map((q) => q.toMap()).toList(),
        'completed': true,
        'hasAnswers': true,
      });

      final batch = FirebaseFirestore.instance.batch();
      final userRef =
          FirebaseFirestore.instance.collection('usercoins').doc(_userId);
      batch.update(userRef, {
        'coins': FieldValue.increment(2),
      });

      await batch.commit();
      // Send notification to coach/doctor if task was assigned by them
      final assignedBy = task.assignedBy;
      if (assignedBy != null && assignedBy != 'user') {
        final parts = assignedBy.split(':');
        final senderType = parts[0]; // 'coach' or 'doctor'
        final senderId = parts[1]; // The coach/doctor's user ID

        try {
          await NotificationService().sendTaskNotification(
            userId: senderId,
            title: 'Task Completed',
            body: '${task.name} has been completed by $currentUserName',
            taskId: task.id,
            senderId: _userId,
            senderType: 'user',
          );
        } catch (e) {
          print('Error sending completion notification: $e');
          // Optionally show error to user
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Task completed but notification failed')),
          );
        }
      }

      await fetchTasks();
      return;
    }

    // Handle different assessment types
    switch (task.screen) {
      case 'fitness':
        final assessment = await showFitnessAssessmentDialog(context);
        if (assessment != null) {
          await _markTaskCompleteAndSaveAssessment(taskId, context, () {
            return saveFitnessAssessment(_userId!, assessment);
          });
        }
        break;

      case 'cooking':
        final assessment = await showCulinaryAssessmentDialog(context);
        if (assessment != null) {
          await _markTaskCompleteAndSaveAssessment(taskId, context, () {
            return saveCulinaryAssessment(_userId!, assessment);
          });
        }
        break;

      case 'meditation':
        final assessment = await showMoodWellnessAssessmentDialog(context);
        if (assessment != null) {
          await _markTaskCompleteAndSaveAssessment(taskId, context, () {
            return saveMoodWellnessAssessment(_userId!, assessment);
          });
        }
        break;

      case 'medical':
        final assessment = await showMedicalAssessmentDialog(context);
        if (assessment != null) {
          await _markTaskCompleteAndSaveAssessment(taskId, context, () {
            return saveMedicalAssessment(_userId!, assessment);
          });
        }
        break;

      case 'interest':
        final assessment = await showInterestAssessmentDialog(context);
        if (assessment != null) {
          await _markTaskCompleteAndSaveAssessment(taskId, context, () {
            return saveInterestsAssessment(_userId!, assessment);
          });
        }
        break;

      // Non-assessment tasks
      case 'pantry':
      case 'movement':
        // case 'mental':
        await FirebaseFirestore.instance
            .collection('users_task')
            .doc(_userId)
            .collection('wellness_tasks')
            .doc(taskId)
            .update({'completed': true});
        await fetchTasks();
        final batch = FirebaseFirestore.instance.batch();
        final userRef =
            FirebaseFirestore.instance.collection('usercoins').doc(_userId);
        batch.update(userRef, {
          'coins': FieldValue.increment(2),
        });
        _navigateToTaskScreen(task.screen, context);
        break;
    }
  }

// Helper method to mark task complete and save assessment
  Future<void> _markTaskCompleteAndSaveAssessment(
    String taskId,
    BuildContext context,
    Future<void> Function() saveAssessment,
  ) async {
    try {
      // Show loading indicator
      final completer = Completer();
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => WillPopScope(
          onWillPop: () async => false,
          child: AlertDialog(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Saving assessment...'),
              ],
            ),
          ),
        ),
      );

      // Save assessment and mark task complete
      await saveAssessment();
      await FirebaseFirestore.instance
          .collection('users_task')
          .doc(_userId)
          .collection('wellness_tasks')
          .doc(taskId)
          .update({'completed': true});
      await fetchTasks();

      // Close loading dialog
      Navigator.of(context).pop();

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Assessment saved successfully!')));
    } catch (e) {
      Navigator.of(context).pop(); // Close loading dialog if open
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Failed to save assessment: ${e.toString()}')));
    }
  }

// Navigation for non-assessment tasks
  void _navigateToTaskScreen(String screen, BuildContext context) {
    switch (screen) {
      case 'pantry':
        Navigator.pushReplacement(
            context,
            MaterialPageRoute(
                builder: (context) => MyPantryScreen()));
        break;
      case 'movement':
        Navigator.pushReplacement(
            context,
            MaterialPageRoute(
                builder: (context) => CalorieBurnWidget(
                    userWeight: 0,
                    onCaloriesCalculated: (double totalCaloriesBurned) {})));
        break;
      // case 'mental':
      //   Navigator.pushReplacement(
      //       context,
      //       MaterialPageRoute(builder: (context) => Healthscore())
      //   );
      //   break;
    }
  }

  Future<FitnessAssessment?> showFitnessAssessmentDialog(
      BuildContext context) async {
    final formKey = GlobalKey<FormState>();
    double weight = 0.0;
    String weightUnit = 'lbs';
    double armMeasurement = 0.0;
    double waistMeasurement = 0.0;
    double bmi = 0.0;
    double abdominalMeasurement = 0.0;
    double thighMeasurement = 0.0;
    double bodyFat = 0.0;
    String flexibilityScore = 'Improve';
    String hipMobilityScore = 'Improve';
    String squatAssessmentScore = 'Improve';
    bool hasKneePain = false;
    bool backPain = false;
    int plankHoldTime = 0;

    return await showModalBottomSheet<FitnessAssessment>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: SingleChildScrollView(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'FITNESS ASSESSMENT',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),

                        // Weight Input
                        const Text('Weight:',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: TextFormField(
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  suffixText: weightUnit,
                                  border: OutlineInputBorder(),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty)
                                    return 'Please enter weight';
                                  return null;
                                },
                                onChanged: (value) =>
                                    weight = double.tryParse(value) ?? 0.0,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                value: weightUnit,
                                items: ['lbs', 'kg'].map((String value) {
                                  return DropdownMenuItem<String>(
                                    value: value,
                                    child: Text(value),
                                  );
                                }).toList(),
                                onChanged: (value) =>
                                    setState(() => weightUnit = value!),
                                decoration: InputDecoration(
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),

                        // Measurements
                        TextFormField(
                          decoration: const InputDecoration(
                            labelText: 'Arm Measurement (inches/cm)',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty)
                              return 'Please enter measurement';
                            return null;
                          },
                          onChanged: (value) =>
                              armMeasurement = double.tryParse(value) ?? 0.0,
                        ),
                        const SizedBox(height: 15),

                        TextFormField(
                          decoration: const InputDecoration(
                            labelText: 'Waist Measurement (inches/cm)',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty)
                              return 'Please enter measurement';
                            return null;
                          },
                          onChanged: (value) =>
                              waistMeasurement = double.tryParse(value) ?? 0.0,
                        ),
                        const SizedBox(height: 15),

                        // BMI
                        TextFormField(
                          decoration: const InputDecoration(
                            labelText: 'BMI',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                          onChanged: (value) =>
                              bmi = double.tryParse(value) ?? 0.0,
                        ),
                        const SizedBox(
                          height: 15,
                        ),

                        TextFormField(
                          decoration: const InputDecoration(
                            labelText: 'Abdominal Measurement (inches/cm)',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty)
                              return 'Please enter measurement';
                            return null;
                          },
                          onChanged: (value) => abdominalMeasurement =
                              double.tryParse(value) ?? 0.0,
                        ),

                        const SizedBox(
                          height: 15,
                        ),

                        TextFormField(
                          decoration: const InputDecoration(
                            labelText: 'Thigh Measurement (inches/cm)',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty)
                              return 'Please enter measurement';
                            return null;
                          },
                          onChanged: (value) =>
                              thighMeasurement = double.tryParse(value) ?? 0.0,
                        ),

                        const SizedBox(
                          height: 15,
                        ),

                        TextFormField(
                          decoration: const InputDecoration(
                            labelText: 'Body Fat Percentage (%)',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty)
                              return 'Please enter measurement';
                            return null;
                          },
                          onChanged: (value) =>
                              bodyFat = double.tryParse(value) ?? 0.0,
                        ),
                        const SizedBox(height: 20),

                        // Flexibility Score
                        const Text('Flexibility Score:',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        Wrap(
                          spacing: 8,
                          children:
                              ['Excellent', 'Good', 'Improve'].map((score) {
                            return ChoiceChip(
                              label: Text(score),
                              selected: flexibilityScore == score,
                              onSelected: (selected) {
                                setState(() => flexibilityScore = score);
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),

                        const Text('Hip Mobility Score:',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        Wrap(
                          spacing: 8,
                          children:
                              ['Excellent', 'Good', 'Improve'].map((score) {
                            return ChoiceChip(
                              label: Text(score),
                              selected: hipMobilityScore == score,
                              onSelected: (selected) {
                                setState(() => hipMobilityScore = score);
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),

                        // Knee Pain
                        const Text('Knee Pain?',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        Row(
                          children: [
                            Expanded(
                              child: RadioListTile<bool>(
                                title: const Text('Yes'),
                                value: true,
                                groupValue: hasKneePain,
                                onChanged: (value) {
                                  setState(() => hasKneePain = value!);
                                },
                              ),
                            ),
                            Expanded(
                              child: RadioListTile<bool>(
                                title: const Text('No'),
                                value: false,
                                groupValue: hasKneePain,
                                onChanged: (value) {
                                  setState(() => hasKneePain = value!);
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        const Text('Back Pain?',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        Row(
                          children: [
                            Expanded(
                              child: RadioListTile<bool>(
                                title: const Text('Yes'),
                                value: true,
                                groupValue: backPain,
                                onChanged: (value) {
                                  setState(() => backPain = value!);
                                },
                              ),
                            ),
                            Expanded(
                              child: RadioListTile<bool>(
                                title: const Text('No'),
                                value: false,
                                groupValue: backPain,
                                onChanged: (value) {
                                  setState(() => backPain = value!);
                                },
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(
                          height: 15,
                        ),

                        TextFormField(
                          decoration: const InputDecoration(
                            labelText: 'Plank Hold Time (Seconds)',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty)
                              return 'Please enter seconds';
                            return null;
                          },
                          onChanged: (value) =>
                              plankHoldTime = int.tryParse(value) ?? 0,
                        ),

                        const SizedBox(
                          height: 15,
                        ),
                        const Text('Squat Assessment Score:',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        Wrap(
                          spacing: 8,
                          children:
                              ['Excellent', 'Good', 'Improve'].map((score) {
                            return ChoiceChip(
                              label: Text(score),
                              selected: squatAssessmentScore == score,
                              onSelected: (selected) {
                                setState(() => squatAssessmentScore = score);
                              },
                            );
                          }).toList(),
                        ),

                        const SizedBox(height: 20),

                        // Action Buttons
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('CANCEL'),
                                style: OutlinedButton.styleFrom(
                                  padding: EdgeInsets.symmetric(vertical: 15),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  if (formKey.currentState!.validate()) {
                                    final assessment = FitnessAssessment(
                                      weight: weight,
                                      weightUnit: weightUnit,
                                      armMeasurement: armMeasurement,
                                      waistMeasurement: waistMeasurement,
                                      bmi: bmi,
                                      flexibilityScore: flexibilityScore,
                                      hasKneePain: hasKneePain,
                                      // Add other default values
                                      abdominalMeasurement:
                                          abdominalMeasurement,
                                      thighMeasurement: thighMeasurement,
                                      armsMeasurement: armMeasurement,
                                      bodyFatPercentage: bodyFat,
                                      hipMobilityScore: hipMobilityScore,
                                      hasBackPain: backPain,
                                      plankHoldTime: plankHoldTime,
                                      squatAssessmentScore:
                                          squatAssessmentScore,
                                      userId: _userId ?? "",
                                    );
                                    Navigator.pop(context, assessment);
                                  }
                                },
                                child: const Text('SAVE'),
                                style: ElevatedButton.styleFrom(
                                    padding: EdgeInsets.symmetric(vertical: 15),
                                    foregroundColor: Colors.white,
                                    backgroundColor: Colors.black),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<CulinaryAssessment?> showCulinaryAssessmentDialog(
      BuildContext context) async {
    final formKey = GlobalKey<FormState>();
    String cookingExperience = 'No Experience';
    int hoursAvailable = 0;
    final cuisinesController = TextEditingController();
    final List<String> equipmentUsed = [];
    final otherEquipmentController = TextEditingController();

    return await showModalBottomSheet<CulinaryAssessment>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: SingleChildScrollView(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'CULINARY ASSESSMENT',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),

                        // Cooking Experience
                        const Text('Cooking Experience Level:',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        Column(
                          children: [
                            RadioListTile(
                              title: const Text('Home Cook'),
                              value: 'Home Cook',
                              groupValue: cookingExperience,
                              onChanged: (value) => setState(
                                  () => cookingExperience = value.toString()),
                            ),
                            RadioListTile(
                              title: const Text('Chef'),
                              value: 'Chef',
                              groupValue: cookingExperience,
                              onChanged: (value) => setState(
                                  () => cookingExperience = value.toString()),
                            ),
                            RadioListTile(
                              title: const Text('No Experience'),
                              value: 'No Experience',
                              groupValue: cookingExperience,
                              onChanged: (value) => setState(
                                  () => cookingExperience = value.toString()),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),

                        // Hours Available
                        TextFormField(
                          decoration: const InputDecoration(
                            labelText: 'Hours available per week',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty)
                              return 'Please enter hours';
                            return null;
                          },
                          onChanged: (value) =>
                              hoursAvailable = int.tryParse(value) ?? 0,
                        ),
                        const SizedBox(height: 15),

                        // Cuisines
                        TextFormField(
                          controller: cuisinesController,
                          decoration: const InputDecoration(
                            labelText: 'Cuisines you can cook',
                            hintText: 'e.g., Italian, Mexican, Indian',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 15),

                        // Equipment
                        const Text('Equipment Used:',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        Wrap(
                          spacing: 8,
                          children: [
                            'Stove/Oven',
                            'Blender/Food Processor',
                            'Air Fryer',
                            'Grill',
                            'Sous Vide'
                          ].map((equipment) {
                            return FilterChip(
                              label: Text(equipment),
                              selected: equipmentUsed.contains(equipment),
                              onSelected: (selected) {
                                setState(() {
                                  if (selected) {
                                    equipmentUsed.add(equipment);
                                  } else {
                                    equipmentUsed.remove(equipment);
                                  }
                                });
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 10),

                        // Other Equipment
                        TextFormField(
                          controller: otherEquipmentController,
                          decoration: const InputDecoration(
                            labelText: 'Other Equipment',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Action Buttons
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('CANCEL'),
                                style: OutlinedButton.styleFrom(
                                  padding: EdgeInsets.symmetric(vertical: 15),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  if (formKey.currentState!.validate()) {
                                    final cuisines = cuisinesController.text
                                        .split(',')
                                        .map((e) => e.trim())
                                        .toList();

                                    if (otherEquipmentController
                                        .text.isNotEmpty) {
                                      equipmentUsed
                                          .add(otherEquipmentController.text);
                                    }

                                    final assessment = CulinaryAssessment(
                                      cookingExperience: cookingExperience,
                                      hoursAvailable: hoursAvailable,
                                      cuisines: cuisines,
                                      equipmentUsed: equipmentUsed,
                                      otherEquipment:
                                          otherEquipmentController.text.isEmpty
                                              ? null
                                              : otherEquipmentController.text,
                                      userId: _userId ?? "",
                                    );
                                    Navigator.pop(context, assessment);
                                  }
                                },
                                child: const Text('SAVE'),
                                style: ElevatedButton.styleFrom(
                                    padding: EdgeInsets.symmetric(vertical: 15),
                                    foregroundColor: Colors.white,
                                    backgroundColor: Colors.black),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<MoodWellnessAssessment?> showMoodWellnessAssessmentDialog(
      BuildContext context) async {
    bool smokes = false;
    String? smokingFrequency;
    bool practicesMeditation = false;
    bool practicesYoga = false;
    int stressLevel = 5;
    String mood = 'Neutral';
    String sleepQuality = 'Good';
    String energyLevel = 'Moderate';
    final additionalPracticesController = TextEditingController();

    return await showModalBottomSheet<MoodWellnessAssessment>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: SingleChildScrollView(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'MOOD & WELLNESS ASSESSMENT',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),

                      // Smoking
                      const Text('Do You Smoke?',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      Row(
                        children: [
                          Expanded(
                            child: RadioListTile<bool>(
                              title: const Text('Yes'),
                              value: true,
                              groupValue: smokes,
                              onChanged: (value) {
                                setState(() => smokes = value!);
                              },
                            ),
                          ),
                          Expanded(
                            child: RadioListTile<bool>(
                              title: const Text('No'),
                              value: false,
                              groupValue: smokes,
                              onChanged: (value) {
                                setState(() => smokes = value!);
                              },
                            ),
                          ),
                        ],
                      ),
                      if (smokes) ...[
                        const SizedBox(height: 10),
                        TextFormField(
                          decoration: const InputDecoration(
                            labelText: 'How often? (times per day/week/month)',
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (value) => smokingFrequency = value,
                        ),
                        const SizedBox(height: 10),
                      ],
                      const Divider(height: 30),

                      // Practices
                      const Text('Practices:',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      CheckboxListTile(
                        title: const Text('Do you practice meditation?'),
                        value: practicesMeditation,
                        onChanged: (value) {
                          setState(() => practicesMeditation = value ?? false);
                        },
                        controlAffinity: ListTileControlAffinity.leading,
                      ),
                      CheckboxListTile(
                        title: const Text('Do you practice yoga?'),
                        value: practicesYoga,
                        onChanged: (value) {
                          setState(() => practicesYoga = value ?? false);
                        },
                        controlAffinity: ListTileControlAffinity.leading,
                      ),
                      const Divider(height: 30),

                      // Stress Level
                      const Text('Stress Level (1-10):',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      Slider(
                        value: stressLevel.toDouble(),
                        min: 1,
                        max: 10,
                        divisions: 9,
                        label: '$stressLevel',
                        onChanged: (value) {
                          setState(() => stressLevel = value.toInt());
                        },
                      ),
                      const Divider(height: 30),

                      // Mood
                      const Text('Overall Mood Today:',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children:
                              ['Happy', 'Neutral', 'Sad', 'Anxious'].map((m) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(m),
                                selected: mood == m,
                                onSelected: (selected) {
                                  setState(() => mood = m);
                                },
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const Divider(height: 30),

                      // Sleep Quality
                      const Text('Sleep Quality (Last Night):',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: ['Excellent', 'Good', 'Fair', 'Poor']
                              .map((quality) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(quality),
                                selected: sleepQuality == quality,
                                onSelected: (selected) {
                                  setState(() => sleepQuality = quality);
                                },
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const Divider(height: 30),

                      // Energy Level
                      const Text('Energy Levels (Today):',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: ['High', 'Moderate', 'Low'].map((level) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(level),
                                selected: energyLevel == level,
                                onSelected: (selected) {
                                  setState(() => energyLevel = level);
                                },
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const Divider(height: 30),

                      // Additional Practices
                      const Text('Additional Wellness Practices:',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      TextFormField(
                        controller: additionalPracticesController,
                        decoration: const InputDecoration(
                          hintText: 'e.g., Journaling, Breathing Exercises',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Action Buttons
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('CANCEL'),
                              style: OutlinedButton.styleFrom(
                                padding: EdgeInsets.symmetric(vertical: 15),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                final additionalPractices =
                                    additionalPracticesController.text
                                        .split(',')
                                        .map((e) => e.trim())
                                        .where((e) => e.isNotEmpty)
                                        .toList();

                                final assessment = MoodWellnessAssessment(
                                  smokes: smokes,
                                  smokingFrequency: smokingFrequency,
                                  practicesMeditation: practicesMeditation,
                                  practicesYoga: practicesYoga,
                                  stressLevel: stressLevel,
                                  mood: mood,
                                  sleepQuality: sleepQuality,
                                  energyLevel: energyLevel,
                                  additionalPractices: additionalPractices,
                                  userId: _userId ?? "",
                                );
                                Navigator.pop(context, assessment);
                              },
                              child: const Text('SAVE'),
                              style: ElevatedButton.styleFrom(
                                  padding: EdgeInsets.symmetric(vertical: 15),
                                  foregroundColor: Colors.white,
                                  backgroundColor: Colors.black),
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

  Future<MedicalAssessment?> showMedicalAssessmentDialog(
      BuildContext context) async {
    DateTime? lastVisitDate;
    String? insuranceProvider;
    String? policyNumber;
    bool isTakingMedications = false;
    bool hasChronicConditions = false;
    AppointmentReason? selectedReason;

    return await showModalBottomSheet<MedicalAssessment>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: SingleChildScrollView(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'MEDICAL ASSESSMENT',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),

                      // Last Doctor's Visit
                      const Text('Last Doctor\'s Visit',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(2000),
                            lastDate: DateTime.now(),
                          );
                          if (date != null) {
                            setState(() => lastVisitDate = date);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            lastVisitDate != null
                                ? DateFormat('MM/dd/yyyy')
                                    .format(lastVisitDate!)
                                : 'Select date',
                          ),
                        ),
                      ),
                      const Divider(height: 30),

                      // Insurance Info
                      const Text('Insurance Info',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      TextFormField(
                        decoration: const InputDecoration(
                          labelText: 'Insurance Provider',
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (value) => insuranceProvider = value,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        decoration: const InputDecoration(
                          labelText: 'Policy Number',
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (value) => policyNumber = value,
                      ),
                      // const SizedBox(height: 8),
                      // ElevatedButton(
                      //   onPressed: () async {
                      //     // Implement file picker logic
                      //     // final result = await FilePicker.platform.pickFiles();
                      //     // if (result != null) {
                      //     //   insuranceCard = File(result.files.single.path!);
                      //     // }
                      //   },
                      //   child: const Text('Upload Insurance Card'),
                      // ),
                      const Divider(height: 30),

                      // Medications & Conditions
                      const Text('Current Medications & Conditions',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        title: const Text('Taking medications or supplements?'),
                        value: isTakingMedications,
                        onChanged: (value) {
                          setState(() => isTakingMedications = value);
                        },
                      ),
                      SwitchListTile(
                        title:
                            const Text('Any chronic conditions or allergies?'),
                        value: hasChronicConditions,
                        onChanged: (value) {
                          setState(() => hasChronicConditions = value);
                        },
                      ),
                      const Divider(height: 30),

                      // Reason for Appointment
                      const Text('Reason for Appointment',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      ...AppointmentReason.values.map((reason) {
                        return RadioListTile<AppointmentReason>(
                          title: Text(_formatReason(reason)),
                          value: reason,
                          groupValue: selectedReason,
                          onChanged: (value) {
                            setState(() => selectedReason = value);
                          },
                        );
                      }).toList(),
                      const Divider(height: 30),

                      // Action Buttons
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('CANCEL'),
                              style: OutlinedButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 15),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                if (lastVisitDate == null ||
                                    selectedReason == null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                          'Please fill all required fields'),
                                    ),
                                  );
                                  return;
                                }

                                final assessment = MedicalAssessment(
                                  lastDoctorVisit: lastVisitDate!,
                                  insuranceProvider: insuranceProvider,
                                  policyNumber: policyNumber,
                                  insuranceCardUrl: null, // Set after upload
                                  isTakingMedications: isTakingMedications,
                                  hasChronicConditions: hasChronicConditions,
                                  reason: selectedReason!,
                                  userId: _userId ?? "",
                                );
                                Navigator.pop(context, assessment);
                              },
                              child: const Text('SAVE'),
                              style: ElevatedButton.styleFrom(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 15),
                                  foregroundColor: Colors.white,
                                  backgroundColor: Colors.black),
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

  String _formatReason(AppointmentReason reason) {
    switch (reason) {
      case AppointmentReason.annualWellness:
        return 'Annual Wellness Check-Up';
      case AppointmentReason.telehealthScreening:
        return 'Telehealth Screening';
      case AppointmentReason.nutritionCounseling:
        return 'Nutrition & Lifestyle Counseling';
      case AppointmentReason.other:
        return 'Other';
    }
  }

  Future<InterestAssessment?> showInterestAssessmentDialog(
      BuildContext context) async {
    final Map<String, bool> interests = {
      // Fitness
      'Strength Training': false,
      'Cardio': false,
      'Yoga / Mobility': false,
      'HIIT': false,
      'Weight Loss': false,
      'Functional Training': false,

      // Nutrition
      'Plant-Based': false,
      'Meal Prep': false,
      'Gut Health': false,
      'Supplements': false,
      'Weight Management': false,

      // Lifestyle
      'Stress Relief': false,
      'Better Sleep': false,
      'Mindfulness': false,
      'Morning Routines': false,
      'Focus & Energy': false,

      // Sports
      'Basketball': false,
      'Soccer': false,
      'Running': false,
      'Swimming': false,
      'Martial Arts': false,
      'Tennis': false,

      // Goals
      'Build Muscle': false,
      'Lose Weight': false,
      'Improve Endurance': false,
      'Increase Flexibility': false,
      'Stay Consistent': false,

      // App Features
      'Daily Challenges': false,
      'Live Classes': false,
      'Progress Tracker': false,
      'Meal Logging': false,
      'Recipes': false,
      'Group Coaching': false,
    };

    String? additionalNotes;

    return await showModalBottomSheet<InterestAssessment>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: SingleChildScrollView(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'INTEREST ASSESSMENT',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Select your areas of interest',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Interest Selection
                      Container(
                        constraints: BoxConstraints(
                          maxHeight: MediaQuery.of(context).size.height * 0.4,
                        ),
                        child: SingleChildScrollView(
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: interests.keys.map((key) {
                              return FilterChip(
                                label: Text(key),
                                selected: interests[key]!,
                                onSelected: (bool selected) {
                                  setState(() {
                                    interests[key] = selected;
                                  });
                                },
                                selectedColor: Colors.blue[100],
                                checkmarkColor: Colors.blue,
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Divider(),

                      // Additional Notes
                      const Text(
                        'Additional Notes',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        maxLines: 3,
                        decoration: const InputDecoration(
                          hintText: 'Any other interests or comments...',
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (value) => additionalNotes = value,
                      ),
                      const SizedBox(height: 20),

                      // Action Buttons
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('CANCEL'),
                              style: OutlinedButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 15),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                final selected = interests.entries
                                    .where((entry) => entry.value)
                                    .map((entry) => entry.key)
                                    .toList();

                                if (selected.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                          'Please select at least one interest'),
                                    ),
                                  );
                                  return;
                                }

                                final assessment = InterestAssessment(
                                  selectedInterests: selected,
                                  additionalNotes: additionalNotes,
                                  userId: _userId ?? "",
                                );
                                Navigator.pop(context, assessment);
                              },
                              child: const Text('SAVE'),
                              style: ElevatedButton.styleFrom(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 15),
                                  foregroundColor: Colors.white,
                                  backgroundColor: Colors.black),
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
}
