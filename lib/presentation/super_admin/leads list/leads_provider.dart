import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:gitfit_admin/model/user_model.dart';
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

  // sources state
  final Set<String> _sources = {};
  String selectedSource = ''; // '' => All

  // date range filter
  DateTime? selectedDateFrom;
  DateTime? selectedDateTo;

  // location filter (city or state, partial match)
  String selectedLocation = '';

  List<UserModel> _coaches = [];
  String selectedAssignId = '';
  String selectedCoachFilterId = '';

  LeadsProvider() {
    fetchAllUsersSnapshot();
    fetchCoachesList();
    refreshLeads();
  }

  List<String> get assignTo {
    return ['Assign to', ..._coaches.map((u) => '${u.firstName} ${u.lastName}'.trim().isEmpty ? u.email : '${u.firstName} ${u.lastName}')];
  }
  List<UserModel> get coaches => List.unmodifiable(_coaches);

  Future<void> fetchCoachesList() async {
    try {
      final snapshot = await _firestore.collection('users').where('role', isEqualTo: 'Coach').get();
      _coaches = snapshot.docs.map((doc) => UserModel.fromFirestore(doc)).toList();
      _coaches.sort((a, b) => (a.firstName + a.lastName).toLowerCase().compareTo((b.firstName + b.lastName).toLowerCase()));
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching coaches: $e');
    }
  }

  String getCoachNameById(String? userId) {
    if (userId == null || userId.isEmpty) return '';
    final found = _coaches.firstWhere((c) => c.id == userId, orElse: () => UserModel(
        id: userId, firstName: '', lastName: '', email: '', role: 'Coach'
    ));
    final name = '${found.firstName} ${found.lastName}'.trim();
    return name.isNotEmpty ? name : (found.email ?? '');
  }

  Future<void> bulkAssignLeads(List<String> leadIds, String coachUserId) async {
    if (leadIds.isEmpty || coachUserId.isEmpty) return;

    try {
      final coachName = getCoachNameById(coachUserId);
      // Firestore batch:
      final batch = _firestore.batch();
      final collectionRef = _firestore.collection(leadsCollection);

      // Chunking not strictly required unless >500 items are expected
      for (final id in leadIds) {
        final docRef = collectionRef.doc(id);
        batch.update(docRef, {
          'assignedTo': coachUserId,
          'assignedToName': coachName,
        });
      }

      await batch.commit();

      // Update local cache for immediate UI feedback
      for (var i = 0; i < _allLeads.length; i++) {
        if (leadIds.contains(_allLeads[i].id)) {
          _allLeads[i].assignedTo = coachUserId;
          _allLeads[i].assignedName = coachName; // ensure Lead model has assignedToName field (see note)
        }
      }

      _applySearch();
    } catch (e) {
      debugPrint('bulkAssignLeads error: $e');
      rethrow;
    }
  }

  // defensive helper
  String _asString(dynamic v) {
    if (v == null) return '';
    if (v is String) return v.trim();
    if (v is List && v.isNotEmpty) return v.first?.toString().trim() ?? '';
    return v.toString().trim();
  }

  // Sources getters & setter
  List<String> get sources {
    final list = _sources.toList()..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return ['All', ...list];
  }

  void setSource(String source) {
    selectedSource = (source == 'All') ? '' : source;
    _applySearch();
  }

  void setDateRange(DateTime? from, DateTime? to) {
    selectedDateFrom = from;
    selectedDateTo = to;
    _applySearch();
  }

  void clearDateRange() {
    selectedDateFrom = null;
    selectedDateTo = null;
    _applySearch();
  }

  void setLocation(String location) {
    selectedLocation = location.trim().toLowerCase();
    _applySearch();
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
    final q = searchQuery;
    Iterable<Lead> filtered = _allLeads;

    // apply source filter
    if (selectedSource.isNotEmpty) {
      filtered = filtered.where((l) => (l.source ?? '').toLowerCase() == selectedSource.toLowerCase());
    }

    // apply coach-assigned filter
    if (selectedCoachFilterId.isNotEmpty) {
      filtered = filtered.where((l) => (l.assignedTo ?? '') == selectedCoachFilterId);
    }

    // apply date range filter
    if (selectedDateFrom != null) {
      final from = DateTime(selectedDateFrom!.year, selectedDateFrom!.month, selectedDateFrom!.day);
      filtered = filtered.where((l) => l.createdAt.isAfter(from.subtract(const Duration(seconds: 1))));
    }
    if (selectedDateTo != null) {
      final to = DateTime(selectedDateTo!.year, selectedDateTo!.month, selectedDateTo!.day, 23, 59, 59);
      filtered = filtered.where((l) => l.createdAt.isBefore(to.add(const Duration(seconds: 1))));
    }

    // apply location filter (city or state)
    if (selectedLocation.isNotEmpty) {
      filtered = filtered.where((l) =>
        l.city.toLowerCase().contains(selectedLocation) ||
        l.state.toLowerCase().contains(selectedLocation));
    }

    // apply search query filter
    if (q.isNotEmpty) {
      filtered = filtered.where((l) {
        final qq = q.toLowerCase();
        return l.firstName.toLowerCase().contains(qq) ||
            l.lastName.toLowerCase().contains(qq) ||
            l.email.toLowerCase().contains(qq) ||
            l.phone.toLowerCase().contains(qq) ||
            l.city.toLowerCase().contains(qq) ||
            l.state.toLowerCase().contains(qq) ||
            (l.university ?? '').toLowerCase().contains(qq) ||
            (l.school ?? '').toLowerCase().contains(qq) ||
            (l.company ?? '').toLowerCase().contains(qq);
      });
    }

    leads = filtered.toList();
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

  void setCoachFilter(String coachUserId) {
    selectedCoachFilterId = (coachUserId == 'All' || coachUserId.isEmpty) ? '' : coachUserId;
    _applySearch();
  }

  void setSelectedAssignId(String id) {
    selectedAssignId = id;
    notifyListeners();
  }

  Future<void> refreshLeads() async {
    _allLeads.clear();
    leads.clear();
    _lastDoc = null;
    hasMore = true;
    _sources.clear();
    selectedSource = '';
    selectedDateFrom = null;
    selectedDateTo = null;
    selectedLocation = '';
    await fetchAllUsersSnapshot();
    await loadNextPage();
    await _syncLeadsWithUsers();
  }

  Future<Lead> addLead({
    required String firstName,
    String lastName = '',
    String email = '',
    String phone = '',
    String city = '',
    String state = '',
    String source = '',
    String campaign = '',
    String note = '',
    String university = '',
    String school = '',
    String company = '',
  }) async {
    try {
      await fetchAllUsersSnapshot();

      final existsByEmail = email.isNotEmpty && _userEmails.contains(email.toLowerCase());
      final existsByPhone = !existsByEmail && phone.isNotEmpty && _userPhones.contains(phone);
      final isUser = existsByEmail || existsByPhone;

      final docRef = _firestore.collection(leadsCollection).doc();

      final data = <String, dynamic>{
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'phone': phone,
        'city': city,
        'state': state,
        'createdAt': FieldValue.serverTimestamp(),
        'note': note,
        'isUser': isUser,
        'source': source.isEmpty ? null : source,
        'campaign': campaign.isEmpty ? null : campaign,
        if (university.isNotEmpty) 'university': university,
        if (school.isNotEmpty) 'school': school,
        if (company.isNotEmpty) 'company': company,
      };

      await docRef.set(data);

      final newLead = Lead(
        id: docRef.id,
        firstName: firstName,
        lastName: lastName,
        email: email,
        phone: phone,
        city: city,
        state: state,
        createdAt: DateTime.now(),
        isUser: isUser,
        note: note,
        source: source.isEmpty ? null : source,
        campaign: campaign.isEmpty ? null : campaign,
        university: university.isEmpty ? null : university,
        school: school.isEmpty ? null : school,
        company: company.isEmpty ? null : company,
      );

      // update local caches
      _allLeads.insert(0, newLead);
      if (newLead.source != null && newLead.source!.isNotEmpty) _sources.add(newLead.source!.trim());

      _applySearch(); // applies search & notifies listeners
      return newLead;
    } catch (e) {
      debugPrint('addLead error: $e');
      rethrow;
    }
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
            source: _asString(data['source']).isEmpty ? null : _asString(data['source']),
            campaign: _asString(data['campaign']).isEmpty ? null : _asString(data['campaign']),
            assignedName: _asString(data['assignedName']).isEmpty ? null : _asString(data['assignedName']),
            university: _asString(data['university']).isEmpty ? null : _asString(data['university']),
            school: _asString(data['school']).isEmpty ? null : _asString(data['school']),
            company: _asString(data['company']).isEmpty ? null : _asString(data['company']),
          );
          if (lead.source != null && lead.source!.isNotEmpty) _sources.add(lead.source!.trim());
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

  // ─── CSV helpers ────────────────────────────────────────────────────────

  List<String> _splitCsvLine(String line) {
    final result = <String>[];
    final buf = StringBuffer();
    bool inQuotes = false;
    for (int i = 0; i < line.length; i++) {
      final ch = line[i];
      if (ch == '"') {
        if (inQuotes && i + 1 < line.length && line[i + 1] == '"') {
          buf.write('"'); i++;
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

  List<List<String>> _parseToRows(List<int> bytes, String name) {
    final isCsv = name.toLowerCase().endsWith('.csv');
    if (isCsv) {
      final text = utf8.decode(bytes, allowMalformed: true);
      final lines = text.split(RegExp(r'\r\n|\r|\n'));
      return lines
          .where((l) => l.trim().isNotEmpty)
          .map(_splitCsvLine)
          .toList();
    } else {
      final excel = Excel.decodeBytes(bytes);
      final rows = <List<String>>[];
      for (final table in excel.tables.keys) {
        for (final row in excel.tables[table]!.rows) {
          rows.add(row.map((c) => _asString(c?.value)).toList());
        }
        break; // first sheet only
      }
      return rows;
    }
  }

  // ────────────────────────────────────────────────────────────────────────

  Future<void> uploadExcel(BuildContext context) async {
    try {
      isLoading = true;
      notifyListeners();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Starting upload...')));

      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'csv'],
      );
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

      final rows = _parseToRows(bytesList, picked.name);

      await fetchAllUsersSnapshot();

      final batch = _firestore.batch();
      final collectionRef = _firestore.collection(leadsCollection);
      final List<Lead> newlyAddedLeads = [];

      if (rows.isEmpty) {
        isLoading = false;
        notifyListeners();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No valid rows found in the file.')));
        return;
      }

      // Build header map from first row
      final headerRow = rows[0];
      final Map<String, int> headerIndex = {};
      for (int h = 0; h < headerRow.length; h++) {
        final hVal = headerRow[h].toLowerCase();
        if (hVal.isNotEmpty) headerIndex[hVal] = h;
      }

      String col(List<String> row, List<String> keys) {
        for (final k in keys) {
          final idx = headerIndex[k];
          if (idx != null && idx < row.length) {
            final v = row[idx].trim();
            if (v.isNotEmpty) return v;
          }
        }
        return '';
      }

      for (int i = 1; i < rows.length; i++) {
        final row = rows[i];

        final firstName = col(row, ['first name', 'firstname', 'first_name', 'name']);
        final lastName = col(row, ['last name', 'lastname', 'last_name']);
        final email = col(row, ['email', 'email address']).toLowerCase();
        final phone = col(row, ['phone', 'phone number', 'mobile', 'cell']);
        final city = col(row, ['city']);
        final state = col(row, ['state', 'province']);
        final source = col(row, ['source']);
        final campaign = col(row, ['campaign']);
        final note = col(row, ['note', 'notes']);
        final university = col(row, ['university', 'college']);
        final school = col(row, ['school']);
        final company = col(row, ['company', 'organization', 'employer']);

        if ([firstName, lastName, email, phone, city, state, source, campaign, university, school, company].every((s) => s.isEmpty)) continue;

        final existsByEmail = email.isNotEmpty && _userEmails.contains(email);
        final existsByPhone = !existsByEmail && phone.isNotEmpty && _userPhones.contains(phone);
        final exists = existsByEmail || existsByPhone;

        final docRef = collectionRef.doc();

        final data = <String, dynamic>{
          'firstName': firstName,
          'lastName': lastName,
          'email': email,
          'phone': phone,
          'city': city,
          'state': state,
          'createdAt': FieldValue.serverTimestamp(),
          'note': note,
          'isUser': exists,
          if (source.isNotEmpty) 'source': source,
          if (campaign.isNotEmpty) 'campaign': campaign,
          if (university.isNotEmpty) 'university': university,
          if (school.isNotEmpty) 'school': school,
          if (company.isNotEmpty) 'company': company,
        };

        batch.set(docRef, data);

        if (source.isNotEmpty) _sources.add(source.trim());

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
          note: note,
          source: source.isEmpty ? null : source,
          campaign: campaign.isEmpty ? null : campaign,
          university: university.isEmpty ? null : university,
          school: school.isEmpty ? null : school,
          company: company.isEmpty ? null : company,
        ));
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
