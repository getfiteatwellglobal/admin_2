import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gitfit_admin/model/user_model.dart';
import 'package:gitfit_admin/notification/notification.dart';
import 'package:gitfit_admin/presentation/super_admin/dashboard/dashboard_provider.dart';
import 'package:gitfit_admin/presentation/super_admin/users/users_details_screen.dart';
import 'package:gitfit_admin/widget/countries.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart'; // Add shimmer package for loading animation

class UsersScreen extends StatelessWidget {
  UsersScreen({super.key});
  final List<String> allRoles = [
    "User",
    "Host",
    "Judge",
    "Coach",
    "Instructor",
    "Practitioner"
  ];

  @override
  Widget build(BuildContext context) {
    final dashboardProvider = Provider.of<DashboardProvider>(context);
    double width = MediaQuery.sizeOf(context).width;
    double height = MediaQuery.sizeOf(context).height;

    return Scaffold(
      body: dashboardProvider.isLoadingUsers
          ? _buildLoadingState()
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(
                    height: 10,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(left: 0.01 * width),
                        child: const Text(
                          "Users",
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w500),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(right: 0.01 * width),
                        child: Row(
                          children: [
                            IconButton(
                                onPressed: () {
                                  _showAnnouncementDialog(context);
                                },
                                tooltip: 'Make Announcement',
                                icon: const Icon(
                                  Icons.campaign_outlined,
                                  color: Colors.black,
                                )),
                            filterPopup(context, dashboardProvider),
                            TextButton(
                                onPressed: () {
                                  dashboardProvider.clearFilter();
                                },
                                child: const Text(
                                  "Remove Filter",
                                  style: TextStyle(color: Colors.red),
                                ))
                          ],
                        ),
                      ),
                    ],
                  ),
                  _buildUserList(dashboardProvider, context),
                ],
              ),
            ),
    );
  }

  Future<void> _showAnnouncementDialog(BuildContext context) async {
    final titleCtl = TextEditingController(text: 'Announcement');
    final bodyCtl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final presets = ['Maintenance at 2 AM', 'New feature released', 'Weekly reminder'];
    bool isSending = false;
    bool sendToTopic = true;

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx, setState) {
          return Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Row(children: [
                    const Icon(Icons.campaign, size: 22),
                    const SizedBox(width: 10),
                    const Expanded(child: Text('Send announcement', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
                    IconButton(icon: const Icon(Icons.close), onPressed: isSending ? null : () => Navigator.of(ctx).pop(false)),
                  ]),
                  const SizedBox(height: 8),

                  Form(
                    key: formKey,
                    child: Column(children: [
                      TextFormField(
                        controller: titleCtl,
                        maxLength: 80,
                        decoration: InputDecoration(labelText: 'Title', border: OutlineInputBorder(borderRadius: BorderRadius.circular(8))),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: bodyCtl,
                        maxLength: 600,
                        maxLines: 4,
                        decoration: InputDecoration(labelText: 'Message', border: OutlineInputBorder(borderRadius: BorderRadius.circular(8))),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                    ]),
                  ),

                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Wrap(
                      spacing: 8,
                      children: presets.map((p) => ActionChip(
                        label: Text(p, maxLines: 1, overflow: TextOverflow.ellipsis),
                        onPressed: isSending ? null : () => setState(() => bodyCtl.text = p),
                      )).toList(),
                    ),
                  ),

                  const SizedBox(height: 8),
                  // simple preview
                  Card(color: Colors.grey[50], shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Row(children: [
                        Container(width: 44, height: 44, decoration: BoxDecoration(color: Colors.blue[50], borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.campaign, color: Colors.blue)),
                        const SizedBox(width: 10),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(titleCtl.text.trim().isEmpty ? 'Announcement' : titleCtl.text.trim(), style: const TextStyle(fontWeight: FontWeight.w600)),
                          const SizedBox(height: 6),
                          Text(bodyCtl.text.trim().isEmpty ? 'Message preview...' : bodyCtl.text.trim(), maxLines: 3, overflow: TextOverflow.ellipsis),
                        ])),
                      ]),
                    ),
                  ),

                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(child: TextButton(onPressed: isSending ? null : () => Navigator.of(ctx).pop(false), child: const Text('Cancel'))),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: isSending ? null : () async {
                        if (formKey.currentState?.validate() != true) return;
                        setState(() => isSending = true);
                        try {
                          // adapt signature if yours is different; pass mode if needed
                          await sendAnnouncementToAllUsers(titleCtl.text.trim(), bodyCtl.text.trim());
                          setState(() => isSending = false);
                          Navigator.of(ctx).pop(true);
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Announcement queued.')));
                        } catch (e) {
                          setState(() => isSending = false);
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e')));
                        }
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        child: isSending ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Send'),
                      ),
                    ),
                  ]),
                ]),
              ),
            ),
          );
        });
      },
    );
  }

  Future<void> sendAnnouncementToAllUsers(String title, String message) async {
    final usersSnap =
    await FirebaseFirestore.instance.collection('users').get();

    for (final doc in usersSnap.docs) {
      final token = doc.data()['fcmtoken'];
      if (token == null) continue;

      await NotificationService().sendTaskNotification(
        userId: doc.id,
        title: title,
        body: message,
        taskId: '',
        senderId: FirebaseAuth.instance.currentUser!.uid,
        senderType: 'admin',
      );
    }
  }

  IconButton filterPopup(BuildContext context, DashboardProvider dashboardProvider) {
    final occupationOptions = <String>[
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

    final ageGroupOptions = <String>[
      'Child (0-12)',
      'Teen (13-17)',
      'Young Adult (18-24)',
      'Adult (25-34)',
      'Mid Age (35-44)',
      'Senior Adult (45-54)',
      'Older (55+)'
    ];

    final dietaryOptions = <String>[
      'High-Protein',
      'Diabetic-Friendly',
      'Vegan',
      'Vegetarian',
      'Keto',
      'Gluten-Free'
    ];
    final cultureOptions = <String>[
      "Asian or Asian British",
      "Black, Black British, Caribbean or African",
      "Hispanic",
      "White",
      "Mixed or multiple ethnic groups",
      "Other ethnic group",
    ];
    final roleOptions = allRoles;
    final statusOptions = <String>[
      "View Profile",
      "Send Follow-Up Email",
      "Schedule Zoom Invite",
      "Update Stage (Lead, Engaged, Billing)",
      "Add Note",
      "Mark as Billing Ready"
    ];
    final engagementOptions = <String>[
      "Rockstar",
      "Needs follow-up to next stage",
      "Not started",
      "Onboarding",
      "No engagement",
      "Completed"
    ];
    final List<String> countryOptions = countryList;

    return IconButton(
      icon: const Icon(Icons.filter_alt_outlined, color: Colors.black87),
      onPressed: () async {
        await showDialog(
          context: context,
          builder: (dialogContext) {
            // dialog-scoped state
            List<String> selectedRoles = [];
            List<String> selectedStatuses = [];
            List<String> selectedEngagements = [];
            List<String> selectedOccupations = [];
            List<String> selectedAgeGroups = [];
            List<String> selectedDietaryPreferencesUI = [];
            List<String> selectedCultureFlags = [];
            List<String> selectedSportsUI = [];
            List<String> selectedActivityLevelsUI = [];
            String? selectedCountry;
            String occupationSearch = '';

            // Anchoring for autocomplete
            final LayerLink layerLink = LayerLink();
            final TextEditingController countryController =
                TextEditingController();
            final FocusNode countryFocus = FocusNode();

            return StatefulBuilder(
              builder: (context, setState) {
                // Helper for compact ActionChip summary
                List<Widget> buildSummaryChips() {
                  final chips = <Widget>[];
                  void add(String label, VoidCallback onRemove) {
                    chips.add(Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ActionChip(
                        backgroundColor: Colors.black87,
                        label: Text(label,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 12)),
                        onPressed: onRemove,
                      ),
                    ));
                  }

                  if (selectedCountry != null && selectedCountry!.isNotEmpty)
                    add(
                        'Country: $selectedCountry',
                        () => setState(() {
                              selectedCountry = null;
                              countryController.clear();
                            }));
                  if (selectedRoles.isNotEmpty)
                    add('Role (${selectedRoles.length})',
                        () => setState(() => selectedRoles.clear()));
                  if (selectedStatuses.isNotEmpty)
                    add('Status (${selectedStatuses.length})',
                        () => setState(() => selectedStatuses.clear()));
                  if (selectedEngagements.isNotEmpty)
                    add('Engagement (${selectedEngagements.length})',
                        () => setState(() => selectedEngagements.clear()));
                  if (selectedOccupations.isNotEmpty)
                    add('Occupation (${selectedOccupations.length})',
                        () => setState(() => selectedOccupations.clear()));
                  if (selectedAgeGroups.isNotEmpty)
                    add('Age (${selectedAgeGroups.length})',
                        () => setState(() => selectedAgeGroups.clear()));
                  if (selectedDietaryPreferencesUI.isNotEmpty)
                    add(
                        'Diet (${selectedDietaryPreferencesUI.length})',
                        () => setState(
                            () => selectedDietaryPreferencesUI.clear()));
                  if (selectedCultureFlags.isNotEmpty)
                    add('Ethnicity (${selectedCultureFlags.length})',
                        () => setState(() => selectedCultureFlags.clear()));
                  if (selectedSportsUI.isNotEmpty)
                    add('Sports (${selectedSportsUI.length})',
                        () => setState(() => selectedSportsUI.clear()));
                  if (selectedActivityLevelsUI.isNotEmpty)
                    add('Activity (${selectedActivityLevelsUI.length})',
                        () => setState(() => selectedActivityLevelsUI.clear()));

                  if (chips.isEmpty) {
                    return [
                      const Text("No filters selected",
                          style: TextStyle(color: Colors.grey))
                    ];
                  }
                  return chips;
                }

                // small reusable builder for chip lists
                Widget chipGroup(
                    List<String> options, List<String> selectedList) {
                  return Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: options.map((opt) {
                      final sel = selectedList.contains(opt);
                      return FilterChip(
                        label: Text(opt,
                            style: TextStyle(
                                color: sel ? Colors.white : Colors.black87)),
                        selected: sel,
                        backgroundColor: Colors.grey[100],
                        selectedColor: Colors.black87,
                        side: const BorderSide(color: Colors.transparent),
                        onSelected: (val) => setState(() => val
                            ? selectedList.add(opt)
                            : selectedList.remove(opt)),
                      );
                    }).toList(),
                  );
                }

                final filteredOccupations = occupationOptions
                    .where((o) => o
                        .toLowerCase()
                        .contains(occupationSearch.toLowerCase()))
                    .toList();

                // Choose a dialog width that works well on desktop and mobile
                final double screenW = MediaQuery.of(context).size.width;
                final double dialogWidth =
                    screenW > 1000 ? 720 : (screenW * 0.92);

                return Dialog(
                  backgroundColor: Colors.white,
                  insetPadding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: dialogWidth),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Title
                          Row(
                            children: const [
                              Icon(Icons.filter_alt_outlined,
                                  color: Colors.black87),
                              SizedBox(width: 8),
                              Text("Filter Users",
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black87)),
                            ],
                          ),
                          const SizedBox(height: 8),

                          // Summary row
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(children: buildSummaryChips()),
                          ),
                          const SizedBox(height: 12),

                          // Country autocomplete with anchored dropdown
                          const Text("Filter by Country",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87)),
                          const SizedBox(height: 6),
                          // anchor target
                          CompositedTransformTarget(
                            link: layerLink,
                            child: TextField(
                              controller: countryController,
                              focusNode: countryFocus,
                              decoration: InputDecoration(
                                hintText: 'Type country name',
                                hintStyle: TextStyle(color: Colors.grey[600]),
                                filled: true,
                                fillColor: Colors.grey[50],
                                contentPadding: const EdgeInsets.symmetric(
                                    vertical: 12, horizontal: 12),
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(6),
                                    borderSide:
                                        BorderSide(color: Colors.grey[300]!)),
                                suffixIcon: selectedCountry != null
                                    ? IconButton(
                                        icon: const Icon(Icons.clear),
                                        onPressed: () {
                                          setState(() {
                                            selectedCountry = null;
                                            countryController.clear();
                                          });
                                        })
                                    : const Icon(Icons.search),
                              ),
                              onChanged: (text) {
                                // open overlay by requesting focus
                                setState(() {});
                              },
                              onTap: () => setState(() {}),
                            ),
                          ),

                          // The anchored overlay - build and show suggestions only when input has focus or has text
                          // We use the overlay of the dialog (safe)
                          Builder(builder: (overlayCtx) {
                            final input = countryController.text.trim();
                            final matches = input.isEmpty
                                ? const <String>[]
                                : countryOptions
                                    .where((c) => c
                                        .toLowerCase()
                                        .contains(input.toLowerCase()))
                                    .toList();

                            if (!countryFocus.hasFocus || matches.isEmpty) {
                              return const SizedBox.shrink();
                            }

                            // Build the positioned dropdown anchored to the field
                            return CompositedTransformFollower(
                              link: layerLink,
                              showWhenUnlinked: false,
                              offset: const Offset(0, 48),
                              child: Material(
                                elevation: 6,
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(6),
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxHeight: 220,
                                    minWidth: dialogWidth - 48,
                                    maxWidth: dialogWidth - 48,
                                  ),
                                  child: ListView.builder(
                                    padding: EdgeInsets.zero,
                                    shrinkWrap: true,
                                    itemCount: matches.length,
                                    itemBuilder: (c, i) {
                                      final val = matches[i];
                                      return InkWell(
                                        onTap: () {
                                          setState(() {
                                            selectedCountry = val;
                                            countryController.text = val;
                                            countryFocus.unfocus();
                                          });
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 12),
                                          child: Text(val,
                                              style: const TextStyle(
                                                  color: Colors.black87)),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            );
                          }),

                          const SizedBox(height: 12),

                          // The filter sections (collapsible)
                          Expanded(
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Role
                                  ExpansionTile(
                                    title: const Text("Role",
                                        style:
                                            TextStyle(color: Colors.black87)),
                                    initiallyExpanded: true,
                                    children: [
                                      Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                              12, 6, 12, 12),
                                          child: chipGroup(
                                              roleOptions, selectedRoles))
                                    ],
                                  ),

                                  // Status
                                  ExpansionTile(
                                    title: const Text("Status",
                                        style:
                                            TextStyle(color: Colors.black87)),
                                    children: [
                                      Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                              12, 6, 12, 12),
                                          child: chipGroup(
                                              statusOptions, selectedStatuses))
                                    ],
                                  ),

                                  // Engagement
                                  ExpansionTile(
                                    title: const Text("Engagement",
                                        style:
                                            TextStyle(color: Colors.black87)),
                                    children: [
                                      Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                              12, 6, 12, 12),
                                          child: chipGroup(engagementOptions,
                                              selectedEngagements))
                                    ],
                                  ),

                                  // Occupation with search
                                  ExpansionTile(
                                    title: const Text("Occupation",
                                        style:
                                            TextStyle(color: Colors.black87)),
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12.0),
                                        child: TextField(
                                          decoration: InputDecoration(
                                            hintText: 'Search occupations...',
                                            isDense: true,
                                            filled: true,
                                            fillColor: Colors.grey[50],
                                            border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                                borderSide: BorderSide(
                                                    color: Colors.grey[300]!)),
                                            suffixIcon:
                                                const Icon(Icons.search),
                                          ),
                                          onChanged: (v) => setState(
                                              () => occupationSearch = v),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Padding(
                                          padding: const EdgeInsets.only(
                                              left: 12, right: 12, bottom: 12),
                                          child: chipGroup(filteredOccupations,
                                              selectedOccupations)),
                                    ],
                                  ),

                                  // Age group
                                  ExpansionTile(
                                    title: const Text("Age Group",
                                        style:
                                            TextStyle(color: Colors.black87)),
                                    children: [
                                      Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                              12, 6, 12, 12),
                                          child: chipGroup(ageGroupOptions,
                                              selectedAgeGroups))
                                    ],
                                  ),

                                  // Dietary
                                  ExpansionTile(
                                    title: const Text("Dietary preferences",
                                        style:
                                            TextStyle(color: Colors.black87)),
                                    children: [
                                      Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                              12, 6, 12, 12),
                                          child: chipGroup(dietaryOptions,
                                              selectedDietaryPreferencesUI))
                                    ],
                                  ),

                                  // Ethnicity
                                  ExpansionTile(
                                    title: const Text("Ethnicity",
                                        style:
                                            TextStyle(color: Colors.black87)),
                                    children: [
                                      Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                              12, 6, 12, 12),
                                          child: chipGroup(cultureOptions,
                                              selectedCultureFlags))
                                    ],
                                  ),

                                  const SizedBox(height: 6),
                                ],
                              ),
                            ),
                          ),

                          // Actions
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                onPressed: () {
                                  setState(() {
                                    selectedRoles.clear();
                                    selectedStatuses.clear();
                                    selectedEngagements.clear();
                                    selectedOccupations.clear();
                                    selectedAgeGroups.clear();
                                    selectedDietaryPreferencesUI.clear();
                                    selectedCultureFlags.clear();
                                    selectedCountry = null;
                                    occupationSearch = '';
                                    countryController.clear();
                                  });
                                  dashboardProvider.clearFilter();
                                  Navigator.of(context).pop();
                                },
                                child: Text('Clear All',
                                    style: TextStyle(color: Colors.grey[800])),
                              ),
                              const SizedBox(width: 8),
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(),
                                child: Text('Cancel',
                                    style: TextStyle(color: Colors.grey[800])),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.black87),
                                onPressed: () {
                                  dashboardProvider.filterUsers(
                                    selectedLocation: selectedCountry,
                                    selectedRoles: selectedRoles,
                                    selectedStatuses: selectedStatuses,
                                    selectedEngagements: selectedEngagements,
                                    selectedOccupations: selectedOccupations,
                                    selectedAgeGroups: selectedAgeGroups,
                                    selectedDietaryPreferences:
                                        selectedDietaryPreferencesUI,
                                    selectedCultureFlags: selectedCultureFlags,
                                  );
                                  Navigator.of(context).pop();
                                },
                                child: const Text('Apply Filter',
                                    style: TextStyle(color: Colors.white)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildLoadingState() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 10,
      itemBuilder: (context, index) {
        return _buildShimmerCard();
      },
    );
  }

  Widget _buildShimmerCard() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: Colors.grey[300],
          ),
          title: Container(
            width: 100,
            height: 10,
            color: Colors.grey[300],
          ),
          subtitle: Container(
            width: 150,
            height: 10,
            color: Colors.grey[300],
          ),
          trailing: Container(
            width: 60,
            height: 10,
            color: Colors.grey[300],
          ),
        ),
      ),
    );
  }

  bool _isBirthdayToday(dynamic birthdate) {
    if (birthdate == null) return false;

    DateTime? date;

    try {
      if (birthdate is DateTime) {
        date = birthdate;
      } else if (birthdate is String) {
        final str = birthdate.trim();

        // Try ISO first (2023-09-11, 2023-09-11T14:30:00Z, etc.)
        try {
          date = DateTime.parse(str);
        } catch (_) {
          // Fallback: try common formats
          final formats = [
            'dd-MM-yyyy',
            'MM-dd-yyyy',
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

  Widget _buildUserList(
      DashboardProvider dashboardProvider, BuildContext context) {
    double tableWidth = MediaQuery.of(context).size.width < 1024
        ? MediaQuery.of(context).size.width
        : MediaQuery.of(context).size.width * 0.75;

    const headerStyle = TextStyle(
      fontWeight: FontWeight.w600,
      color: Colors.white,
      fontSize: 12,
      letterSpacing: 0.2,
    );

    const cellStyle = TextStyle(
      color: Colors.black,
      fontSize: 13,
      height: 1.2,
    );

    final _hCtrl =
        ScrollController(); // shared horizontal controller (header + body)
    final _vCtrl = ScrollController(); // vertical controller for body list
    final _focusNode = FocusNode();

    Widget headerCell(String label,
        {double? width,
        bool expanded = false,
        TextAlign align = TextAlign.left}) {
      final text = Text(label.toUpperCase(),
          style: headerStyle,
          textAlign: align,
          overflow: TextOverflow.ellipsis);
      if (expanded) return Expanded(child: text);
      if (width != null) return SizedBox(width: width, child: text);
      return Expanded(child: text);
    }

    Widget bodyCell(Widget child,
        {double? width,
        bool expanded = false,
        TextAlign align = TextAlign.left}) {
      final content = DefaultTextStyle.merge(
        style: cellStyle,
        child: Align(
          alignment: align == TextAlign.right
              ? Alignment.centerRight
              : Alignment.centerLeft,
          child: child,
        ),
      );
      if (expanded) return Expanded(child: content);
      if (width != null) return SizedBox(width: width, child: content);
      return Expanded(child: content);
    }

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Scrollbar(
        controller: _hCtrl,
        thumbVisibility: true,
        child: SingleChildScrollView(
          controller: _hCtrl,
          scrollDirection: Axis.horizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HEADER — wheel→horizontal ONLY while hovering this area
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Listener(
                  onPointerSignal: (ps) {
                    if (ps is PointerScrollEvent && _hCtrl.hasClients) {
                      final deltaY =
                          ps.scrollDelta.dy; // vertical wheel on header
                      final target = (_hCtrl.offset + deltaY)
                          .clamp(0.0, _hCtrl.position.maxScrollExtent);
                      _hCtrl.jumpTo(target);
                    }
                  },
                  child: Container(
                    width: tableWidth,
                    color: Colors.black,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    child: InkWell(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => UserDetailScreen(
                                userId: dashboardProvider.currentUser!.id),
                          ),
                        );
                      },
                      child: Row(
                        children: [
                          const SizedBox(width: 40), // avatar
                          const SizedBox(width: 12),
                          headerCell('Name', expanded: true),
                          headerCell('Status', expanded: true),
                          headerCell('Engagement', expanded: true),
                          headerCell('Note', expanded: true),
                          // headerCell('Engagement Summary', expanded: true),
                          headerCell('Email', expanded: true),
                          headerCell('Birthdate', expanded: true),
                          // headerCell('Availability', expanded: true),
                          // headerCell('Insurance', expanded: true),
                          // headerCell('Location', expanded: true),
                          // headerCell('Streak', expanded: true, align: TextAlign.center),
                          // headerCell('Referrals', expanded: true, align: TextAlign.center),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // BODY — normal vertical wheel scrolling
              Container(
                width: tableWidth,
                height: MediaQuery.of(context).size.height * 0.7,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.black12),
                ),
                clipBehavior: Clip.antiAlias,
                child: Scrollbar(
                  controller: _vCtrl,
                  thumbVisibility: true,
                  child: ListView.separated(
                    controller: _vCtrl,
                    padding: EdgeInsets.zero,
                    itemCount: dashboardProvider.filteredUsers.length,
                    separatorBuilder: (_, __) =>
                        const Divider(height: 1, color: Colors.black12),
                    itemBuilder: (context, index) {
                      final user = dashboardProvider.filteredUsers[index];
                      final isBirthday = _isBirthdayToday(user.birthdate);
                      // final alreadyWished = user.extra?['birthdayWishedForToday'] == true;
                      final rowBg =
                          index.isEven ? Colors.white : const Color(0xFFF7F7F7);

                      return Material(
                        color: rowBg,
                        child: InkWell(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    UserDetailScreen(userId: user.id),
                              ),
                            );
                          },
                          hoverColor: Colors.black.withOpacity(0.035),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            child: Row(
                              children: [
                                // Avatar
                                CircleAvatar(
                                  radius: 20,
                                  backgroundColor: Colors.black12,
                                  backgroundImage: (user.picture != null &&
                                          user.picture!.isNotEmpty)
                                      ? NetworkImage(user.picture!)
                                      : const NetworkImage(
                                          'https://thumbs.dreamstime.com/b/d-icon-avatar-cartoon-character-man-businessman-business-suit-looking-camera-isolated-transparent-png-background-277029050.jpg'),
                                ),
                                const SizedBox(width: 12),

                                // Name
                                bodyCell(
                                  Text('${user.firstName} ${user.lastName}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis),
                                  expanded: true,
                                ),

                                // Status (Dropdown)
                                bodyCell(_buildStatusDropdown(user, context),
                                    expanded: true),

                                // Engagement (Legend Dropdown)
                                bodyCell(buildLegendDropdown(user),
                                    expanded: true),

                                // Note
                                bodyCell(
                                  GestureDetector(
                                    onTap: () {
                                      final hasNotes = user.notes != null &&
                                          user.notes!.isNotEmpty;
                                      if (hasNotes)
                                        _showAllNotesPopup(
                                            context, user.notes!);
                                    },
                                    child: Text(
                                      (user.notes != null &&
                                              user.notes!.isNotEmpty)
                                          ? (user.notes!.first['note'] ?? '')
                                          : 'No Note',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  expanded: true,
                                ),

                                // Engagement Summary
                                // bodyCell(
                                //   GestureDetector(
                                //     onTap: () {
                                //       final has = user.colorHistory != null && user.colorHistory!.isNotEmpty;
                                //       if (has) _showAllColorLegendPopup(context, user.colorHistory!);
                                //     },
                                //     child: Text(
                                //       (user.colorHistory != null && user.colorHistory!.isNotEmpty)
                                //           ? (user.colorHistory!.first['label'] ?? '')
                                //           : 'No Engagement',
                                //       maxLines: 1,
                                //       overflow: TextOverflow.ellipsis,
                                //     ),
                                //   ),
                                //   expanded: true,
                                // ),

                                // Email
                                bodyCell(
                                    Text(user.email ?? '-',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis),
                                    expanded: true),

                                // Birthdate
                                bodyCell(
                                    Row(
                                      children: [
                                        Text(user.birthdate ?? '-'),
                                        if (isBirthday)
                                          IconButton(
                                            tooltip: 'Send birthday wish',
                                            icon: Icon(
                                              Icons.celebration_outlined,
                                              color: Colors.black87,
                                            ),
                                            onPressed: () =>
                                                _showBirthdayWishDialog(
                                                    context, user),
                                          ),
                                      ],
                                    ),
                                    expanded: true),

                                // Availability
                                // bodyCell(
                                //   GestureDetector(
                                //     onTap: () => _showAvailabilityPopup(context, user.id),
                                //     child: const Text('Available'),
                                //   ),
                                //   expanded: true,
                                // ),
                                //
                                // // Insurance (Future)
                                // bodyCell(
                                //   FutureBuilder<DocumentSnapshot>(
                                //     future: FirebaseFirestore.instance.collection('userResponses').doc(user.id).get(),
                                //     builder: (context, snapshot) {
                                //       if (snapshot.connectionState == ConnectionState.waiting) {
                                //         return const Text('Loading...');
                                //       } else if (snapshot.hasError) {
                                //         return const Text('Error');
                                //       } else if (!snapshot.hasData || !snapshot.data!.exists) {
                                //         return const Text('No Insurance');
                                //       } else {
                                //         final data = snapshot.data!.data() as Map<String, dynamic>;
                                //         final personalInfo = data['personalInfo'];
                                //         if (personalInfo is Map<String, dynamic>) {
                                //           return Text('${personalInfo['healthInsurance'] ?? 'No Insurance'}');
                                //         }
                                //         return const Text('No Insurance');
                                //       }
                                //     },
                                //   ),
                                //   expanded: true,
                                // ),
                                //
                                // // Location
                                // bodyCell(
                                //   Text(user.address ?? 'Unknown', maxLines: 1, overflow: TextOverflow.ellipsis),
                                //   expanded: true,
                                // ),
                                //
                                // // Streak (right aligned)
                                // bodyCell(
                                //   FutureBuilder<DocumentSnapshot>(
                                //     future: FirebaseFirestore.instance.collection('rewards').doc(user.id).get(),
                                //     builder: (context, snapshot) {
                                //       if (snapshot.connectionState == ConnectionState.waiting) {
                                //         return const Center(child: Text('Loading...'));
                                //       } else if (snapshot.hasError) {
                                //         return const Center(child: Text('Error'));
                                //       } else if (!snapshot.hasData || !snapshot.data!.exists) {
                                //         return const Center(child: Text('0'));
                                //       } else {
                                //         final data = snapshot.data!.data() as Map<String, dynamic>;
                                //         return Center(child: Text('${data['streak'] ?? '0'}', textAlign: TextAlign.center));
                                //       }
                                //     },
                                //   ),
                                //   expanded: true,
                                // ),
                                //
                                // // Total Referrals (right aligned + tappable)
                                // bodyCell(
                                //   GestureDetector(
                                //     onTap: () => _showReferredUsers(context, user.id),
                                //     child: FutureBuilder<QuerySnapshot>(
                                //       future: FirebaseFirestore.instance
                                //           .collection('users')
                                //           .where('referredBy', isEqualTo: user.id)
                                //           .get(),
                                //       builder: (context, snapshot) {
                                //         if (snapshot.connectionState == ConnectionState.waiting) {
                                //           return const Center(child: Text('Loading...', textAlign: TextAlign.center));
                                //         } else if (snapshot.hasError) {
                                //           return const Center(child: Text('Error', textAlign: TextAlign.center));
                                //         } else if (!snapshot.hasData) {
                                //           return const Center(child: Text('0', textAlign: TextAlign.center));
                                //         } else {
                                //           final count = snapshot.data!.docs.length;
                                //           return Center(child: Text(count.toString(), textAlign: TextAlign.center));
                                //         }
                                //       },
                                //     ),
                                //   ),
                                //   expanded: true,
                                //   align: TextAlign.center,
                                // ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showBirthdayWishDialog(
      BuildContext context, dynamic user) async {
    final TextEditingController ctl = TextEditingController(
      text: "Happy Birthday ${user.firstName}! 🎉 Wishing you a wonderful day.",
    );
    final presets = [
      "Happy Birthday! Hope you have a great day 🎂",
      "Wishing you a day filled with love and happiness. Happy Birthday!",
      "Happy Birthday! Enjoy your special day 🎉"
    ];

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text('Send birthday wish to ${user.firstName}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: ctl,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Message',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: presets.map((p) {
                  return ActionChip(
                    label:
                        Text(p, maxLines: 1, overflow: TextOverflow.ellipsis),
                    onPressed: () => ctl.text = p,
                  );
                }).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final msg = ctl.text.trim();
                if (msg.isEmpty) return;
                Navigator.pop(ctx, true);
                await _sendBirthdayWish(user, msg, context);
              },
              child: const Text('Send'),
            ),
          ],
        );
      },
    );
    if (result == true) {
      // optionally show a snackbar
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Birthday wish queued.')));
    }
  }

  Future<void> _sendBirthdayWish(
      dynamic user, String message, BuildContext context) async {
    try {
      final notificationService = NotificationService();
      await notificationService.sendTaskNotification(
        userId: user.id,
        title: 'New message by Admin',
        body: message,
        taskId: '',
        senderId: FirebaseAuth.instance.currentUser!.uid,
        senderType: 'admin',
      );
    } catch (e, st) {
      debugPrint('Error sending birthday wish: $e\n$st');
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Failed to send wish.')));
    }
  }

  void _showAllNotesPopup(BuildContext context, List<dynamic> notes) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('All Notes'),
        content: SizedBox(
          width: double.maxFinite,
          child: notes.isEmpty
              ? const Text("No notes available.")
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: notes.length,
                  reverse: true,
                  itemBuilder: (context, index) {
                    final note = notes[index];
                    return ListTile(
                      title: Text(note['note'] ?? ''),
                      subtitle: Text(note['action'] ?? ''),
                      trailing: Text(
                        note['timestamp'] != null
                            ? (note['timestamp'] as Timestamp)
                                .toDate()
                                .toString()
                            : '',
                        style: const TextStyle(fontSize: 12),
                      ),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusDropdown(UserModel user, BuildContext context) {
    final List<String> options = [
      "View Profile",
      "Send Follow-Up Email",
      "Schedule Zoom Invite",
      "Update Stage (Lead, Engaged, Billing)",
      "Add Note",
      "Mark as Billing Ready"
    ];

    String? lastSelectedAction;
    if (user.notes != null && user.notes!.isNotEmpty) {
      user.notes!.sort((a, b) {
        final ta = (a['timestamp'] as Timestamp?)?.toDate() ?? DateTime(2000);
        final tb = (b['timestamp'] as Timestamp?)?.toDate() ?? DateTime(2000);
        return tb.compareTo(ta);
      });
      lastSelectedAction = user.notes!.first['action'];
    }

    return DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        hint: const Text(
          "Select Action",
          style: TextStyle(fontSize: 12),
        ),
        isExpanded: true,
        onChanged: (value) {
          if (value != null) {
            _showNotePopup(context, user.id, value);
          }
        },
        value: lastSelectedAction,
        items: options.map((String action) {
          return DropdownMenuItem<String>(
            value: action,
            child: Text(
              action,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12),
            ),
          );
        }).toList(),
      ),
    );
  }

  void _showNotePopup(
      BuildContext context, String userId, String selectedAction) {
    final TextEditingController _noteController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Note for $selectedAction'),
          content: TextField(
            controller: _noteController,
            decoration: const InputDecoration(hintText: "Enter your note here"),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final newNote = {
                  'note': _noteController.text.trim(),
                  'action': selectedAction,
                  'timestamp': Timestamp.now(),
                };

                await FirebaseFirestore.instance
                    .collection('users')
                    .doc(userId)
                    .update({
                  'notes': FieldValue.arrayUnion([newNote]),
                });

                Navigator.pop(context);
              },
              child: const Text('Submit'),
            ),
          ],
        );
      },
    );
  }

  Widget buildLegendDropdown(UserModel user) {
    final legends = {
      "Rockstar": Colors.purple,
      "Needs follow-up to next stage": Colors.orange,
      "Not started": Colors.blue,
      "Onboarding": Colors.green,
      "No engagement": Colors.red,
      "Completed": Colors.grey,
    };

    String? latestLegend;
    if (user.colorHistory != null && user.colorHistory!.isNotEmpty) {
      user.colorHistory!.sort((a, b) {
        final ta = (a['timestamp'] as Timestamp?)?.toDate() ?? DateTime(200);
        final tb = (b['timestamp'] as Timestamp?)?.toDate() ?? DateTime(200);
        return tb.compareTo(ta);
      });
      latestLegend = user.colorHistory!.first['label'];
    }

    return DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        hint: const Text(
          "Engagement",
          style: TextStyle(fontSize: 12),
        ),
        isExpanded: true,
        value: latestLegend,
        onChanged: (value) async {
          if (value != null) {
            final selectedColor = legends[value]!;
            final newColorEntry = {
              'label': value,
              'color':
                  '#${selectedColor.value.toRadixString(16).padLeft(8, '0')}',
              'timestamp': Timestamp.now()
            };

            await FirebaseFirestore.instance
                .collection('users')
                .doc(user.id)
                .update({
              'colorHistory': FieldValue.arrayUnion([newColorEntry]),
            });
          }
        },
        items: legends.entries.map((entry) {
          return DropdownMenuItem<String>(
            value: entry.key,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(radius: 6, backgroundColor: entry.value),
                const SizedBox(width: 5),
                Expanded(
                    child: Text(
                  entry.key,
                  overflow: TextOverflow.ellipsis,
                  style:
                      TextStyle(fontSize: 12, overflow: TextOverflow.ellipsis),
                )),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
