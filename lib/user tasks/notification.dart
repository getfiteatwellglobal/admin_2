import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../model/coach_request_model.dart';
import '../notification/notification.dart';

class NotificationScreen extends StatefulWidget {
  final String userId;

  NotificationScreen({super.key, required this.userId});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  // Example list of notifications
  final List<Map<String, dynamic>> notifications = [
    {
      'title': 'New Class ',
      'description': 'A new Yoga class has been added. Check it out!',
      'timestamp': '2 hours ago',
      'isRead': false,
    },
    {
      'title': 'Class ',
      'description': 'Your Pilates class starts in 30 minutes.',
      'timestamp': '1 day ago',
      'isRead': true,
    },
    {
      'title': 'Class Can',
      'description':
          'The HIIT class scheduled for tomorrow has been cancelled.',
      'timestamp': '3 days ago',
      'isRead': true,
    },
  ];

  Future<void> handleJoinRequest({
    required String groupId,
    required String userId,
    required bool approve,
  }) async {
    try {
      final groupRef = FirebaseFirestore.instance.collection('groups').doc(groupId);

      if (approve) {
        // Get user data
        final userDoc = await FirebaseFirestore.instance.collection('users').doc(userId).get();
        final userName = userDoc.data()?['firstName'] + ' ' + userDoc.data()?['lastName'] ?? 'Unknown';
        final userEmail = userDoc.data()?['email'] ?? '';

        // Add to joined users
        await groupRef.collection('joinedUsers').doc(userId).set({
          'userName': userName,
          'email': userEmail,
          'joinedAt': Timestamp.now(),
          'userId': userId,
          'role': 'member',
          'groupId': groupId,
        });

        // Notify user they were approved
        await FirebaseFirestore.instance
            .collection('users')
            .doc(userId)
            .collection('notifications')
            .doc()
            .set({
          'type': 'group_join_approved',
          'groupId': groupId,
          'groupName': (await groupRef.get()).data()?['groupName'] ?? 'Group',
          'createdAt': Timestamp.now(),
          'read': false,
        });
      }

      // Delete the request regardless of approval
      await groupRef.collection('joinRequests').doc(userId).delete();

      // Delete the admin notification
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser != null) {
        final notifications = await FirebaseFirestore.instance
            .collection('users')
            .doc(currentUser.uid)
            .collection('notifications')
            .where('type', isEqualTo: 'group_join_request')
            .where('groupId', isEqualTo: groupId)
            .where('userId', isEqualTo: userId)
            .get();

        for (var doc in notifications.docs) {
          await doc.reference.delete();
        }
      }

      final notificationService = NotificationService();

      await notificationService.sendTaskNotification(
        userId: userId, // The user receiving the notification
        title: 'Group Notification',
        body: 'Your request has been ${approve == true ? 'accepted' : 'rejected'}',
        taskId: '',
        senderId: FirebaseAuth.instance.currentUser!.uid,
        senderType: 'groupMember', // or 'coach'
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(approve ? 'Request approved' : 'Request rejected')),
      );
    } catch (e) {
      print("Error handling join request: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to process request')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        leading: GestureDetector(
            onTap: () {
              Navigator.pop(context);
            },
            child: Icon(Icons.arrow_back)),
        title: Text('Notifications'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          SizedBox(height: 20,),
          Align(alignment: Alignment.topLeft, child: Text('Group Notifications',textAlign: TextAlign.start,)),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(user!.uid)
                  .collection('notifications')
                  .where('type', isEqualTo: 'group_join_request')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  // More detailed error handling
                  if (snapshot.error is FirebaseException &&
                      (snapshot.error as FirebaseException).code == 'permission-denied') {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.error_outline, size: 48, color: Colors.red),
                          SizedBox(height: 16),
                          Text('Permission Denied'),
                          Text('Please check your security rules'),
                        ],
                      ),
                    );
                  }
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                  
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }
                  
                final notifications = snapshot.data?.docs ?? [];
                  
                if (notifications.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.notifications_none, size: 48, color: Colors.black),
                        SizedBox(height: 16),
                        Text('No pending requests'),
                      ],
                    ),
                  );
                }
                  
                return RefreshIndicator(
                  onRefresh: () async {
                    // Force a refresh if needed
                  },
                  child: ListView.builder(
                    itemCount: notifications.length,
                    itemBuilder: (context, index) {
                      final notification = notifications[index].data() as Map<String, dynamic>;
                      return Dismissible(
                        key: Key(notifications[index].id),
                        background: Container(color: Colors.red),
                        confirmDismiss: (direction) async {
                          // Handle swipe to dismiss
                          return await showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: Text('Delete Request?'),
                              content: Text('Do you want to delete this request?'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context, false),
                                  child: Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  child: Text('Delete'),
                                ),
                              ],
                            ),
                          );
                        },
                        onDismissed: (direction) {
                          // Delete the notification when dismissed
                          notifications[index].reference.delete();
                        },
                        child: Card(
                          margin: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                          child: ListTile(
                            leading: CircleAvatar(
                              child: Icon(Icons.person_add,color: Colors.black,),
                            ),
                            title: Text('${notification['userName']} wants to join ${notification['groupName']}'),
                            subtitle: Text('Tap to respond'),
                            onTap: () {
                              showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: Text('Join Request'),
                                  content: Text('Approve ${notification['userName']} to join ${notification['groupName']}?'),
                                  actions: [
                                    TextButton(
                                      onPressed: () {
                                        Navigator.pop(context);
                                        handleJoinRequest(
                                          groupId: notification['groupId'],
                                          userId: notification['userId'],
                                          approve: false,
                                        );
                                        // Delete the notification
                                        notifications[index].reference.delete();
                                      },
                                      child: Text('Reject', style: TextStyle(color: Colors.red)),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        Navigator.pop(context);
                                        handleJoinRequest(
                                          groupId: notification['groupId'],
                                          userId: notification['userId'],
                                          approve: true,
                                        );
                                        // Delete the notification
                                        notifications[index].reference.delete();
                                      },
                                      child: Text('Approve', style: TextStyle(color: Colors.green)),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
          SizedBox(height: 20,),
          Align(alignment: Alignment.topLeft, child: Text("Coach Notifications")),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('notifications')
                  .where('coachId', isEqualTo: widget.userId)
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                  
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }
                  
                final notifications = snapshot.data!.docs;
                  
                if (notifications.isEmpty) {
                  return Center(child: Text('No notifications yet'));
                }
                  
                return Expanded(
                  child: ListView.builder(
                    itemCount: notifications.length,
                    itemBuilder: (context, index) {
                      final notification = notifications[index];
                      final data = notification.data() as Map<String, dynamic>;
                  
                      return Card(
                        margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        child: ListTile(
                          title: Text(data['message']),
                          subtitle: Text(_formatDate(data['createdAt'])),
                          trailing: data['type'] == 'coach_request'
                              ? _buildRequestStatus(data)
                              : null,
                          onTap: () {
                            if (data['type'] == 'coach_request') {
                              _showRequestDetails(context, notification.id, data, );
                            }
                          },
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      // SingleChildScrollView(
      //   child: Column(
      //     children: [
      //       SizedBox(
      //         height: 400,
      //         child: ListView.builder(
      //           itemCount: notifications.length,
      //           itemBuilder: (context, index) {
      //             final notification = notifications[index];
      //             return NotificationItem(
      //               title: notification['title'],
      //               description: notification['description'],
      //               timestamp: notification['timestamp'],
      //               isRead: notification['isRead'],
      //             );
      //           },
      //         ),
      //       ),
      //       SizedBox(height: 20,),
      //
      //     ],
      //   ),
      // ),
    );
  }
  Widget _buildRequestStatus(Map<String, dynamic> data) {
    final status = data['status'] ?? 'pending';
    Color color;

    switch (status) {
      case 'accepted':
        color = Colors.green;
        break;
      case 'rejected':
        color = Colors.red;
        break;
      default:
        color = Colors.orange;
    }

    return Chip(
      label: Text(status.toUpperCase()),
      backgroundColor: color.withOpacity(0.2),
      labelStyle: TextStyle(color: color),
    );
  }

  void _showRequestDetails(
      BuildContext context, String notificationId, Map<String, dynamic> data) async {
    // Fetch the full request details
    final requestDoc = await FirebaseFirestore.instance
        .collection('coach_requests')
        .doc(data['requestId'])
        .get();

    if (!requestDoc.exists) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Request not found')),
      );
      return;
    }

    final request = CoachRequest.fromMap(
        requestDoc.data() as Map<String, dynamic>, requestDoc.id);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Coaching Request'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('From: ${request.userName}'),
              Text('Email: ${request.userEmail}'),
              SizedBox(height: 16),
              Text('Services: ${request.servicesNeeded.join(', ')}'),
              Text('Sessions: ${request.sessionsPerWeek}'),
              Text('Budget: ${request.budgetPerSession}'),
              if (request.specialStatus.isNotEmpty)
                Text('Special Status: ${request.specialStatus}'),
              SizedBox(height: 16),
              Text('Notes:'),
              Text(request.notes),
            ],
          ),
        ),
        actions: [
          if (request.status == 'requested') ...[
            TextButton(
              onPressed: () => _updateRequestStatus(
                context,
                notificationId,
                requestDoc.id,
                'rejected',
                request.userId,
                request.coachId
              ),
              child: Text('REJECT', style: TextStyle(color: Colors.red)),
            ),
            ElevatedButton(
              onPressed: () => _updateRequestStatus(
                context,
                notificationId,
                requestDoc.id,
                'accepted',
                  request.userId,
                  request.coachId
              ),
              child: Text('ACCEPT'),
            ),
          ] else ...[
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('CLOSE'),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _updateRequestStatus(
      BuildContext context,
      String notificationId,
      String requestId,
      String status,
      String userId,
      String coachId
      ) async {
    try {
      // Update request status
      await FirebaseFirestore.instance
          .collection('coach_requests')
          .doc(requestId)
          .update({'status': status});

      // Update notification
      await FirebaseFirestore.instance
          .collection('notifications')
          .doc(notificationId)
          .update({'status': status});

      final notificationService = NotificationService();

      // After successfully assigning a task:
      await notificationService.sendTaskNotification(
        userId: userId, // receiving user
        title: 'Coach Appointment Request Notification',
        body: 'coach request has been $status',
        taskId: '',
        senderId: FirebaseAuth.instance.currentUser!.uid,
        senderType: 'coach', // or 'coach'
      );

      Navigator.pop(context); // Close details dialog

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Request $status')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update request: ${e.toString()}')),
      );
    }
  }

  String _formatDate(Timestamp timestamp) {
    return DateFormat('MMM dd, yyyy - hh:mm a').format(timestamp.toDate());
  }
}

class NotificationItem extends StatelessWidget {
  final String title;
  final String description;
  final String timestamp;
  final bool isRead;

  const NotificationItem({
    Key? key,
    required this.title,
    required this.description,
    required this.timestamp,
    required this.isRead,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      elevation: 2.0,
      color: isRead
          ? Colors.white
          : Colors.blue[50], // Highlight unread notifications
      child: ListTile(
        contentPadding: EdgeInsets.all(16.0),
        leading: Icon(
          Icons.notifications,
          color: isRead ? Colors.grey : Colors.blue,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 4.0),
            Text(description),
            SizedBox(height: 8.0),
            Text(
              timestamp,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12.0,
              ),
            ),
          ],
        ),
        onTap: () async {
          // Handle notification tap (e.g., mark as read or navigate to details)
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Notification tapped: $title')),
          );
        },
      ),
    );
  }
}
