import 'dart:html' as html;
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:excel/excel.dart' hide Border, BorderStyle;

class UploadGroupData extends StatefulWidget {
  const UploadGroupData({super.key});

  @override
  State<UploadGroupData> createState() => _UploadGroupDataState();
}

class _UploadGroupDataState extends State<UploadGroupData> {
  bool isUploading = false;
  String? fileName;
  Uint8List? fileBytes;
  int? previewRowCount;
  int uploadedCount = 0;
  String uploadStatus = '';
  double uploadProgress = 0;

  // The exact columns we expect / support
  static const List<String> _templateHeaders = [
    'First Name',
    'Last Name',
    'Phone',
    'Email',
    'City',
    'State',
    'University',
    'School',
    'Company',
    'Source',
    'Notes',
  ];

  // ─── helpers ──────────────────────────────────────────────────────────────

  String _asStr(dynamic v) {
    if (v == null) return '';
    if (v is String) return v.trim();
    if (v is List && v.isNotEmpty) return v.first?.toString().trim() ?? '';
    return v.toString().trim();
  }

  // ─── template download ────────────────────────────────────────────────────

  void _downloadTemplate() {
    final csv = _templateHeaders.join(',') + '\n';
    final bytes = utf8.encode(csv);
    final blob = html.Blob([bytes], 'text/csv');
    final url = html.Url.createObjectUrlFromBlob(blob);
    (html.AnchorElement(href: url)
      ..setAttribute('download', 'leads_upload_template.csv')
      ..click());
    html.Url.revokeObjectUrl(url);
  }

  // ─── file picker ──────────────────────────────────────────────────────────

  void _pickFile() {
    final input = html.FileUploadInputElement()
      ..accept = '.xlsx,.xls,.csv';
    input.click();

    input.onChange.listen((e) {
      final file = input.files?.first;
      if (file == null) return;
      final reader = html.FileReader();
      reader.onLoadEnd.listen((_) {
        setState(() {
          fileName = file.name;
          fileBytes = reader.result as Uint8List;
          uploadStatus = '';
          uploadProgress = 0;
          uploadedCount = 0;
          _countPreviewRows();
        });
      });
      reader.readAsArrayBuffer(file);
    });
  }

  // ─── CSV helpers ──────────────────────────────────────────────────────────

  /// Splits a single CSV line respecting quoted fields.
  List<String> _splitCsvLine(String line) {
    final result = <String>[];
    final buf = StringBuffer();
    bool inQuotes = false;
    for (int i = 0; i < line.length; i++) {
      final ch = line[i];
      if (ch == '"') {
        if (inQuotes && i + 1 < line.length && line[i + 1] == '"') {
          buf.write('"'); i++; // escaped quote
        } else {
          inQuotes = !inQuotes;
        }
      } else if (ch == ',' && !inQuotes) {
        result.add(buf.toString().trim());
        buf.clear();
      } else {
        buf.write(ch);
      }
    }
    result.add(buf.toString().trim());
    return result;
  }

  /// Returns rows (list of string cells) parsed from either .xlsx or .csv bytes.
  List<List<String>> _parseToRows(Uint8List bytes, String name) {
    final isCsv = name.toLowerCase().endsWith('.csv');
    if (isCsv) {
      final text = utf8.decode(bytes, allowMalformed: true);
      final lines = text.split(RegExp(r'\r\n|\r|\n'));
      return lines
          .where((l) => l.trim().isNotEmpty)
          .map(_splitCsvLine)
          .toList();
    } else {
      final ex = Excel.decodeBytes(bytes);
      final rows = <List<String>>[];
      for (final table in ex.tables.keys) {
        for (final row in ex.tables[table]!.rows) {
          rows.add(row.map((c) => _asStr(c?.value)).toList());
        }
        break; // first sheet only
      }
      return rows;
    }
  }

  void _countPreviewRows() {
    if (fileBytes == null || fileName == null) return;
    try {
      final rows = _parseToRows(fileBytes!, fileName!);
      setState(() => previewRowCount = rows.length > 1 ? rows.length - 1 : 0);
    } catch (_) {
      setState(() => previewRowCount = null);
    }
  }

  // ─── upload ───────────────────────────────────────────────────────────────

  Future<void> _upload() async {
    if (fileBytes == null) return;

    setState(() {
      isUploading = true;
      uploadStatus = 'Parsing file…';
      uploadProgress = 0.05;
    });

    try {
      final rows = _parseToRows(fileBytes!, fileName!);

      // Pre-fetch existing user emails & phones for isUser detection
      final usersSnap = await FirebaseFirestore.instance.collection('users').get();
      final emails = <String>{};
      final phones = <String>{};
      for (final d in usersSnap.docs) {
        final data = d.data();
        final e = _asStr(data['email']).toLowerCase();
        final p = _asStr(data['phone']);
        if (e.isNotEmpty) emails.add(e);
        if (p.isNotEmpty) phones.add(p);
      }

      setState(() {
        uploadStatus = 'Uploading rows…';
        uploadProgress = 0.2;
      });

      final db = FirebaseFirestore.instance;
      final coll = db.collection('leads');
      final batch = db.batch();
      int added = 0;

      if (rows.isEmpty) {
        setState(() {
          isUploading = false;
          uploadStatus = 'No valid rows found in the file.';
          uploadProgress = 0;
        });
        return;
      }

      // Build column index from header row (case-insensitive)
      final headerRow = rows[0];
      final Map<String, int> idx = {};
      for (int h = 0; h < headerRow.length; h++) {
        final k = headerRow[h].toLowerCase();
        if (k.isNotEmpty) idx[k] = h;
      }

      String col(List<String> row, List<String> keys) {
        for (final k in keys) {
          final i = idx[k];
          if (i != null && i < row.length) {
            final v = row[i].trim();
            if (v.isNotEmpty) return v;
          }
        }
        return '';
      }

      for (int i = 1; i < rows.length; i++) {
        final row = rows[i];
        final firstName = col(row, ['first name', 'firstname', 'first_name', 'name']);
        final lastName  = col(row, ['last name',  'lastname',  'last_name']);
        final phone     = col(row, ['phone', 'phone number', 'mobile', 'cell']);
        final email     = col(row, ['email', 'email address']).toLowerCase();
        final city      = col(row, ['city']);
        final state     = col(row, ['state', 'province']);
        final university= col(row, ['university', 'college']);
        final school    = col(row, ['school']);
        final company   = col(row, ['company', 'organization', 'employer']);
        final source    = col(row, ['source']);
        final note      = col(row, ['notes', 'note']);

        // skip fully empty rows
        if ([firstName, lastName, phone, email, city, state,
             university, school, company, source].every((s) => s.isEmpty)) continue;

        final isUser = (email.isNotEmpty && emails.contains(email)) ||
            (phone.isNotEmpty && phones.contains(phone));

        final docRef = coll.doc();
        batch.set(docRef, {
          'firstName':  firstName,
          'lastName':   lastName,
          'phone':      phone,
          'email':      email,
          'city':       city,
          'state':      state,
          if (university.isNotEmpty) 'university': university,
          if (school.isNotEmpty)     'school':     school,
          if (company.isNotEmpty)    'company':    company,
          if (source.isNotEmpty)     'source':     source,
          'note':       note,
          'isUser':     isUser,
          'createdAt':  FieldValue.serverTimestamp(),
        });
        added++;
      }

      if (added == 0) {
        setState(() {
          isUploading = false;
          uploadStatus = 'No valid rows found in the file.';
          uploadProgress = 0;
        });
        return;
      }

      setState(() {
        uploadStatus = 'Saving $added rows to Firestore…';
        uploadProgress = 0.75;
      });

      await batch.commit();

      setState(() {
        isUploading = false;
        uploadedCount = added;
        uploadStatus = 'Successfully uploaded $added lead(s)!';
        uploadProgress = 1.0;
      });
    } catch (e) {
      setState(() {
        isUploading = false;
        uploadStatus = 'Upload failed: $e';
        uploadProgress = 0;
      });
    }
  }

  // ─── build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final success = uploadProgress == 1.0 && !isUploading;
    final hasError = uploadStatus.startsWith('Upload failed') ||
        uploadStatus.startsWith('No valid');

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        title: const Text('Upload Leads Data'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── header card ─────────────────────────────────────────────
                _SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.upload_file, color: Colors.white, size: 22),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text('Bulk Upload Leads', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                              SizedBox(height: 2),
                              Text('Upload an Excel (.xlsx) or CSV (.csv) file to add multiple leads at once.', style: TextStyle(color: Colors.black54, fontSize: 13)),
                            ],
                          ),
                        ),
                      ]),
                      const SizedBox(height: 20),
                      const Divider(),
                      const SizedBox(height: 14),
                      const Text('Expected columns', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _templateHeaders.map((h) => _ColumnChip(label: h)).toList(),
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: _downloadTemplate,
                        icon: const Icon(Icons.download, size: 18),
                        label: const Text('Download Template (.csv)'),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.black),
                          foregroundColor: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // ── file picker card ─────────────────────────────────────────
                _SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Select File', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      GestureDetector(
                        onTap: isUploading ? null : _pickFile,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 32),
                          decoration: BoxDecoration(
                            color: fileName != null ? Colors.green.shade50 : Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: fileName != null ? Colors.green.shade300 : Colors.grey.shade300,
                              width: 2,
                              style: BorderStyle.solid,
                            ),
                          ),
                          child: Column(children: [
                            Icon(
                              fileName != null ? Icons.check_circle_outline : Icons.cloud_upload_outlined,
                              size: 44,
                              color: fileName != null ? Colors.green : Colors.grey,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              fileName != null ? fileName! : 'Click to choose an Excel (.xlsx) file',
                              style: TextStyle(
                                fontWeight: fileName != null ? FontWeight.w600 : FontWeight.normal,
                                color: fileName != null ? Colors.green.shade700 : Colors.grey.shade600,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            if (previewRowCount != null && fileName != null) ...[
                              const SizedBox(height: 6),
                              Text(
                                '$previewRowCount data rows detected',
                                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                              ),
                            ],
                          ]),
                        ),
                      ),
                      if (fileName != null) ...[
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: isUploading ? null : () => setState(() {
                              fileName = null;
                              fileBytes = null;
                              previewRowCount = null;
                              uploadStatus = '';
                              uploadProgress = 0;
                              uploadedCount = 0;
                            }),
                            icon: const Icon(Icons.close, size: 16),
                            label: const Text('Remove file'),
                            style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // ── status / progress ────────────────────────────────────────
                if (uploadStatus.isNotEmpty)
                  _SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Icon(
                            success ? Icons.check_circle : (hasError ? Icons.error_outline : Icons.info_outline),
                            color: success ? Colors.green : (hasError ? Colors.redAccent : Colors.blue),
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(child: Text(uploadStatus, style: TextStyle(
                            color: success ? Colors.green.shade700 : (hasError ? Colors.red.shade700 : Colors.black87),
                            fontWeight: FontWeight.w500,
                          ))),
                        ]),
                        if (isUploading) ...[
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: uploadProgress,
                              backgroundColor: Colors.grey.shade200,
                              color: Colors.black,
                              minHeight: 6,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                if (uploadStatus.isNotEmpty) const SizedBox(height: 20),

                // ── upload button ────────────────────────────────────────────
                SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: (fileBytes == null || isUploading) ? null : _upload,
                    icon: isUploading
                        ? const SizedBox(
                            width: 18, height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2.5, valueColor: AlwaysStoppedAnimation(Colors.white)),
                          )
                        : const Icon(Icons.upload, color: Colors.white),
                    label: Text(
                      isUploading ? 'Uploading…' : 'Upload to Leads',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.grey.shade300,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── helper widgets ─────────────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: child,
    );
  }
}

class _ColumnChip extends StatelessWidget {
  const _ColumnChip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
    );
  }
}



