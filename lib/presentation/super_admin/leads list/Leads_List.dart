import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:excel/excel.dart';

class LeadsList extends StatefulWidget {
  const LeadsList({super.key});

  @override
  State<LeadsList> createState() => _LeadsListState();
}

class _LeadsListState extends State<LeadsList> {
  List<Map<String, dynamic>> allLeads = [];
  List<Map<String, dynamic>> filteredLeads = [];
  TextEditingController searchController = TextEditingController();
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchLeads();
  }

  Future<void> fetchLeads() async {
    final snapshot =
    await FirebaseFirestore.instance.collection('leads_data').get();

    List<Map<String, dynamic>> leads = [];

    for (final doc in snapshot.docs) {
      final data = doc.data();
      final email = (data['email'] ?? '').toString().trim();

      bool isUser = false;
      if (email.isNotEmpty) {
        final userQuery = await FirebaseFirestore.instance
            .collection('users')
            .where('email', isEqualTo: email)
            .limit(1)
            .get();
        isUser = userQuery.docs.isNotEmpty;
      }

      leads.add({
        'id': doc.id,
        'name': data['name'] ?? '',
        'email': email,
        'phone': data['phone'] ?? '',
        'notes': data['note'] ?? [],
        'isUser': isUser,
      });
    }

    setState(() {
      allLeads = leads;
      filteredLeads = List.from(allLeads);
      isLoading = false;
    });
  }

  void applySearchFilter(String query) {
    setState(() {
      filteredLeads = allLeads.where((lead) {
        final nameMatch =
        lead['name'].toLowerCase().contains(query.toLowerCase());
        final emailMatch =
        lead['email'].toLowerCase().contains(query.toLowerCase());
        return nameMatch || emailMatch;
      }).toList();
    });
  }

  Future<void> uploadExcel() async {
    final result = await FilePicker.platform
        .pickFiles(type: FileType.custom, allowedExtensions: ['xlsx']);
    if (result != null) {
      final bytes = result.files.first.bytes!;
      final excel = Excel.decodeBytes(bytes);
      for (final table in excel.tables.keys) {
        final rows = excel.tables[table]!.rows;
        for (int i = 1; i < rows.length; i++) {
          final row = rows[i];
          final lead = {
            'name': row[0]?.value.toString() ?? '',
            'email': row[1]?.value.toString() ?? '',
            'phone': row[2]?.value.toString() ?? '',
            'note': [], // stored in Firestore as "note"
          };
          await FirebaseFirestore.instance.collection('leads_data').add(lead);
        }
      }
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Excel data uploaded successfully')));
      fetchLeads();
    }
  }

  Future<void> confirmDelete(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Lead'),
        content: const Text('Are you sure you want to delete this lead?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await FirebaseFirestore.instance
          .collection('leads_data')
          .doc(id)
          .delete();
      fetchLeads();
    }
  }

  void showEditDialog(Map<String, dynamic> lead) {
    final nameController = TextEditingController(text: lead['name']);
    final emailController = TextEditingController(text: lead['email']);
    final phoneController = TextEditingController(text: lead['phone']);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Lead'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Name')),
              TextField(
                  controller: emailController,
                  decoration: const InputDecoration(labelText: 'Email')),
              TextField(
                  controller: phoneController,
                  decoration: const InputDecoration(labelText: 'Phone')),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              await FirebaseFirestore.instance
                  .collection('leads_data')
                  .doc(lead['id'])
                  .update({
                'name': nameController.text,
                'email': emailController.text,
                'phone': phoneController.text,
              });
              Navigator.pop(context);
              fetchLeads();
              ScaffoldMessenger.of(context)
                  .showSnackBar(const SnackBar(content: Text('Lead updated')));
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void showNotesDialog(Map<String, dynamic> lead) {
    final noteController = TextEditingController();
    final List<dynamic> notes = lead['notes'] ?? []; // fixed key

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Notes'),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (notes.isNotEmpty)
                ...notes.map((n) {
                  final dt = DateTime.tryParse(n['timestamp'] ?? '')?.toLocal();
                  return ListTile(
                    title: Text(n['text']),
                    subtitle: dt != null ? Text(dt.toString()) : null,
                  );
                }).toList()
              else
                const Text('No notes yet.'),
              const Divider(),
              TextField(
                controller: noteController,
                decoration: const InputDecoration(labelText: 'Add a new note'),
                maxLines: 3,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close')),
          ElevatedButton(
            onPressed: () async {
              final newNote = {
                'text': noteController.text,
                'timestamp': DateTime.now().toUtc().toIso8601String(),
              };
              final updatedNotes = [...notes, newNote];
              await FirebaseFirestore.instance
                  .collection('leads_data')
                  .doc(lead['id'])
                  .update({'note': updatedNotes}); // still saved as "note"
              Navigator.pop(context);
              fetchLeads();
              ScaffoldMessenger.of(context)
                  .showSnackBar(const SnackBar(content: Text('Note added')));
            },
            child: const Text('Add Note'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const headerStyle = TextStyle(
      fontWeight: FontWeight.w600,
      color: Colors.white,
      fontSize: 12,
    );

    const cellStyle = TextStyle(
      color: Colors.black,
      fontSize: 13,
    );

    Widget headerCell(String label) {
      return Expanded(
        child: Text(label.toUpperCase(),
            style: headerStyle,
            textAlign: TextAlign.left,
            overflow: TextOverflow.ellipsis),
      );
    }

    Widget bodyCell(Widget child) {
      return Expanded(
        child: DefaultTextStyle.merge(
          style: cellStyle,
          child: Align(
            alignment: Alignment.centerLeft,
            child: child,
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Leads Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.upload_file, color: Colors.green, size: 28),
            onPressed: uploadExcel,
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: searchController,
              decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                  hintText: 'Search by name or email'),
              onChanged: applySearchFilter,
            ),
            const SizedBox(height: 16),

            // Leads Table (no horizontal scroll)
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator(color: Colors.black,),)
                  : filteredLeads.isEmpty
                  ? const Center(child: Text('No leads found.'))
                  : Column(
                children: [
                  // HEADER
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(5),
                      color: Colors.black
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    child: Row(
                      children: [
                        headerCell('Name'),
                        headerCell('Email'),
                        headerCell('Phone'),
                        headerCell('Is User'),
                        headerCell('Notes'),
                        headerCell('Actions'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),

                  // BODY
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        // border: Border.all(color: Colors.black12),
                      ),
                      child: ListView.separated(
                        itemCount: filteredLeads.length,
                        separatorBuilder: (_, __) =>
                        const Divider(height: 1, color: Colors.black12),
                        itemBuilder: (context, index) {
                          final lead = filteredLeads[index];
                          final rowBg = index.isEven
                              ? Colors.white
                              : const Color(0xFFF7F7F7);

                          return Container(
                            color: rowBg,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            child: Row(
                              children: [
                                bodyCell(Text(lead['name'])),
                                bodyCell(Text(lead['email'])),
                                bodyCell(Text(lead['phone'])),
                                bodyCell(Text(lead['isUser'] ? 'Yes' : 'No')),
                                bodyCell(
                                  TextButton.icon(
                                    icon: const Icon(Icons.notes),
                                    label: const Text('View'),
                                    onPressed: () =>
                                        showNotesDialog(lead),
                                  ),
                                ),
                                bodyCell(Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit,
                                          color: Colors.blue),
                                      onPressed: () =>
                                          showEditDialog(lead),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete,
                                          color: Colors.red),
                                      onPressed: () =>
                                          confirmDelete(lead['id']),
                                    ),
                                  ],
                                )),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

}

class LeadDataSource extends DataTableSource {
  final List<Map<String, dynamic>> leads;
  final Function(Map<String, dynamic>) onEdit;
  final Function(Map<String, dynamic>) onViewNotes;
  final Function(String) onDelete;

  LeadDataSource(this.leads, this.onEdit, this.onViewNotes, this.onDelete);

  @override
  DataRow? getRow(int index) {
    final lead = leads[index];
    return DataRow(cells: [
      DataCell(Text(lead['name'])),
      DataCell(Text(lead['email'])),
      DataCell(Text(lead['phone'])),
      DataCell(Text(lead['isUser'] ? 'Yes' : 'No')),
      DataCell(TextButton.icon(
        icon: const Icon(Icons.notes),
        label: const Text('View'),
        onPressed: () => onViewNotes(lead),
      )),
      DataCell(Row(
        children: [
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.blue),
            onPressed: () => onEdit(lead),
            tooltip: 'Edit Lead',
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () => onDelete(lead['id']),
            tooltip: 'Delete Lead',
          ),
        ],
      )),
    ]);
  }

  @override
  bool get isRowCountApproximate => false;

  @override
  int get rowCount => leads.length;

  @override
  int get selectedRowCount => 0;
}
