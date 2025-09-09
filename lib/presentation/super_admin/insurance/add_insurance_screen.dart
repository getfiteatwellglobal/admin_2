import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:excel/excel.dart';

class AddInsuranceScreen extends StatefulWidget {
  const AddInsuranceScreen({super.key});

  @override
  State<AddInsuranceScreen> createState() => _AddInsuranceScreenState();
}

class _AddInsuranceScreenState extends State<AddInsuranceScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _websiteController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> _addInsuranceManually() async {
    if (_nameController.text.isEmpty ||
        _websiteController.text.isEmpty ||
        _phoneController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    await _firestore.collection('insurance_data').add({
      'Name': _nameController.text,
      'Website': _websiteController.text,
      'Phone': _phoneController.text,
      'createdAt': FieldValue.serverTimestamp(),
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Insurance added successfully')),
    );

    _nameController.clear();
    _websiteController.clear();
    _phoneController.clear();
  }

  Future<void> _pickExcelFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx'],
    );

    if (result != null) {
      final fileBytes = result.files.first.bytes;
      if (fileBytes != null) {
        final excel = Excel.decodeBytes(fileBytes);
        final sheet = excel.tables[excel.tables.keys.first];
        final rows = sheet?.rows ?? [];

        for (var row in rows.skip(1)) {
          final name = row[0]?.value.toString() ?? '';
          final website = row[1]?.value.toString() ?? '';
          final phone = row[2]?.value.toString() ?? '';

          if (name.isNotEmpty && website.isNotEmpty && phone.isNotEmpty) {
            await _firestore.collection('insurance_data').add({
              'Name': name,
              'Website': website,
              'Phone': phone,
              'createdAt': FieldValue.serverTimestamp(),
            });
          }
        }

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Excel data uploaded successfully')),
        );

        Navigator.pop(context); // Go back after upload
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Insurance')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              const Text(
                'Add Manually',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _websiteController,
                decoration: const InputDecoration(labelText: 'Website', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _phoneController,
                decoration: const InputDecoration(labelText: 'Phone', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('Add Insurance'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white
                ),
                onPressed: _addInsuranceManually,
              ),
              const Divider(height: 40),
              const Text(
                'Or Upload Excel File',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                icon: const Icon(Icons.upload_file),
                label: const Text('Upload Excel'),
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white
                ),
                onPressed: _pickExcelFile,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
