import 'package:fast_contacts/fast_contacts.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

class InvitesContactTile extends StatelessWidget {
   InvitesContactTile({super.key});
List<Contact> _contaxts=[];
Future<void> getContactFreinds()  async {
  PermissionStatus permissionStatus = await Permission.contacts.request();
  if (permissionStatus.isGranted) {
    // Iterable<Contact> contact = await Contact.getContacts();
   final contacts = await FastContacts.getAllContacts();
    _contaxts = contacts.toList();
  }
  else {
    print("Permission Denied");
  }
}
  @override
  Widget build(BuildContext context) {
    return const ListTile();
  }
}
