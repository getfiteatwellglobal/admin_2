import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fast_contacts/fast_contacts.dart';
import 'package:share_plus/share_plus.dart';
import 'package:permission_handler/permission_handler.dart';

import '../judge/fitness/host/createfiness.dart';
import 'assign_task_screen.dart';
import 'coach_task_review_screen.dart';


class MyClientsScreen extends StatefulWidget {
  final String referralCode;
  const MyClientsScreen({super.key, required this.referralCode});

  @override
  State<MyClientsScreen> createState() => _MyClientsScreenState();
}

class _MyClientsScreenState extends State<MyClientsScreen> {

  Future<int?> fetchHealthScore(String userId) async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('usercoins')
          .doc(userId)
          .get();

      if (snapshot.exists) {
        final data = snapshot.data();
        return data?['coins'] ?? 0;
      }
    } catch (e) {
      debugPrint('Error fetching health score: $e');
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Clients'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add),
            onPressed: _showContactList,
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('coach_requests')
            .where('coachId', isEqualTo: FirebaseAuth.instance.currentUser!.uid)
            .where('status', isEqualTo: 'accepted')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final clients = snapshot.data!.docs;

          if (clients.isEmpty) {
            return const Center(
              child: Text('No clients yet. Add clients using the + button.'),
            );
          }

          return ListView.builder(
            itemCount: clients.length,
            itemBuilder: (context, index) {
              final client = clients[index];
              final data = client.data() as Map<String, dynamic>;

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: FutureBuilder<int?>(
                  future: fetchHealthScore(data['userId']),
                  builder: (context, snapshot) {
                    final healthScoreText = snapshot.connectionState == ConnectionState.waiting
                        ? 'Loading health score...'
                        : 'Health Score: ${snapshot.data ?? 'N/A'}';

                    return ListTile(
                      leading: CircleAvatar(
                        child: Text(data['userName'][0]),
                      ),
                      title: Text(data['userName']),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(data['userEmail']),
                          const SizedBox(height: 4),
                          Text(
                            healthScoreText,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.assignment),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => CoachTaskReviewScreen(
                                    clientId: data['userId'],
                                    clientName: data['userName'],
                                  ),
                                ),
                              );
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.add),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => AssignTaskScreen(
                                    clientId: data['userId'],
                                    clientName: data['userName'],
                                  ),
                                ),
                              );
                            },
                          ),
                          TextButton(
                          child: const Text("Create Challenge"),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => CreateFitnessChallenge(participantsId: data['userId'],),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
              );

            },
          );
        },
      ),
    );
  }

  Future<void> _showContactList() async {
    try {
      // Check and request contacts permission
      final status = await Permission.contacts.request();

      if (status.isDenied || status.isPermanentlyDenied) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Contacts permission required')),
        );
        return;
      }

      // Get contacts if permission granted
      if (status.isGranted) {
        final contacts = await FastContacts.getAllContacts();

        if (!mounted) return;

        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          builder: (context) {
            return Column(
              children: [
                AppBar(
                  title: const Text('Select Contact'),
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.search),
                      onPressed: () => _searchContacts(contacts),
                    ),
                  ],
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: contacts.length,
                    itemBuilder: (context, index) {
                      final contact = contacts[index];
                      final displayName = contact.displayName.isEmpty
                          ? 'No name'
                          : contact.displayName;
                      final firstLetter =
                          displayName.isNotEmpty ? displayName[0] : '?';
                      final phoneNumber = contact.phones.isNotEmpty
                          ? contact.phones.first.number
                          : 'No phone';

                      return ListTile(
                        leading: CircleAvatar(
                          child: Text(firstLetter),
                        ),
                        title: Text(displayName),
                        subtitle: Text(phoneNumber),
                        onTap: () => _shareInvite(contact),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error accessing contacts: ${e.toString()}')),
      );
    }
  }

  void _shareInvite(Contact contact) {
    final message = "Hi ${contact.displayName},\n\n"
        "I'd love to coach you! Download the app and connect with me:\n\n"
        "App Link: https://yourapp.com/download\n\n"
        "Looking forward to working with you!";

    Share.share(message, subject: 'Coaching Invitation');
    Navigator.pop(context); // Close the contacts sheet
  }

  void _searchContacts(List<Contact> contacts) {
    showSearch(
      context: context,
      delegate: _ContactSearchDelegate(contacts),
    );
  }
}

class _ContactSearchDelegate extends SearchDelegate {
  final List<Contact> contacts;

  _ContactSearchDelegate(this.contacts);

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () => query = '',
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, null),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildContactList();
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return _buildContactList();
  }

  Widget _buildContactList() {
    final results = contacts
        .where((contact) =>
            contact.displayName.toLowerCase().contains(query.toLowerCase()) ||
            contact.phones.any((phone) => phone.number.contains(query)))
        .toList();

    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final contact = results[index];
        return ListTile(
          title: Text(contact.displayName),
          subtitle: Text(
              contact.phones.isNotEmpty ? contact.phones.first.number : ''),
          onTap: () {
            close(context, contact);
            _shareInvite(contact, context);
          },
        );
      },
    );
  }

  void _shareInvite(Contact contact, BuildContext context) {
    final message = "Hi ${contact.displayName},\n\n"
        "I'd love to coach you! Download the app and connect with me:\n\n"
        "App Link: https://yourapp.com/download\n\n"
        "Looking forward to working with you!";

    Share.share(message, subject: 'Coaching Invitation');
    Navigator.pop(context); // Close the contacts sheet
  }
}
