import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';

class ExternalUserScreen extends StatefulWidget {
  final String role;
  final List<DocumentSnapshot>? initialSelection;

  const ExternalUserScreen(
      {super.key, required this.role, this.initialSelection});

  @override
  State<ExternalUserScreen> createState() => _ExternalUserScreenState();
}

class _ExternalUserScreenState extends State<ExternalUserScreen>  {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<DocumentSnapshot> _users = [];
  List<DocumentSnapshot> _selectedUsers = [];
  bool _isLoading = true;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadUsers();
    _selectedUsers = widget.initialSelection ?? [];
  }

  Future<void> _loadUsers() async {
    try {
      final querySnapshot = await _firestore
          .collection('users')
          .where('role', isEqualTo: widget.role)
          .get();

      setState(() {
        _users = querySnapshot.docs;
        _isLoading = false;
      });
    } catch (e) {
      print('Error while showing users ${e.toString()}');
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _toggleSelection(DocumentSnapshot user) {
    setState(() {
      if (_selectedUsers.contains(user)) {
        _selectedUsers.remove(user);
      } else {
        _selectedUsers.add(user);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
        Text('Select ${widget.role == 'Judge' ? 'Judges' : 'Contestants'}'),
        actions: [
          IconButton(
              onPressed: () {
                Navigator.pop(context, _selectedUsers);
              },
              icon: Icon(Icons.check))
        ],
      ),
      body: _isLoading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : ListView.builder(
        itemCount: _users.length,
        itemBuilder: (context, index) {
          final user = _users[index];
          final isSelected = _selectedUsers.contains(user);
          final name = user['firstName'] ?? "No name";
          if(name != null)
            return CheckboxListTile(
              title: Text(name),
              value: isSelected,
              onChanged: (_) => _toggleSelection(user),
            );
        },
      ),
    );
  }
}
