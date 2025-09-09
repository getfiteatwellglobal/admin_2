import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AdminGroupsMembersViewScreen extends StatefulWidget {
  final String groupId;
  final String groupImage;
  const AdminGroupsMembersViewScreen({super.key, required this.groupId, required this.groupImage});

  @override
  State<AdminGroupsMembersViewScreen> createState() => _AdminGroupsMembersViewScreenState();
}

class _AdminGroupsMembersViewScreenState extends State<AdminGroupsMembersViewScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Row(
          children: [
            widget.groupImage.isNotEmpty
                ? CircleAvatar(
              backgroundImage: NetworkImage(widget.groupImage),
            )
                : const CircleAvatar(
              child: Icon(Icons.group),
            ),
            const SizedBox(width: 12),
            const Text('Group Members'),
          ],
        ),
        backgroundColor: Colors.white,
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(80),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                prefixIcon: const Icon(Icons.search, color: Colors.black54),
                hintText: 'Search members...',
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('groups')
            .doc(widget.groupId)
            .collection('joinedUsers')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No members found'));
          }

          final members = snapshot.data!.docs.where((doc) {
            final user = doc.data() as Map<String, dynamic>;
            final userName = user['userName']?.toString().toLowerCase() ?? '';
            return userName.contains(_searchQuery);
          }).toList();

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: members.length,
            itemBuilder: (context, index) {
              final member = members[index].data() as Map<String, dynamic>;
              final isAdmin = member['isAdmin'] ?? false;

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: BorderSide(
                      color: Colors.grey.shade200,
                      width: 1,
                    ),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.grey[200],
                      child: Text(
                        member['userName']?.isNotEmpty ?? false
                            ? member['userName'][0].toUpperCase()
                            : '?',
                        style: const TextStyle(color: Colors.black87),
                      ),
                    ),
                    title: Text(
                      member['userName'] ?? 'Unknown User',
                      style: const TextStyle(fontSize: 16),
                    ),
                    subtitle: Text(
                      member['email'] ?? member['userId'] ?? '',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    trailing: isAdmin
                        ? const Chip(
                      label: Text('Admin'),
                      backgroundColor: Colors.amber,
                      labelStyle: TextStyle(color: Colors.black87),
                    )
                        : null,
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
