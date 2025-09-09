import 'package:fast_contacts/fast_contacts.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

class Selectcontactscreen extends StatefulWidget {
  @override
  _SelectcontactscreenState createState() => _SelectcontactscreenState();
}

class _SelectcontactscreenState extends State<Selectcontactscreen> {
  List<Contact> contacts = [];
  List<Contact> filteredContacts = [];
  Set<Contact> selectedContacts = {}; // Store selected contacts
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _requestContactsPermission();
  }

  Future<void> _requestContactsPermission() async {
    if (await Permission.contacts.request().isGranted) {
      _fetchContacts();
    } else {
      setState(() => isLoading = false);
    }
  }

  Future<void> _fetchContacts() async {
    List<Contact> fetchedContacts = await FastContacts.getAllContacts();
    setState(() {
      contacts = fetchedContacts;
      filteredContacts = fetchedContacts;
      isLoading = false;
    });
  }

  void _filterContacts(String query) {
    setState(() {
      filteredContacts = contacts
          .where((contact) =>
              contact.displayName.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  void _toggleSelection(Contact contact) {
    setState(() {
      if (selectedContacts.contains(contact)) {
        selectedContacts.remove(contact);
      } else {
        selectedContacts.add(contact);
      }
    });
  }

  void _finishSelection() {
    Navigator.pop(context, selectedContacts.toList());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Select  contacts",
            style: TextStyle(fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.check),
            onPressed: _finishSelection, // Finish selection
          ),
        ],
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : contacts.isEmpty
              ? Center(child: Text("No contacts found"))
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: "Search contacts...",
                          prefixIcon: Icon(Icons.search),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        onChanged: _filterContacts,
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: filteredContacts.length,
                        itemBuilder: (context, index) {
                          Contact contact = filteredContacts[index];
                          bool isSelected = selectedContacts.contains(contact);
                          return ListTile(
                            leading:
                                CircleAvatar(child: Icon(Icons.call)),
                            title: Text(contact.displayName),
                            trailing: Checkbox(
                              value: isSelected,
                              onChanged: (_) => _toggleSelection(contact),
                            ),
                            onTap: () => _toggleSelection(contact),
                          );
                        },
                      ),
                    ),
                  ],
                ),
    );
  }
}
