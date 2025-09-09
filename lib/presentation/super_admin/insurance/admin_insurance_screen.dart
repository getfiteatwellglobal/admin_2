import 'dart:typed_data';
import 'dart:html' as html;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:excel/excel.dart';
import 'package:flutter/material.dart';

import 'add_insurance_screen.dart';

class AdminInsuranceScreen extends StatefulWidget {
  const AdminInsuranceScreen({super.key});

  @override
  State<AdminInsuranceScreen> createState() => _AdminInsuranceScreenState();
}

class _AdminInsuranceScreenState extends State<AdminInsuranceScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<Map<String, dynamic>> insuranceList = [];

  @override
  void initState() {
    super.initState();
    _fetchInsuranceData();
  }

  Future<void> _fetchInsuranceData() async {
    final snapshot = await _firestore
        .collection('insurance_data')
        .orderBy('createdAt', descending: true)
        .get();
    setState(() {
      insuranceList =
          snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList();
    });
  }

  Future<void> _updateInsuranceDialog(Map<String, dynamic> data) async {
    final nameController = TextEditingController(text: data['Name']);
    final websiteController = TextEditingController(text: data['Website']);
    final phoneController = TextEditingController(text: data['Phone']);

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Insurance'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Name')),
            TextField(
                controller: websiteController,
                decoration: const InputDecoration(labelText: 'Website')),
            TextField(
                controller: phoneController,
                decoration: const InputDecoration(labelText: 'Phone')),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              await _firestore
                  .collection('insurance_data')
                  .doc(data['id'])
                  .update({
                'Name': nameController.text,
                'Website': websiteController.text,
                'Phone': phoneController.text,
              });
              Navigator.pop(context);
              _fetchInsuranceData();
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteInsurance(String id) async {
    await _firestore.collection('insurance_data').doc(id).delete();
    _fetchInsuranceData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Insurance Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddInsuranceScreen()),
            ).then((_) => _fetchInsuranceData()),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: insuranceList.isEmpty
              ? const Center(
                  child: Text('No data found'),
                )
              : DataTable(
                  columns: const [
                    DataColumn(label: Text('Name')),
                    DataColumn(label: Text('Website')),
                    DataColumn(label: Text('Phone')),
                    DataColumn(label: Text('Actions')),
                  ],
                  rows: insuranceList.map((item) {
                    return DataRow(cells: [
                      DataCell(Text(item['Name'] ?? '')),
                      DataCell(Text(item['Website'] ?? '')),
                      DataCell(Text(item['Phone'] ?? '')),
                      DataCell(Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () => _updateInsuranceDialog(item),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _deleteInsurance(item['id']),
                          ),
                        ],
                      )),
                    ]);
                  }).toList(),
                ),
        ),
      ),
    );
  }
}
