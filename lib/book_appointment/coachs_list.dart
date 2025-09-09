import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/coachs_cubit.dart';
import '../model/coach_request_model.dart';
import '../notification/notification.dart';
import 'coach_book_appointment.dart';

class CoachList extends StatefulWidget {
  const CoachList({super.key});

  @override
  State<CoachList> createState() => _CoachListState();
}

class _CoachListState extends State<CoachList> {
  final TextEditingController _searchController = TextEditingController();
  final User? currentUser = FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    context.read<CoachCubit>().fetchCoach();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Coaches")),
      body: Column(
        children: [
          // Search Field
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              onChanged: (query) =>
                  context.read<CoachCubit>().searchCoach(query),
              decoration: InputDecoration(
                labelText: "Search by Name",
                prefixIcon: const Icon(Icons.search),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),

          // Coaches List
          Expanded(
            child: BlocBuilder<CoachCubit, CoachState>(
              builder: (context, state) {
                if (state is CoachLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is CoachLoaded) {
                  final coaches = state.filteredCoach;

                  if (coaches.isEmpty) {
                    return const Center(child: Text("No coaches found."));
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.all(8),
                    itemCount: coaches.length,
                    separatorBuilder: (_, __) => const Divider(),
                    itemBuilder: (context, index) {
                      final coach = coaches[index];
                      return Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.blueAccent,
                            child: Text(coach.firstName[0]),
                          ),
                          title: Text("${coach.firstName} ${coach.lastName}",
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(coach.city),
                              Text(coach.coachService),
                            ],
                          ),
                          trailing: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                            stream: FirebaseFirestore.instance
                                .collection('coach_requests')
                                .where('coachId', isEqualTo: coach.id)
                                .where('userId', isEqualTo: currentUser?.uid ?? '')
                                .limit(1)
                                .snapshots(),
                            builder: (context, snapshot) {
                              if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
                                final doc = snapshot.data!.docs.first;
                                final request = CoachRequest.fromMap(doc.data(), doc.id);

                                return Chip(
                                  label: Text(request.status.toUpperCase()),
                                  backgroundColor: _getStatusColor(request.status),
                                );
                              }

                              return const Icon(Icons.arrow_forward_ios);
                            },
                          ),
                          onTap: () async {
                            final query = await FirebaseFirestore.instance
                                .collection('coach_requests')
                                .where('coachId', isEqualTo: coach.id)
                                .where('userId', isEqualTo: currentUser?.uid ?? '')
                                .limit(1)
                                .get();

                            if (query.docs.isNotEmpty) {
                              final request = CoachRequest.fromMap(query.docs.first.data(), query.docs.first.id);

                              if (request.status.toLowerCase() == 'accepted') {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => CoachBookAppointmentScreen(coachId: coach.id), // Replace with your screen
                                  ),
                                );
                              } else {
                                showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text('Request Pending'),
                                    content: Text('Your request is currently "${request.status}". Please wait.'),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context),
                                        child: const Text('OK'),
                                      ),
                                    ],
                                  ),
                                );
                              }
                            } else {
                              showDialog(
                                context: context,
                                builder: (context) => CoachRequestDialog(
                                  coachId: coach.id,
                                  coachName: "${coach.firstName} ${coach.lastName}",
                                ),
                              );
                            }
                          },
                        ),
                      );
                    },
                  );
                } else if (state is CoachError) {
                  return Center(child: Text("Error: ${state.message}"));
                }
                return const Center(child: Text("No coaches found."));
              },
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'accepted':
        return Colors.green.withOpacity(0.2);
      case 'rejected':
        return Colors.red.withOpacity(0.2);
      default:
        return Colors.orange.withOpacity(0.2);
    }
  }
}

class CoachRequestDialog extends StatefulWidget {
  final String coachId;
  final String coachName;

  const CoachRequestDialog({
    required this.coachId,
    required this.coachName,
    Key? key,
  }) : super(key: key);

  @override
  _CoachRequestDialogState createState() => _CoachRequestDialogState();
}

class _CoachRequestDialogState extends State<CoachRequestDialog> {
  bool shareProfileInfo = true;
  final List<String> servicesNeeded = [];
  String? sessionsPerWeek;
  String? budgetPerSession;
  String? specialStatus;
  final TextEditingController notesController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Quick Coach Request'),
          Text(
            widget.coachName,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Share profile info
            Text('1. Share existing profile info?',
                style: TextStyle(fontWeight: FontWeight.bold)),
            Row(
              children: [
                Radio(
                  value: true,
                  groupValue: shareProfileInfo,
                  onChanged: (value) {
                    setState(() => shareProfileInfo = value as bool);
                  },
                ),
                Text('Yes, share my data'),
              ],
            ),
            Row(
              children: [
                Radio(
                  value: false,
                  groupValue: shareProfileInfo,
                  onChanged: (value) {
                    setState(() => shareProfileInfo = value as bool);
                  },
                ),
                Text('No, I\'ll fill in new info'),
              ],
            ),
            SizedBox(height: 16),

            // 2. Services Needed
            Text('2. Services Needed:',
                style: TextStyle(fontWeight: FontWeight.bold)),
            _buildCheckbox('Personal Training', 'Personal Training'),
            _buildCheckbox(
                'Accountability Coaching', 'Accountability Coaching'),
            _buildCheckbox('Wellness Advice', 'Wellness Advice'),
            SizedBox(height: 16),

            // 3. Sessions per Week
            Text('3. Sessions per Week:',
                style: TextStyle(fontWeight: FontWeight.bold)),
            _buildRadio('1x', '1x'),
            _buildRadio('2x', '2x'),
            _buildRadio('3x+', '3x+'),
            SizedBox(height: 16),

            // 4. Budget per Session
            Text('4. Budget per Session:',
                style: TextStyle(fontWeight: FontWeight.bold)),
            _buildRadio('\$50-\$75', '\$50-\$75'),
            _buildRadio('\$75-\$100', '\$75-\$100'),
            _buildRadio('\$100-\$150', '\$100-\$150'),
            SizedBox(height: 16),

            // 5. Special Status
            Text('5. Special Status:',
                style: TextStyle(fontWeight: FontWeight.bold)),
            _buildRadio(
                'Total Body Transformation Client (Fees waived/discounted)',
                'Total Body Transformation Client'),
            _buildRadio('Student (Discount available)', 'Student'),
            SizedBox(height: 16),

            // Notes
            Text('Notes:', style: TextStyle(fontWeight: FontWeight.bold)),
            TextField(
              controller: notesController,
              maxLines: 3,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Additional information...',
              ),
            ),
            SizedBox(height: 16),

            // Disclaimer
            Text(
              'If you are a Total Body Transformation Client or Student, special rates apply.\nComplimentary consultation available.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('CANCEL'),
        ),
        ElevatedButton(
          onPressed: _validateAndSubmit,
          child: Text('SEND REQUEST'),
        ),
      ],
    );
  }

  Widget _buildCheckbox(String title, String value) {
    return CheckboxListTile(
      title: Text(title),
      value: servicesNeeded.contains(value),
      onChanged: (checked) {
        setState(() {
          if (checked == true) {
            servicesNeeded.add(value);
          } else {
            servicesNeeded.remove(value);
          }
        });
      },
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: EdgeInsets.zero,
      dense: true,
    );
  }

  Widget _buildRadio(String title, String value) {
    return RadioListTile<String>(
      title: Text(title),
      value: value,
      groupValue: _getGroupValue(title),
      onChanged: (String? newValue) {
        setState(() {
          if (title.startsWith('1x') ||
              title.startsWith('2x') ||
              title.startsWith('3x+')) {
            sessionsPerWeek = newValue;
          } else if (title.startsWith('\$')) {
            budgetPerSession = newValue;
          } else {
            specialStatus = newValue;
          }
        });
      },
      contentPadding: EdgeInsets.zero,
      dense: true,
    );
  }

  String? _getGroupValue(String title) {
    if (title.startsWith('1x') ||
        title.startsWith('2x') ||
        title.startsWith('3x+')) {
      return sessionsPerWeek;
    } else if (title.startsWith('\$')) {
      return budgetPerSession;
    } else {
      return specialStatus;
    }
  }

  void _validateAndSubmit() async {
    if (servicesNeeded.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please select at least one service')),
      );
      return;
    }

    if (sessionsPerWeek == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please select sessions per week')),
      );
      return;
    }

    if (budgetPerSession == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please select budget per session')),
      );
      return;
    }

    // Get user data (you'll need to implement this)
    final userId = FirebaseAuth.instance.currentUser!.uid;
    final user =
        await FirebaseFirestore.instance.collection('users').doc(userId).get();

    final userName =
        '${user['firstName'] ?? ''} ${user['lastName'] ?? ''}'.trim();
    final email = user['email'] ?? '';

    final request = CoachRequest(
      id: '', // Will be generated by Firestore
      userId: user.id,
      coachId: widget.coachId,
      userName: userName,
      userEmail: email,
      shareProfileInfo: shareProfileInfo,
      servicesNeeded: servicesNeeded,
      sessionsPerWeek: sessionsPerWeek!,
      budgetPerSession: budgetPerSession!,
      specialStatus: specialStatus ?? '',
      notes: notesController.text,
      createdAt: DateTime.now(),
    );

    // Send request to Firestore
    _sendRequest(request);
  }

  void _sendRequest(CoachRequest request) async {
    try {
      // Show loading
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => Center(child: CircularProgressIndicator()),
      );

      // Add to Firestore
      final docRef = await FirebaseFirestore.instance
          .collection('coach_requests')
          .add(request.toMap());

      // Create notification for coach
      await FirebaseFirestore.instance.collection('notifications').add({
        'type': 'coach_request',
        'coachId': widget.coachId,
        'requestId': docRef.id,
        'userId': request.userId,
        'userName': request.userName,
        'message': 'New coaching request from ${request.userName}',
        'isRead': false,
        'createdAt': Timestamp.now(),
      });

      final notificationService = NotificationService();

      // After successfully assigning a task:
      await notificationService.sendTaskNotification(
        userId: widget.coachId, // The user receiving the task
        title: 'New Appointment Requested',
        body: 'New coaching request from ${request.userName}',
        taskId: docRef.id,
        senderId: FirebaseAuth.instance.currentUser!.uid,
        senderType: 'user', // or 'coach'
      );

      // Close dialogs
      Navigator.pop(context); // Loading dialog
      Navigator.pop(context); // Request dialog

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Request sent successfully!')),
      );
    } catch (e) {
      Navigator.pop(context); // Loading dialog
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to send request: ${e.toString()}')),
      );
    }
  }
}
