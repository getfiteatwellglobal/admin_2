import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:gitfit_admin/model/user_model.dart';
import 'package:gitfit_admin/notification/notification.dart';
import 'package:intl/intl.dart';
import 'package:flutter/foundation.dart';

class DashboardProvider with ChangeNotifier {
  bool isUserScreen = true;
  bool isRecipeScreen = false;
  bool isLoadingUsers = true;
  bool isEventScreen = false;
  bool isClassScreen = false;
  bool isTournamentScreen = false;
  bool isAnalyticsScreen = false;
  int selectScreenIndex = 0;
  String _searchQuery = '';
  final Map<String, String> _searchIndex = {};

  final List<Widget> screens;
  List<UserModel> users = [];
  List<UserModel> filteredUsers = [];
  UserModel? currentUser;
  List<String> universityList = [];
  Map<String, int> userStreaks = {};

  List<UserModel> assignees = [];

  DashboardProvider({required this.screens});

  void setUserScreen(bool value) {
    selectScreenIndex = 0;
    isUserScreen = value;
    isRecipeScreen = false;
    isClassScreen = false;
    isEventScreen = false;
    isTournamentScreen = false;
    isAnalyticsScreen = false;
    notifyListeners();
  }

  void setRecipeScreen(bool value) {
    selectScreenIndex = 1;
    isRecipeScreen = value;
    isUserScreen = false;
    isClassScreen = false;
    isEventScreen = false;
    isTournamentScreen = false;
    isAnalyticsScreen = false;
    notifyListeners();
  }

  void setClassScreen(bool value) {
    selectScreenIndex = 2;
    isClassScreen = value;
    isUserScreen = false;
    isRecipeScreen = false;
    isEventScreen = false;
    isTournamentScreen = false;
    isAnalyticsScreen = false;
    notifyListeners();
  }

  void setTournamentScreen(bool value) {
    selectScreenIndex = 3;
    isTournamentScreen = value;
    isUserScreen = false;
    isClassScreen = false;
    isRecipeScreen = false;
    isEventScreen = false;
    isAnalyticsScreen = false;
    notifyListeners();
  }

  void setAnalyticsScreen(bool value) {
    selectScreenIndex = 4;
    isAnalyticsScreen = value;
    isUserScreen = false;
    isClassScreen = false;
    isRecipeScreen = false;
    isEventScreen = false;
    isTournamentScreen = false;
    notifyListeners();
  }

  void _buildSearchIndex() {
    _searchIndex.clear();
    for (final u in users) {
      final name = '${u.firstName ?? ''} ${u.lastName ?? ''}';
      final email = u.email ?? '';
      final phone = u.phone ?? '';
      final searchable = '$name $email $phone'.trim().toLowerCase();
      _searchIndex[u.id] = searchable;
    }
  }

  void searchUsers(String query) {
    _searchQuery = (query ?? '').trim();
    _applyFiltersAndSearch();
  }

  void _buildSearchIndexIfNeeded() {
    if (_searchIndex.length != users.length) {
      _buildSearchIndex();
    }
  }

  void _updateSearchIndexForUser(UserModel u) {
    final name = '${u.firstName ?? ''} ${u.lastName ?? ''}';
    final email = u.email ?? '';
    final phone = u.phone ?? '';
    final searchable = '$name $email $phone'.trim().toLowerCase();
    _searchIndex[u.id] = searchable;
  }

  // ---------- Static option lists ----------
  List<String> occupationList = [
    'Airline',
    'Banker',
    'Community Organizer',
    'Cook',
    'Construction/engineering worker',
    'Dietitian / Nutritionist',
    'Elected Official',
    'FireFighter',
    'Government Official',
    'Healthcare Worker',
    'Human Resources',
    'Hospitality',
    'Nonprofit Leader',
    'Police Officer',
    'Post Office',
    'Professor / Educator',
    'Resident Building Manager',
    'Retail',
    'Retiree / Senior Citizen',
    'Student',
    'Self Employed',
    'Social Worker',
    'Stock Broker',
    'Teacher',
    'Transportation',
    'Veteran',
  ];

  List<String> ageGroupList = [
    'Child (0-12)',
    'Teen (13-17)',
    'Young Adult (18-24)',
    'Adult (25-34)',
    'Mid Age (35-44)',
    'Senior Adult (45-54)',
    'Older (55+)'
  ];

  List<String> dieatryList = [
    'High-Protein',
    'Diabetic-Friendly',
    'Vegan',
    'Vegetarian',
    'Keto',
    'Gluten-Free'
  ];

  List<String> cultureList = [
    "Asian or Asian British",
    "Black, Black British, Caribbean or African",
    "Hispanic",
    "White",
    "Mixed or multiple ethnic groups",
    "Other ethnic group",
  ];

  List<String> statusList = [
    "View Profile",
    "Send Follow-Up Email",
    "Schedule Zoom Invite",
    "Update Stage (Lead, Engaged, Billing)",
    "Add Note",
    "Mark as Billing Ready"
  ];

  List<String> engagementList = [
    "Rockstar",
    "Needs follow-up to next stage",
    "Not started",
    "Onboarding",
    "No engagement",
    "Completed"
  ];

  String? _activeSelectedLocation; // country
  List<String>? _activeSelectedRoles;
  List<String>? _activeSelectedStatuses;
  List<String>? _activeSelectedEngagements;
  List<String>? _activeSelectedOccupations;
  List<String>? _activeSelectedAgeGroups;
  List<String>? _activeSelectedDietaryPreferences;
  List<String>? _activeSelectedCultureFlags;
  List<String>? _activeSelectedUniversities;

  List<String>? _activeSelectedAssignees;

  int calculateAge(String? birthDate) {
    if (birthDate == null || birthDate.isEmpty) return -1;

    try {
      final parts = birthDate.split('-').map((s) => int.parse(s)).toList();
      if (parts.length < 3) return -1;

      final dob = DateTime(parts[0], parts[1], parts[2]);
      final today = DateTime.now();
      int age = today.year - dob.year;
      if (today.month < dob.month ||
          (today.month == dob.month && today.day < dob.day)) {
        age--;
      }
      return age;
    } catch (e) {
      return -1;
    }
  }

  String getAgeGroupFromBirthdate(String? birthdate) {
    final age = calculateAge(birthdate);
    if (age < 0) return 'Unknown';
    if (age <= 12) return 'Child (0-12)';
    if (age <= 17) return 'Teen (13-17)';
    if (age <= 24) return 'Young Adult (18-24)';
    if (age <= 34) return 'Adult (25-34)';
    if (age <= 44) return 'Mid Age (35-44)';
    if (age <= 54) return 'Senior Adult (45-54)';
    return 'Older (55+)';
  }

  Future<void> loadUniversitiesFromUsers() async {
    try {
      final snapshot = await FirebaseFirestore.instance.collection('users').get();

      final Set<String> universities = {};

      for (var doc in snapshot.docs) {
        final data = doc.data();
        final name = data['universityName'];
        if (name != null && name.toString().trim().isNotEmpty) {
          universities.add(name.toString().trim());
        }
      }

      universityList = universities.toList()..sort();
      notifyListeners();
    } catch (e) {
      debugPrint("Error loading universities from users: $e");
    }
  }

  bool _isBirthdayToday(dynamic birthdate) {
    if (birthdate == null) return false;

    DateTime? date;

    try {
      if (birthdate is DateTime) {
        date = birthdate;
      } else if (birthdate is String) {
        final str = birthdate.trim();

        try {
          date = DateTime.parse(str);
        } catch (_) {
          final formats = [
            'dd-MM-yyyy',
            'MM-dd-yyyy',
            'yyyy-MM-dd',
            'dd/MM/yyyy',
            'MM/dd/yyyy',
            'yyyy/MM/dd',
            'yyyy-MM-dd HH:mm:ss',
          ];

          for (final f in formats) {
            try {
              date = _tryParseWithFormat(str, f);
              if (date != null) break;
            } catch (_) {}
          }
        }
      }
    } catch (_) {
      return false;
    }

    if (date == null) return false;

    final now = DateTime.now();
    return (now.month == date.month && now.day == date.day);
  }

  DateTime? _tryParseWithFormat(String input, String format) {
    try {
      final parsed = DateFormat(format).parseStrict(input);
      return parsed;
    } catch (_) {
      return null;
    }
  }

  void filterUsers({
    String? selectedLocation,
    List<String>? selectedRoles,
    List<String>? selectedStatuses,
    List<String>? selectedEngagements,
    List<String>? selectedOccupations,
    List<String>? selectedAgeGroups,
    List<String>? selectedDietaryPreferences,
    List<String>? selectedCultureFlags,
    List<String>? selectedUniversities,
    List<String>? selectedAssignees, // <-- new
  }) {
    _activeSelectedLocation = selectedLocation;
    _activeSelectedRoles = selectedRoles;
    _activeSelectedStatuses = selectedStatuses;
    _activeSelectedEngagements = selectedEngagements;
    _activeSelectedOccupations = selectedOccupations;
    _activeSelectedAgeGroups = selectedAgeGroups;
    _activeSelectedDietaryPreferences = selectedDietaryPreferences;
    _activeSelectedCultureFlags = selectedCultureFlags;
    _activeSelectedUniversities = selectedUniversities;

    // new assigned filter
    _activeSelectedAssignees = selectedAssignees;

    filteredUsers = users.where((user) => _matchesFilter(user)).toList();

    filteredUsers.sort((a, b) {
      final aBirthday = _isBirthdayToday(a.birthdate);
      final bBirthday = _isBirthdayToday(b.birthdate);
      if (aBirthday == bBirthday) return 0;
      return aBirthday ? -1 : 1;
    });

    _applyFiltersAndSearch();
    notifyListeners();
  }

  void clearFilter() {
    _activeSelectedLocation = null;
    _activeSelectedRoles = null;
    _activeSelectedStatuses = null;
    _activeSelectedEngagements = null;
    _activeSelectedOccupations = null;
    _activeSelectedAgeGroups = null;
    _activeSelectedDietaryPreferences = null;
    _activeSelectedCultureFlags = null;
    _activeSelectedUniversities = null;
    _activeSelectedAssignees = null;

    filteredUsers = List<UserModel>.from(users);

    filteredUsers.sort((a, b) {
      final aBirthday = _isBirthdayToday(a.birthdate);
      final bBirthday = _isBirthdayToday(b.birthdate);
      if (aBirthday == bBirthday) return 0;
      return aBirthday ? -1 : 1;
    });
    _applyFiltersAndSearch();
    notifyListeners();
  }

  bool _matchesFilter(UserModel user) {
    final roleMatch = _activeSelectedRoles == null ||
        _activeSelectedRoles!.isEmpty ||
        _activeSelectedRoles!.contains(user.role);

    final assignedMatch = _activeSelectedAssignees == null ||
        _activeSelectedAssignees!.isEmpty ||
        (_activeSelectedAssignees!.contains('UNASSIGNED') && (user.assignTo == null || user.assignTo!.isEmpty)) ||
        (user.assignTo != null && _activeSelectedAssignees!.contains(user.assignTo));

    final locationMatch =
        (_activeSelectedLocation == null || _activeSelectedLocation!.isEmpty) ||
            (() {
              String userCountry = '';
              if ((user.city ?? '').contains(',')) {
                final parts = user.city!.split(',');
                userCountry = parts.last.trim();
              } else {
                userCountry = user.city ?? '';
              }
              return userCountry
                  .toLowerCase()
                  .contains(_activeSelectedLocation!.toLowerCase());
            }());

    String? statusNote;
    if (user.notes != null) {
      final addNotes = (user.notes!)
          .where((n) => n is Map && n.containsKey('action'))
          .cast<Map<String, dynamic>>()
          .toList();
      statusNote = addNotes.isNotEmpty ? addNotes.first['action'] : null;
    }
    final statusMatch = _activeSelectedStatuses == null ||
        _activeSelectedStatuses!.isEmpty ||
        (statusNote != null && _activeSelectedStatuses!.contains(statusNote));

    // Engagement
    String? engagementLabel;
    if (user.colorHistory != null) {
      final historyList = (user.colorHistory!)
          .where((c) => c is Map && c.containsKey('label'))
          .cast<Map<String, dynamic>>()
          .toList();
      engagementLabel =
      historyList.isNotEmpty ? historyList.first['label'] : null;
    }
    final engagementMatch = _activeSelectedEngagements == null ||
        _activeSelectedEngagements!.isEmpty ||
        (engagementLabel != null &&
            _activeSelectedEngagements!.contains(engagementLabel));

    // Occupation
    final occupationMatch = _activeSelectedOccupations == null ||
        _activeSelectedOccupations!.isEmpty ||
        (user.occupation != null &&
            _activeSelectedOccupations!.contains(user.occupation));

    // Age Group
    final userAgeGroup = getAgeGroupFromBirthdate(user.birthdate);
    final ageGroupMatch = _activeSelectedAgeGroups == null ||
        _activeSelectedAgeGroups!.isEmpty ||
        _activeSelectedAgeGroups!.contains(userAgeGroup);

    // Dietary
    final dietaryMatch = _activeSelectedDietaryPreferences == null ||
        _activeSelectedDietaryPreferences!.isEmpty ||
        (user.dietaryPreferences != null &&
            user.dietaryPreferences!
                .any((d) => _activeSelectedDietaryPreferences!.contains(d)));

    // Culture/Ethnicity
    final cultureMatch = _activeSelectedCultureFlags == null ||
        _activeSelectedCultureFlags!.isEmpty ||
        (user.ethnicity != null &&
            _activeSelectedCultureFlags!.contains(user.ethnicity));

    // University
    final universityMatch = _activeSelectedUniversities == null ||
        _activeSelectedUniversities!.isEmpty ||
        (user.universityName != null &&
            _activeSelectedUniversities!.contains(user.universityName));

    return roleMatch &&
        assignedMatch &&
        statusMatch &&
        engagementMatch &&
        locationMatch &&
        occupationMatch &&
        ageGroupMatch &&
        dietaryMatch &&
        cultureMatch &&
        universityMatch;
  }

  void onUserUpdated(UserModel updated) {
    final masterIndex = users.indexWhere((u) => u.id == updated.id);
    if (masterIndex >= 0) {
      users[masterIndex] = updated;
    } else {
      users.add(updated);
    }

    final hasActiveFilter = _activeSelectedLocation != null ||
        _activeSelectedRoles != null ||
        _activeSelectedStatuses != null ||
        _activeSelectedEngagements != null ||
        _activeSelectedOccupations != null ||
        _activeSelectedAgeGroups != null ||
        _activeSelectedDietaryPreferences != null ||
        _activeSelectedCultureFlags != null ||
        _activeSelectedUniversities != null ||
        _activeSelectedAssignees != null;

    if (!hasActiveFilter) {
      final fIdx = filteredUsers.indexWhere((u) => u.id == updated.id);
      if (fIdx >= 0) {
        filteredUsers[fIdx] = updated;
      } else {
        filteredUsers.add(updated);
      }

      filteredUsers.sort((a, b) {
        final aBirthday = _isBirthdayToday(a.birthdate);
        final bBirthday = _isBirthdayToday(b.birthdate);
        if (aBirthday == bBirthday) return 0;
        return aBirthday ? -1 : 1;
      });
      _updateSearchIndexForUser(updated);
      _applyFiltersAndSearch();
      notifyListeners();
      return;
    }

    final matches = _matchesFilter(updated);
    final fIndex = filteredUsers.indexWhere((u) => u.id == updated.id);

    if (matches) {
      if (fIndex >= 0) {
        filteredUsers[fIndex] = updated;
      } else {
        // add
        filteredUsers.add(updated);
      }
      filteredUsers.sort((a, b) {
        final aBirthday = _isBirthdayToday(a.birthdate);
        final bBirthday = _isBirthdayToday(b.birthdate);
        if (aBirthday == bBirthday) return 0;
        return aBirthday ? -1 : 1;
      });
    } else {
      if (fIndex >= 0) {
        // remove
        filteredUsers.removeAt(fIndex);
      }
      // else nothing to do
    }

    notifyListeners();
  }

  bool _listeningToRewards = false;

  void listenToRewards() {
    if (_listeningToRewards) return;
    _listeningToRewards = true;
    FirebaseFirestore.instance.collection('rewards').snapshots().listen(
          (querySnapshot) {
        final Map<String, int> streakMap = {};
        for (final doc in querySnapshot.docs) {
          final data = doc.data();
          final streakVal = data['streak'];
          final int streak = (streakVal is int)
              ? streakVal
              : int.tryParse(streakVal?.toString() ?? '') ?? 0;
          streakMap[doc.id] = streak;
        }
        userStreaks = streakMap;

        // re-sort users whenever streaks change
        _sortFilteredUsers();
        notifyListeners();
      },
      onError: (error) {
        debugPrint("Error listening to rewards: $error");
      },
    );
  }

  void _sortFilteredUsers() {
    filteredUsers.sort((a, b) {
      final aBirthday = _isBirthdayToday(a.birthdate);
      final bBirthday = _isBirthdayToday(b.birthdate);
      if (aBirthday && !bBirthday) return -1;
      if (bBirthday && !aBirthday) return 1;

      final aStreak = userStreaks[a.id] ?? 0;
      final bStreak = userStreaks[b.id] ?? 0;
      if (aStreak != bStreak) return bStreak.compareTo(aStreak);

      return (a.firstName + a.lastName)
          .toLowerCase()
          .compareTo((b.firstName + b.lastName).toLowerCase());
    });
  }

  void listenToUsers() {
    listenToRewards();
    FirebaseFirestore.instance.collection('users').snapshots().listen(
          (querySnapshot) {
        for (final change in querySnapshot.docChanges) {
          try {
            final doc = change.doc;
            final updatedUser = UserModel.fromFirestore(doc);

            if (change.type == DocumentChangeType.added) {
              users.add(updatedUser);
              if (_activeSelectedLocation == null &&
                  _activeSelectedRoles == null &&
                  _activeSelectedStatuses == null &&
                  _activeSelectedEngagements == null &&
                  _activeSelectedOccupations == null &&
                  _activeSelectedAgeGroups == null &&
                  _activeSelectedDietaryPreferences == null &&
                  _activeSelectedCultureFlags == null &&
                  _activeSelectedUniversities == null &&
                  _activeSelectedAssignees == null) {
                filteredUsers.add(updatedUser);
              } else {
                if (_matchesFilter(updatedUser)) {
                  filteredUsers.add(updatedUser);
                }
              }
            } else if (change.type == DocumentChangeType.modified) {
              onUserUpdated(updatedUser);
            } else if (change.type == DocumentChangeType.removed) {
              users.removeWhere((u) => u.id == doc.id);
              filteredUsers.removeWhere((u) => u.id == doc.id);
            }
          } catch (e, st) {
            debugPrint("Error processing user change: $e\n$st");
          }
        }

        _buildSearchIndex();

        _applyFiltersAndSearch();

        isLoadingUsers = false;
        notifyListeners();
      },
      onError: (error) {
        debugPrint("Error listening to users: $error");
      },
    );
  }

  void setSelectedUser(UserModel user) {
    currentUser = user;
    notifyListeners();
  }

  bool _fetchingAssignees = false;

  Future<void> fetchAssignees() async {
    if (_fetchingAssignees) return;
    _fetchingAssignees = true;
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('role', whereIn: ['Coach', 'Practitioner'])
          .get();

      final seen = <String>{};
      assignees = [];
      assignees = snapshot.docs
          .map((d) => UserModel.fromFirestore(d))
          .where((u) => seen.add(u.id))
          .toList();
      assignees.sort((a, b) =>
          (a.firstName + a.lastName).toLowerCase().compareTo((b.firstName + b.lastName).toLowerCase()));
      notifyListeners();
    } catch (e, st) {
      debugPrint('fetchAssignees error: $e\n$st');
      try {
        final coachSnap = await FirebaseFirestore.instance.collection('users').where('role', isEqualTo: 'Coach').get();
        final pracSnap = await FirebaseFirestore.instance.collection('users').where('role', isEqualTo: 'Practitioner').get();
        final combined = [
          ...coachSnap.docs.map((d) => UserModel.fromFirestore(d)),
          ...pracSnap.docs.map((d) => UserModel.fromFirestore(d)),
        ];
        final seen = <String>{};
        assignees = combined.where((u) => seen.add(u.id)).toList();
        assignees.sort((a, b) =>
            (a.firstName + a.lastName).toLowerCase().compareTo((b.firstName + b.lastName).toLowerCase()));
        notifyListeners();
      } catch (e2) {
        debugPrint('fetchAssignees fallback error: $e2');
      }
    } finally {
      _fetchingAssignees = false;
    }
  }

  Future<void> assignUserToAssignee(String userId, UserModel? assignee) async {
    try {
      final docRef = FirebaseFirestore.instance.collection('users').doc(userId);

      final idx = users.indexWhere((u) => u.id == userId);
      if (idx >= 0) {
        users[idx].assignTo = assignee?.id;
        users[idx].assignedName = assignee != null ? '${assignee.firstName} ${assignee.lastName}'.trim() : null;
        users[idx].assignedRole = assignee?.role;
        _updateSearchIndexForUser(users[idx]);
        _applyFiltersAndSearch();
        notifyListeners();
      }

      final updateData = <String, dynamic>{};
      if (assignee != null) {
        updateData['assignTo'] = assignee.id;
        updateData['assignedName'] = '${assignee.firstName} ${assignee.lastName}'.trim();
        updateData['assignedRole'] = assignee.role ?? 'Coach';
      } else {
        // unassign: remove fields
        updateData['assignTo'] = FieldValue.delete();
        updateData['assignedName'] = FieldValue.delete();
        updateData['assignedRole'] = FieldValue.delete();
      }

      await docRef.update(updateData);
    } catch (e, st) {
      debugPrint('assignUserToAssignee error: $e\n$st');
      // on error, re-sync by reloading that user doc
      try {
        final doc = await FirebaseFirestore.instance.collection('users').doc(userId).get();
        final updated = UserModel.fromFirestore(doc);
        onUserUpdated(updated);
      } catch (_) {}
      rethrow;
    }
  }

  void _applyFiltersAndSearch() {
    final q = _searchQuery;
    Iterable<UserModel> list = filteredUsers;

    if (filteredUsers.isEmpty && users.isNotEmpty) {
      list = users;
    }

    if (q.isNotEmpty) {
      final qq = q.toLowerCase();
      list = list.where((u) {
        final text = _searchIndex[u.id] ?? '';
        return text.contains(qq);
      }).toList();
    }

    filteredUsers = list.toList();
    notifyListeners();
  }
}
