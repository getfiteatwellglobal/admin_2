import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:gitfit_admin/presentation/super_admin/leads%20list/leads_model.dart';

class LeadsProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String leadsCollection = 'leads';

  bool isLoading = false;
  String error = '';

  final List<Lead> _allLeads = [];
  List<Lead> leads = [];

  DocumentSnapshot? _lastDoc;
  bool hasMore = true;
  final int pageSize = 10000;

  Set<String> _userEmails = {};
  Set<String> _userPhones = {};

  String searchQuery = '';

  LeadsProvider() {
    fetchAllUsersSnapshot();
    refreshLeads();
  }

  // defensive helper
  String _asString(dynamic v) {
    if (v == null) return '';
    if (v is String) return v.trim();
    if (v is List && v.isNotEmpty) return v.first?.toString().trim() ?? '';
    return v.toString().trim();
  }

  Future<void> fetchAllUsersSnapshot() async {
    try {
      final snapshot = await _firestore.collection('users').get();
      final emails = <String>{};
      final phones = <String>{};
      for (final d in snapshot.docs) {
        final data = d.data();
        final e = _asString(data['email']).toLowerCase();
        final p = _asString(data['phone']);
        if (e.isNotEmpty) emails.add(e);
        if (p.isNotEmpty) phones.add(p);
      }
      _userEmails = emails;
      _userPhones = phones;
    } catch (e) {
      debugPrint('Error fetching users: $e');
    }
  }

  void setSearchQuery(String q) {
    searchQuery = q.toLowerCase();
    _applySearch();
  }

  void _applySearch() {
    if (searchQuery.isEmpty) {
      leads = List.from(_allLeads);
    } else {
      final q = searchQuery;
      leads = _allLeads.where((l) {
        return l.firstName.toLowerCase().contains(q) ||
            l.lastName.toLowerCase().contains(q) ||
            l.email.toLowerCase().contains(q) ||
            l.phone.toLowerCase().contains(q) ||
            l.city.toLowerCase().contains(q);
      }).toList();
    }
    notifyListeners();
  }

  DateTime _parseCreatedAt(dynamic v) {
    if (v == null) return DateTime.now();
    if (v is Timestamp) return v.toDate();
    if (v is DateTime) return v;
    try {
      return DateTime.parse(v.toString());
    } catch (_) {
      return DateTime.now();
    }
  }

  Future<void> refreshLeads() async {
    _allLeads.clear();
    leads.clear();
    _lastDoc = null;
    hasMore = true;

    await fetchAllUsersSnapshot();
    await loadNextPage();
    await _syncLeadsWithUsers();
  }

  Future<void> loadNextPage() async {
    if (!hasMore) return;
    isLoading = true;
    notifyListeners();

    try {
      Query q = _firestore.collection(leadsCollection).orderBy('createdAt', descending: true).limit(pageSize);
      if (_lastDoc != null) q = q.startAfterDocument(_lastDoc!);
      final snapshot = await q.get();

      if (snapshot.docs.isEmpty) {
        hasMore = false;
      } else {
        _lastDoc = snapshot.docs.last;
        final newLeads = <Lead>[];
        for (final d in snapshot.docs) {
          final data = d.data() as Map<String, dynamic>? ?? {};
          final lead = Lead(
            id: d.id,
            firstName: _asString(data['firstName']),
            lastName: _asString(data['lastName']),
            email: _asString(data['email']).toLowerCase(),
            phone: _asString(data['phone']),
            city: _asString(data['city']),
            state: _asString(data['state']),
            createdAt: _parseCreatedAt(data['createdAt']),
            isUser: data['isUser'] == true,
            assignedTo: _asString(data['assignedTo']),
            note: _asString(data['note']),
          );
          newLeads.add(lead);
        }
        _allLeads.addAll(newLeads);
      }

      _applySearch();
    } catch (e) {
      error = e.toString();
      debugPrint('Load page error: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _syncLeadsWithUsers() async {
    if (_allLeads.isEmpty) return;
    try {
      await fetchAllUsersSnapshot();

      final batch = _firestore.batch();
      bool needsCommit = false;

      for (var lead in _allLeads) {
        final existsByEmail = lead.email.isNotEmpty && _userEmails.contains(lead.email.toLowerCase());
        final existsByPhone = !existsByEmail && lead.phone.isNotEmpty && _userPhones.contains(lead.phone);
        final isActuallyUser = existsByEmail || existsByPhone;

        if (lead.isUser != isActuallyUser) {
          final docRef = _firestore.collection(leadsCollection).doc(lead.id);
          batch.update(docRef, {'isUser': isActuallyUser});
          lead.isUser = isActuallyUser;
          needsCommit = true;
        }
      }

      if (needsCommit) await batch.commit();
      _applySearch();
    } catch (e) {
      debugPrint('Error syncing leads with users: $e');
    }
  }

  Future<void> deleteLead(String id) async {
    try {
      await _firestore.collection(leadsCollection).doc(id).delete();
      _allLeads.removeWhere((l) => l.id == id);
      _applySearch();
    } catch (e) {
      debugPrint('Delete lead error: $e');
      error = e.toString();
      notifyListeners();
    }
  }

  Future<void> deleteLeadsBulk(List<String> ids) async {
    final batch = _firestore.batch();
    for (var id in ids) {
      batch.delete(_firestore.collection(leadsCollection).doc(id));
    }
    await batch.commit();
    _allLeads.removeWhere((l) => ids.contains(l.id));
    _applySearch();
  }

  Future<void> updateLeadNote(String leadId, String note) async {
    try {
      await _firestore.collection(leadsCollection).doc(leadId).update({'note': note});
      final idx = _allLeads.indexWhere((l) => l.id == leadId);
      if (idx >= 0) {
        _allLeads[idx].note = note;
        _applySearch();
      }
    } catch (e) {
      debugPrint('Error updating note: $e');
    }
  }

  Future<void> uploadExcel(BuildContext context) async {
    try {
      isLoading = true;
      notifyListeners();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Starting Excel upload...')));

      final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['xlsx']);
      if (result == null) {
        isLoading = false;
        notifyListeners();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Upload cancelled.')));
        return;
      }

      final picked = result.files.first;

      List<int>? bytesList;
      if (picked.bytes != null) {
        bytesList = picked.bytes;
      } else if (picked.path != null && picked.path!.isNotEmpty) {
        final f = File(picked.path!);
        if (await f.exists()) bytesList = await f.readAsBytes();
      }

      if (bytesList == null) {
        isLoading = false;
        notifyListeners();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not read picked file.')));
        return;
      }

      final excel = Excel.decodeBytes(bytesList);

      await fetchAllUsersSnapshot();

      final batch = _firestore.batch();
      final collectionRef = _firestore.collection(leadsCollection);
      final List<Lead> newlyAddedLeads = [];

      for (final table in excel.tables.keys) {
        final rows = excel.tables[table]!.rows;

        for (int i = 1; i < rows.length; i++) {
          final row = rows[i];

          final firstName = row.length > 0 ? _asString(row[0]?.value) : '';
          final lastName = row.length > 1 ? _asString(row[1]?.value) : '';
          final email = row.length > 2 ? _asString(row[2]?.value).toLowerCase() : '';
          final phone = row.length > 3 ? _asString(row[3]?.value) : '';
          final birthday = row.length > 4 ? _asString(row[4]?.value) : '';
          final city = row.length > 5 ? _asString(row[5]?.value) : '';
          final state = row.length > 6 ? _asString(row[6]?.value) : '';

          if ([firstName, lastName, email, phone, city, state].every((s) => s.isEmpty)) continue;

          final existsByEmail = email.isNotEmpty && _userEmails.contains(email);
          final existsByPhone = !existsByEmail && phone.isNotEmpty && _userPhones.contains(phone);
          final exists = existsByEmail || existsByPhone;

          final docRef = collectionRef.doc();

          final data = <String, dynamic>{
            'firstName': firstName,
            'lastName': lastName,
            'email': email,
            'phone': phone,
            'birthday': birthday,
            'city': city,
            'state': state,
            'createdAt': FieldValue.serverTimestamp(),
            'note': '', // store as string
            'isUser': exists,
          };

          batch.set(docRef, data);

          newlyAddedLeads.add(Lead(
            id: docRef.id,
            firstName: firstName,
            lastName: lastName,
            email: email,
            phone: phone,
            city: city,
            state: state,
            createdAt: DateTime.now(),
            isUser: exists,
            note: '',
          ));
        }
      }

      if (newlyAddedLeads.isEmpty) {
        isLoading = false;
        notifyListeners();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No valid rows found in the sheet.')));
        return;
      }

      await batch.commit();

      _allLeads.insertAll(0, newlyAddedLeads);
      _applySearch();

      await fetchAllUsersSnapshot();

      isLoading = false;
      notifyListeners();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Uploaded ${newlyAddedLeads.length} rows.')));
    } catch (e, st) {
      debugPrint('uploadExcel error: $e\n$st');
      isLoading = false;
      error = e.toString();
      notifyListeners();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Upload failed: $e')));
    }
  }

  Future<void> markLeadAsUser(String leadId, bool isUser) async {
    try {
      await _firestore.collection(leadsCollection).doc(leadId).update({'isUser': isUser});
      final idx = _allLeads.indexWhere((l) => l.id == leadId);
      if (idx >= 0) {
        _allLeads[idx].isUser = isUser;
        _applySearch();
      }
    } catch (e) {
      debugPrint('Error marking lead: $e');
    }
  }
}
