import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:gitfit_admin/presentation/super_admin/groups/group_detail_screen.dart';

class AdminGroupsHomeScreen extends StatefulWidget {
  const AdminGroupsHomeScreen({super.key});

  @override
  State<AdminGroupsHomeScreen> createState() => _AdminGroupsHomeScreenState();
}

class _AdminGroupsHomeScreenState extends State<AdminGroupsHomeScreen> {

  Future<String> getAddressFromCoordinates(double lat, double lng) async {
    final apiKey = 'AIzaSyDW5iaBxFFZRwpY5vkM1zEELD_ZhV85uc0'; // Replace with your real API key
    final url = Uri.parse(
      'https://maps.googleapis.com/maps/api/geocode/json?latlng=$lat,$lng&key=$apiKey',
    );

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'OK') {
          final results = data['results'];
          if (results.isNotEmpty) {
            return results[0]['formatted_address'];
          } else {
            return 'No address found';
          }
        } else {
          return 'Geocoding failed: ${data['status']}';
        }
      } else {
        return 'HTTP error: ${response.statusCode}';
      }
    } catch (e) {
      return 'Error: $e';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("All Groups")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('groups').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No groups found.'));
          }

          final groups = snapshot.data!.docs;

          return ListView.builder(
            itemCount: groups.length,
            itemBuilder: (context, index) {
              final doc = groups[index];
              final data = doc.data() as Map<String, dynamic>;

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => GroupDetailScreen(
                          groupId: data['id'] ?? '',
                          groupName: data['groupName'] ?? 'Unknown Group',
                          groupImage: data['groupImage'],
                        ),
                      ),
                    );
                  },
                  title: Text(data['groupName'] ?? 'Unnamed Group'),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(data['description'] ?? 'No description'),
                      const SizedBox(height: 4),
                      FutureBuilder<String>(
                        future: getAddressFromCoordinates(
                          double.tryParse(data['latitude'].toString()) ?? 0.0,
                          double.tryParse(data['longitude'].toString()) ?? 0.0,
                        ),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return const Text('Fetching location...');
                          } else if (snapshot.hasError || snapshot.data == null) {
                            return const Text('Location unavailable');
                          } else {
                            return Text(snapshot.data!);
                          }
                        },
                      ),
                    ],
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    tooltip: 'Delete Group',
                    onPressed: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Confirm Deletion'),
                          content: const Text('Are you sure you want to delete this group?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text('Cancel'),
                            ),
                            ElevatedButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.black,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Delete'),
                            ),
                          ],
                        ),
                      );

                      if (confirm == true) {
                        await FirebaseFirestore.instance.collection('groups').doc(doc.id).delete();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Group deleted')),
                        );
                      }
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
