import 'dart:html' as html;
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:excel/excel.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UploadGroupData extends StatefulWidget {
  const UploadGroupData({super.key});

  @override
  State<UploadGroupData> createState() => _UploadGroupDataState();
}

class _UploadGroupDataState extends State<UploadGroupData> {
  String? selectedCategory;
  bool isUploading = false;
  String? fileName;
  Uint8List? fileBytes;
  List<String> categories = [];
  final TextEditingController newCategoryController = TextEditingController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  @override
  void dispose() {
    newCategoryController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    try {
      final snapshot = await _firestore.collection('categories').get();
      if (snapshot.docs.isEmpty) {
        // Add default categories if none exist
        await _addDefaultCategories();
        _loadCategories(); // Reload after adding defaults
        return;
      }

      setState(() {
        categories = snapshot.docs.map((doc) => doc.id).toList();
      });
    } catch (e) {
      debugPrint('Error loading categories: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading categories: ${e.toString()}')),
      );
    }
  }

  Future<void> _addDefaultCategories() async {
    final defaultCategories = [
      'Colleges',
      'Companies',
      'Parks',
      'City Councils',
      'Health Clubs',
      'Apartments'
    ];

    final batch = _firestore.batch();

    for (final category in defaultCategories) {
      final docRef = _firestore.collection('categories').doc(category);
      batch.set(docRef, {'createdAt': FieldValue.serverTimestamp()});
    }

    await batch.commit();
  }

  void _addNewCategory() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Category'),
        content: TextField(
          controller: newCategoryController,
          decoration: const InputDecoration(
            labelText: 'Category Name',
            hintText: 'Enter new category name',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              if (newCategoryController.text.trim().isNotEmpty) {
                final newCategory = newCategoryController.text.trim();
                if (!categories.contains(newCategory)) {
                  try {
                    // Add to Firestore
                    await _firestore.collection('categories').doc(newCategory).set({
                      'createdAt': FieldValue.serverTimestamp(),
                      'categoryName': newCategory,
                    });

                    // Update local state
                    setState(() {
                      categories.add(newCategory);
                      selectedCategory = newCategory;
                    });

                    newCategoryController.clear();
                    Navigator.pop(context);
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error adding category: ${e.toString()}')),
                    );
                  }
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Category already exists')),
                  );
                }
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _downloadExcelTemplate() {
    // Create CSV content
    final headers = ['Name','Email', 'Address', 'Latitude', 'Longitude'];
    if (selectedCategory == 'Colleges') {
      headers.addAll(['Department', 'Student Count']);
    } else if (selectedCategory == 'Companies') {
      headers.addAll(['Industry', 'Employee Count']);
    } else if (selectedCategory == 'Health Clubs') {
      headers.addAll(['Membership Type', 'Facilities']);
    }
    final csvContent = headers.join(',') + '\n';
    // Convert to bytes
    final bytes = utf8.encode(csvContent);
    final blob = html.Blob([bytes], 'text/csv');
    final url = html.Url.createObjectUrlFromBlob(blob);

    // Create download link
    final anchor = html.AnchorElement(href: url)
      ..setAttribute('download', '${selectedCategory}_template.csv')
      ..click();

    // Clean up
    html.Url.revokeObjectUrl(url);
  }

  void pickExcelFileWeb() {
    html.FileUploadInputElement uploadInput = html.FileUploadInputElement();
    uploadInput.accept = '.xlsx,.xls,.csv';
    uploadInput.click();

    uploadInput.onChange.listen((e) {
      final file = uploadInput.files?.first;
      final reader = html.FileReader();

      reader.onLoadEnd.listen((e) {
        setState(() {
          fileName = file?.name;
          fileBytes = reader.result as Uint8List;
        });
      });

      if (file != null) {
        reader.readAsArrayBuffer(file);
      }
    });
  }

  Future<int> parseAndSaveExcel() async {

    final excel = Excel.decodeBytes(fileBytes!);
    final batch = FirebaseFirestore.instance.batch();
    int rowCount = 0;

    for (var table in excel.tables.keys) {
      final sheet = excel.tables[table];
      if (sheet == null || sheet.rows.isEmpty) continue;

      // Get headers from first row
      final headers = sheet.rows[0].map((cell) => cell?.value.toString() ?? '').toList();

      for (int i = 1; i < sheet.rows.length; i++) {
        final row = sheet.rows[i];
        if (row.isEmpty || row.every((cell) => cell?.value == null)) continue;

        final rowData = <String, dynamic>{
          'category': selectedCategory,
          'uploadedAt': FieldValue.serverTimestamp(),
        };

        // Map each cell to its header
        for (int j = 0; j < headers.length; j++) {
          if (j < row.length && row[j]?.value != null) {
            rowData[headers[j]] = row[j]!.value.toString();
          }
        }

        final docRef = FirebaseFirestore.instance
            .collection('excel_data')
            .doc('${selectedCategory}_${DateTime.now().millisecondsSinceEpoch}_$i');

        batch.set(docRef, rowData);
        rowCount++;
      }
    }

    await batch.commit();
    return rowCount;
  }

  Future<void> uploadToFirebase() async {
    if (fileBytes == null || selectedCategory == null) return;

    setState(() {
      isUploading = true;
    });

    try {
      // 1. Upload original file to Storage
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('excel_uploads/$selectedCategory/${DateTime.now().millisecondsSinceEpoch}_$fileName');

      await storageRef.putData(
        fileBytes!,
        SettableMetadata(contentType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'),
      );

      // 2. Parse and save data to Firestore
      final rowCount = await parseAndSaveExcel();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Successfully uploaded $rowCount records')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    } finally {
      setState(() {
        isUploading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Upload Data'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _addNewCategory,
            tooltip: 'Add Category',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: selectedCategory,
                    decoration: const InputDecoration(
                      labelText: 'Select Category',
                      border: OutlineInputBorder(),
                    ),
                    items: categories
                        .map((category) => DropdownMenuItem<String>(
                      value: category,
                      child: Text(category),
                    ))
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedCategory = value;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 20),
                if (selectedCategory != null) ...[
                  ElevatedButton.icon(
                    onPressed: _downloadExcelTemplate,
                    icon: const Icon(Icons.download),
                    label:const Text('Download Template'),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 20),

            Center(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Upload Excel File',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        selectedCategory == null
                            ? 'Please select a category first'
                            : 'Upload an Excel file with your $selectedCategory data.',
                      ),
                      const SizedBox(height: 20),
                      if (fileName != null) ...[
                        Row(
                          children: [
                            Text('Selected file: $fileName'),
                            IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                setState(() {
                                  fileName = null;
                                  fileBytes = null;
                                });
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                      ],
                      Row(
                        children: [
                          ElevatedButton.icon(
                            onPressed: selectedCategory == null ? null : pickExcelFileWeb,
                            icon: const Icon(Icons.attach_file),
                            label: const Text('Select Excel File'),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton.icon(
                            onPressed: fileBytes == null || isUploading ? null : uploadToFirebase,
                            icon: const Icon(Icons.upload),
                            label: Text(isUploading ? 'Uploading...' : 'Upload to Firebase'),
                          ),
                        ],
                      ),
                      if (isUploading) ...[
                        const SizedBox(height: 10),
                        const LinearProgressIndicator(),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
