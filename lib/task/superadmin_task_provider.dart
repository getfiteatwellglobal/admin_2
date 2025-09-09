import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';

import '../notification/notification.dart';
import 'completed_task_model.dart';

class SuperAdminTaskProvider with ChangeNotifier {
  List<CompletedTask> _allCompletedTasks = [];
  bool _isLoading = false;

  List<CompletedTask> get allCompletedTasks => _allCompletedTasks;
  bool get isLoading => _isLoading;

  Future<void> fetchAllCompletedTasks() async {
    _isLoading = true;
    notifyListeners();

    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collectionGroup('wellness_tasks')
          .where('completed', isEqualTo: true)
          .orderBy('createdAt', descending: true) // Changed to createdAt
          .get();

      _allCompletedTasks = querySnapshot.docs.map((doc) {
        final data = doc.data();
        final userId = doc.reference.path.split('/')[1];
        return CompletedTask(
          id: data['id'] ?? doc.id,
          userId: userId,
          name: data['name'] ?? 'Unnamed Task',
          screen: data['screen'] ?? 'unknown',
          createdAt: data['createdAt']?.toDate(), // Use createdAt here too
          assignedBy: data['assignedBy'],
          hasAnswers: data['hasAnswers'] ?? false,
          questions: (data['questions'] as List?)?.map((q) => TaskQuestion.fromMap(q)).toList() ?? [],
        );
      }).toList();
    } catch (e) {
      print('Error fetching completed tasks: $e');
      _allCompletedTasks = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> assignTaskToAllUsers({
    required String name,
    required String screen,
    List<TaskQuestion> questions = const [],
  }) async {
    try {
      // Get all user IDs
      final usersSnapshot = await FirebaseFirestore.instance.collection('users').get();

      // Create a batch for bulk operations
      final batch = FirebaseFirestore.instance.batch();

      // Get notification service
      final notificationService = NotificationService();

      for (final userDoc in usersSnapshot.docs) {
        final userId = userDoc.id;
        final docRef = FirebaseFirestore.instance
            .collection('users_task')
            .doc(userId)
            .collection('wellness_tasks')
            .doc();

        batch.set(docRef, {
          'id': docRef.id,
          'name': name,
          'completed': false,
          'screen': screen,
          'createdAt': FieldValue.serverTimestamp(),
          'assignedBy': 'Super Admin',
          'questions': questions.map((q) => q.toMap()).toList(),
          'hasAnswers': false,
        });

        // Send notification to each user
        // await notificationService.sendTaskNotification(
        //   userId: userId,
        //   title: 'New Task Assigned',
        //   body: '$name has been assigned to you',
        //   taskId: docRef.id,
        //   senderId: FirebaseAuth.instance.currentUser!.uid,
        //   senderType: 'superadmin',
        // );
      }

      await batch.commit();
    } catch (e) {
      print('Error assigning task to all users: $e');
      rethrow;
    }
  }



  Future<void> assignTaskToSelectedUser({
    required String userId,
    required String name,
    required String screen,
    List<TaskQuestion> questions = const [],
  }) async {
    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .get();

      if (!userDoc.exists) {
        print('User not found: $userId');
        return;
      }

      final userData = userDoc.data()!;
      final userName =
      '${userData['firstName'] ?? ''} ${userData['lastName'] ?? ''}'.trim();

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
        'assignedBy': 'Super Admin',
        'questions': questions.map((q) => q.toMap()).toList(),
        'hasAnswers': false,
        'userName': userName,
      });

      // Optional: Send notification
      final notificationService = NotificationService();
      await notificationService.sendTaskNotification(
        userId: userId,
        title: 'New Task Assigned',
        body: '$name has been assigned to you',
        taskId: docRef.id,
        senderId: FirebaseAuth.instance.currentUser!.uid,
        senderType: 'superadmin',
      );
    } catch (e) {
      print('Error assigning task to user $userId: $e');
      rethrow;
    }
  }


}
