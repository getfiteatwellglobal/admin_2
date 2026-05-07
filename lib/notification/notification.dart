import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/services.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:http/http.dart' as http;

import 'get_server_key.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  Future<void> initialize() async {
    tz.initializeTimeZones();

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await flutterLocalNotificationsPlugin.initialize(
      const InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      ),
    );

    // Listen for foreground messages
    FirebaseMessaging.onMessage.listen(showNotification);
  }

  Future<void> showNotification(RemoteMessage message) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'high_importance_channel',
      'High Importance Notifications',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
    );

    const NotificationDetails notificationDetails =
        NotificationDetails(android: androidDetails);

    await flutterLocalNotificationsPlugin.show(
      0, // Notification ID
      message.notification?.title ?? 'No Title',
      message.notification?.body ?? 'No Body',
      notificationDetails,
    );
  }

  // final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
  //     FlutterLocalNotificationsPlugin();

  // Future<void> initialize() async {
  //   tz.initializeTimeZones();

  //   const AndroidInitializationSettings androidSettings =
  //       AndroidInitializationSettings('@mipmap/ic_launcher');

  //   const DarwinInitializationSettings iosSettings =
  //       DarwinInitializationSettings(
  //     requestAlertPermission: true,
  //     requestBadgePermission: true,
  //     requestSoundPermission: true,
  //   );

  //   await flutterLocalNotificationsPlugin.initialize(
  //     const InitializationSettings(
  //       android: androidSettings,
  //       iOS: iosSettings,
  //     ),
  //   );
  // }

  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    String? payload,
  }) async {
    try {
      final tz.TZDateTime tzScheduledTime = tz.TZDateTime.from(
        scheduledTime,
        tz.local,
      );

      await flutterLocalNotificationsPlugin.zonedSchedule(
          id,
          title,
          body,
          tzScheduledTime,
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'class_reminders',
              'Class Reminders',
              importance: Importance.high,
              priority: Priority.high,
            ),
            iOS: DarwinNotificationDetails(
              presentAlert: true,
              presentBadge: true,
              presentSound: true,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle);
    } catch (e) {
      print('Notification scheduling error: $e');
    }
  }

  Future<void> sendTaskNotification({
    required String userId,
    required String title,
    required String body,
    required String taskId,
    String? senderId,
    String? senderType, // 'coach', 'doctor', or 'system'
  }) async {
    try {
      // 1. Get the recipient's FCM token
      final userDoc = await _firestore.collection('users').doc(userId).get();
      final fcmToken = userDoc.data()?['fcmtoken'] as String?;
      String serverKey = await GetServerKey().getServerKeyToken();

      if (fcmToken == null) {
        print('No FCM token found for user $userId');
        return;
      }

      // 2. Prepare notification payload for FCM v1 API
      final message = {
        'message': {
          'token': fcmToken,
          'notification': {
            'title': title,
            'body': body,
          },
          'data': {
            'type': 'task',
            'taskId': taskId,
            'senderId': senderId ?? '',
            'senderType': senderType ?? 'system',
            'click_action': 'FLUTTER_NOTIFICATION_CLICK',
          },
        }
      };

      // 3. Send the notification using HTTP API
      final response = await http.post(
        Uri.parse(
            'https://fcm.googleapis.com/v1/projects/get-fit-eat-well-70ea0/messages:send'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $serverKey',
        },
        body: jsonEncode(message),
      );

      if (response.statusCode == 200) {
        print('Notification sent successfully');
      } else {
        print('Failed to send notification: ${response.body}');
      }

      // 4. Also show local notification
      await showNotification(RemoteMessage(
        notification: RemoteNotification(
          title: title,
          body: body,
        ),
        data: {
          'type': 'task',
          'taskId': taskId,
          'senderId': senderId ?? '',
          'senderType': senderType ?? 'system',
        },
      ));
    } catch (e) {
      print('Error sending notification: $e');
    }
  }

  /// Subscribes a list of FCM tokens to a topic using the FCM Instance ID API.
  /// Processes in chunks of 1000 (API limit). This is idempotent — safe to call repeatedly.
  Future<void> batchSubscribeToTopic(List<String> tokens, String topic) async {
    if (tokens.isEmpty) return;
    const chunkSize = 1000;
    final serverKey = await GetServerKey().getServerKeyToken();

    for (int i = 0; i < tokens.length; i += chunkSize) {
      final chunk = tokens.sublist(
          i, (i + chunkSize) < tokens.length ? (i + chunkSize) : tokens.length);
      final response = await http.post(
        Uri.parse('https://iid.googleapis.com/iid/v1:batchAdd'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $serverKey',
          'access_token_auth': 'true',
        },
        body: jsonEncode({
          'to': '/topics/$topic',
          'registration_tokens': chunk,
        }),
      );
      if (response.statusCode != 200) {
        print('Topic subscription failed for chunk at $i: ${response.body}');
      }
    }
  }

  /// Sends a single announcement notification to an FCM topic.
  /// One API call reaches all devices subscribed to the topic.
  Future<void> sendAnnouncementNotification({
    required String title,
    required String body,
    required String senderId,
    String topic = 'all_users',
  }) async {
    final serverKey = await GetServerKey().getServerKeyToken();

    final message = {
      'message': {
        'topic': topic,
        'notification': {
          'title': title,
          'body': body,
        },
        'data': {
          'type': 'announcement',
          'senderId': senderId,
          'senderType': 'admin',
          'click_action': 'FLUTTER_NOTIFICATION_CLICK',
        },
      }
    };

    final response = await http.post(
      Uri.parse(
          'https://fcm.googleapis.com/v1/projects/get-fit-eat-well-70ea0/messages:send'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $serverKey',
      },
      body: jsonEncode(message),
    );

    if (response.statusCode == 200) {
      print('Announcement sent successfully to topic "$topic"');
    } else {
      throw Exception(
          'Failed to send announcement to topic "$topic": ${response.body}');
    }
  }
}
