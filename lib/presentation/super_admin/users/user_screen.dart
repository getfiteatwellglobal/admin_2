import 'dart:ui';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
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
import 'package:shimmer/shimmer.dart';
import 'package:url_launcher/url_launcher.dart';

class UsersScreen extends StatefulWidget {
  UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  final List<String> allRoles = [
    "User",
    "Host",
    "Judge",
    "Coach",
    "Instructor",
    "Practitioner"
  ];

  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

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
                        child: SizedBox(
                          width: width * 0.55,
                          height: 40,
                          child: TextField(
                            controller: _searchController,
                            focusNode: _searchFocusNode,
                            onChanged: (value) {
                              dashboardProvider.searchUsers(value);
                            },
                            decoration: InputDecoration(
                              prefixIcon: const Icon(Icons.search_rounded),
                              hintText: 'Search by name, email, phone..',
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10)),
                              hintStyle: const TextStyle(
                                  fontWeight: FontWeight.w500, fontSize: 14),
                              suffixIcon: _searchController.text.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear),
                                      onPressed: () {
                                        _searchController.clear();
                                        dashboardProvider.searchUsers('');
                                        _searchFocusNode.requestFocus();
                                      },
                                    )
                                  : null,
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(right: 0.01 * width),
                        child: Row(
                          children: [
                            IconButton(
                                onPressed: () {
                                  _showAnnouncementDialog(
                                      context, dashboardProvider);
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

  Future<void> _showAnnouncementDialog(
      BuildContext context, DashboardProvider dashboardProvider) async {
    final titleCtl = TextEditingController(text: 'Announcement');
    final bodyCtl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final presets = [
      'Maintenance at 2 AM',
      'New feature released',
      'Weekly reminder'
    ];
    bool isSending = false;

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx, setState) {
          return Dialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            insetPadding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Row(children: [
                    const Icon(Icons.campaign, size: 22),
                    const SizedBox(width: 10),
                    const Expanded(
                        child: Text('Send announcement',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w600))),
                    IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: isSending
                            ? null
                            : () => Navigator.of(ctx).pop(false)),
                  ]),
                  const SizedBox(height: 8),

                  Form(
                    key: formKey,
                    child: Column(children: [
                      TextFormField(
                        controller: titleCtl,
                        maxLength: 80,
                        decoration: InputDecoration(
                            labelText: 'Title',
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8))),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: bodyCtl,
                        maxLength: 600,
                        maxLines: 4,
                        decoration: InputDecoration(
                            labelText: 'Message',
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8))),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                    ]),
                  ),

                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Wrap(
                      spacing: 8,
                      children: presets
                          .map((p) => ActionChip(
                                label: Text(p,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis),
                                onPressed: isSending
                                    ? null
                                    : () => setState(() => bodyCtl.text = p),
                              ))
                          .toList(),
                    ),
                  ),

                  const SizedBox(height: 8),
                  // simple preview
                  Card(
                    color: Colors.grey[50],
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Row(children: [
                        Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                                color: Colors.blue[50],
                                borderRadius: BorderRadius.circular(8)),
                            child:
                                const Icon(Icons.campaign, color: Colors.blue)),
                        const SizedBox(width: 10),
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              Text(
                                  titleCtl.text.trim().isEmpty
                                      ? 'Announcement'
                                      : titleCtl.text.trim(),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)),
                              const SizedBox(height: 6),
                              Text(
                                  bodyCtl.text.trim().isEmpty
                                      ? 'Message preview...'
                                      : bodyCtl.text.trim(),
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis),
                            ])),
                      ]),
                    ),
                  ),

                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(
                        child: TextButton(
                            onPressed: isSending
                                ? null
                                : () => Navigator.of(ctx).pop(false),
                            child: const Text('Cancel'))),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: isSending
                          ? null
                          : () async {
                              if (formKey.currentState?.validate() != true)
                                return;
                              setState(() => isSending = true);
                              try {
                                await sendAnnouncementToAllUsers(
                                    titleCtl.text.trim(),
                                    bodyCtl.text.trim(),
                                    dashboardProvider);
                                setState(() => isSending = false);
                                Navigator.of(ctx).pop(true);
                                ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text('Announcement queued.')));
                              } catch (e) {
                                setState(() => isSending = false);
                                ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Failed: $e')));
                              }
                            },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        child: isSending
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white))
                            : const Text('Send'),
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

  Future<void> sendAnnouncementToAllUsers(
      String title, String message, DashboardProvider dashboardProvider) async {
    final notificationService = NotificationService();

    // Send a single FCM topic message — one HTTP call reaches every subscriber.
    await notificationService.sendAnnouncementNotification(
      title: title,
      body: message,
      senderId: FirebaseAuth.instance.currentUser!.uid,
      topic: 'all_users',
    );
  }

  IconButton filterPopup(
      BuildContext context, DashboardProvider dashboardProvider) {
    final occupationOptions = dashboardProvider.occupationList;
    final ageGroupOptions = dashboardProvider.ageGroupList;
    final dietaryOptions = dashboardProvider.dieatryList;
    final cultureOptions = dashboardProvider.cultureList;
    final roleOptions = allRoles;
    final statusOptions = dashboardProvider.statusList;
    final engagementOptions = dashboardProvider.engagementList;
    const List<String> countryOptions = countryList;

    return IconButton(
      icon: const Icon(Icons.filter_alt_outlined, color: Colors.black87),
      onPressed: () async {
        await dashboardProvider.loadUniversitiesFromUsers();
        await dashboardProvider.fetchAssignees();
        final universityOptions = dashboardProvider.universityList;

        await showDialog(
          context: context,
          builder: (dialogCtx) {
            final selectedRoles = <String>[];
            final selectedStatuses = <String>[];
            final selectedEngagements = <String>[];
            final selectedOccupations = <String>[];
            final selectedAgeGroups = <String>[];
            final selectedDietary = <String>[];
            final selectedCulture = <String>[];
            final selectedUniversities = <String>[];
            final selectedAssignees = <String>[];
            String? selectedCountry;
            var occupationSearch = '';

            final countryLayerLink = LayerLink();
            final countryController = TextEditingController();
            final countryFocus = FocusNode();

            final uniLayerLink = LayerLink();
            final universityController = TextEditingController();
            final universityFocus = FocusNode();

            List<Widget> summaryChips(void Function(void Function()) setState) {
              final chips = <Widget>[];
              void add(String label, VoidCallback onRemove) =>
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

              if (selectedCountry?.isNotEmpty ?? false) {
                add(
                    'Country: $selectedCountry',
                    () => setState(() {
                          selectedCountry = null;
                          countryController.clear();
                        }));
              }
              if (selectedRoles.isNotEmpty)
                add('Role (${selectedRoles.length})',
                    () => setState(selectedRoles.clear));
              if (selectedStatuses.isNotEmpty)
                add('Status (${selectedStatuses.length})',
                    () => setState(selectedStatuses.clear));
              if (selectedEngagements.isNotEmpty)
                add('Engagement (${selectedEngagements.length})',
                    () => setState(selectedEngagements.clear));
              if (selectedOccupations.isNotEmpty)
                add('Occupation (${selectedOccupations.length})',
                    () => setState(selectedOccupations.clear));
              if (selectedAgeGroups.isNotEmpty)
                add('Age (${selectedAgeGroups.length})',
                    () => setState(selectedAgeGroups.clear));
              if (selectedDietary.isNotEmpty)
                add('Diet (${selectedDietary.length})',
                    () => setState(selectedDietary.clear));
              if (selectedCulture.isNotEmpty)
                add('Ethnicity (${selectedCulture.length})',
                    () => setState(selectedCulture.clear));
              if (selectedUniversities.isNotEmpty)
                add('University (${selectedUniversities.length})',
                    () => setState(selectedUniversities.clear));

              return chips.isEmpty
                  ? [
                      const Text('No filters selected',
                          style: TextStyle(color: Colors.grey))
                    ]
                  : chips;
            }

            return StatefulBuilder(builder: (ctx, setState) {
              Widget chipGroup(List<String> options, List<String> sel) => Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: options.map((o) {
                      final isSel = sel.contains(o);
                      return FilterChip(
                        label: Text(o),
                        labelStyle: TextStyle(
                          color: isSel ? Colors.white : Colors.black87,
                          fontWeight:
                              isSel ? FontWeight.w600 : FontWeight.normal,
                        ),
                        avatar: isSel
                            ? const Icon(Icons.check,
                                size: 18, color: Colors.white)
                            : null,
                        selected: isSel,
                        backgroundColor: Colors.grey[100],
                        selectedColor: Colors.black87,
                        side: const BorderSide(color: Colors.transparent),
                        onSelected: (v) => setState(() {
                          if (v) {
                            if (!sel.contains(o)) sel.add(o);
                          } else {
                            sel.remove(o);
                          }
                        }),
                      );
                    }).toList(),
                  );

              final filteredOccupations = occupationOptions
                  .where((o) =>
                      o.toLowerCase().contains(occupationSearch.toLowerCase()))
                  .toList();
              final screenW = MediaQuery.of(ctx).size.width;
              final dialogW = screenW > 1000 ? 720.0 : screenW * 0.92;

              return Dialog(
                backgroundColor: Colors.white,
                insetPadding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                      maxWidth: dialogW,
                      maxHeight: MediaQuery.of(ctx).size.height * 0.9),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(children: [
                            Icon(Icons.filter_alt_outlined,
                                color: Colors.black87),
                            SizedBox(width: 8),
                            Text('Filter Users',
                                style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black87)),
                          ]),
                          const SizedBox(height: 8),
                          SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(children: summaryChips(setState))),
                          const SizedBox(height: 12),

                          // Country autocomplete
                          const Text('Filter by Country',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87)),
                          const SizedBox(height: 6),
                          CompositedTransformTarget(
                            link: countryLayerLink,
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
                                        onPressed: () => setState(() {
                                          selectedCountry = null;
                                          countryController.clear();
                                        }),
                                      )
                                    : const Icon(Icons.search),
                              ),
                              onChanged: (_) => setState(() {}),
                              onTap: () => setState(() {}),
                            ),
                          ),
                          // country overlay suggestions
                          Builder(builder: (overlayCtx) {
                            final input = countryController.text.trim();
                            final matches = input.isEmpty
                                ? const <String>[]
                                : countryOptions
                                    .where((c) => c
                                        .toLowerCase()
                                        .contains(input.toLowerCase()))
                                    .toList();
                            if (!countryFocus.hasFocus || matches.isEmpty)
                              return const SizedBox.shrink();
                            return CompositedTransformFollower(
                              link: countryLayerLink,
                              offset: const Offset(0, 48),
                              showWhenUnlinked: false,
                              child: Material(
                                elevation: 6,
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(6),
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                      maxHeight: 220,
                                      minWidth: dialogW - 48,
                                      maxWidth: dialogW - 48),
                                  child: ListView.builder(
                                    padding: EdgeInsets.zero,
                                    shrinkWrap: true,
                                    itemCount: matches.length,
                                    itemBuilder: (_, i) => InkWell(
                                      onTap: () => setState(() {
                                        selectedCountry = matches[i];
                                        countryController.text = matches[i];
                                        countryFocus.unfocus();
                                      }),
                                      child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 12),
                                          child: Text(matches[i],
                                              style: const TextStyle(
                                                  color: Colors.black87))),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                          const SizedBox(height: 12),

                          // Filters list
                          Expanded(
                            child: SingleChildScrollView(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ExpansionTile(
                                        title: const Text('Role',
                                            style: TextStyle(
                                                color: Colors.black87)),
                                        initiallyExpanded: true,
                                        children: [
                                          Padding(
                                              padding:
                                                  const EdgeInsets.fromLTRB(
                                                      12, 6, 12, 12),
                                              child: chipGroup(
                                                  roleOptions, selectedRoles))
                                        ]),
                                    ExpansionTile(
                                        title: const Text('Status',
                                            style: TextStyle(
                                                color: Colors.black87)),
                                        children: [
                                          Padding(
                                              padding:
                                                  const EdgeInsets.fromLTRB(
                                                      12, 6, 12, 12),
                                              child: chipGroup(statusOptions,
                                                  selectedStatuses))
                                        ]),
                                    ExpansionTile(
                                        title: const Text('Engagement',
                                            style: TextStyle(
                                                color: Colors.black87)),
                                        children: [
                                          Padding(
                                              padding:
                                                  const EdgeInsets.fromLTRB(
                                                      12, 6, 12, 12),
                                              child: chipGroup(
                                                  engagementOptions,
                                                  selectedEngagements))
                                        ]),
                                    ExpansionTile(
                                        title: const Text('Occupation',
                                            style: TextStyle(
                                                color: Colors.black87)),
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 12.0),
                                            child: TextField(
                                              decoration: InputDecoration(
                                                hintText:
                                                    'Search occupations...',
                                                isDense: true,
                                                filled: true,
                                                fillColor: Colors.grey[50],
                                                border: OutlineInputBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            6),
                                                    borderSide: BorderSide(
                                                        color:
                                                            Colors.grey[300]!)),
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
                                                  left: 12,
                                                  right: 12,
                                                  bottom: 12),
                                              child: chipGroup(
                                                  filteredOccupations,
                                                  selectedOccupations)),
                                        ]),
                                    ExpansionTile(
                                        title: const Text('Age Group',
                                            style: TextStyle(
                                                color: Colors.black87)),
                                        children: [
                                          Padding(
                                              padding:
                                                  const EdgeInsets.fromLTRB(
                                                      12, 6, 12, 12),
                                              child: chipGroup(ageGroupOptions,
                                                  selectedAgeGroups))
                                        ]),
                                    ExpansionTile(
                                        title: const Text('Dietary preferences',
                                            style: TextStyle(
                                                color: Colors.black87)),
                                        children: [
                                          Padding(
                                              padding:
                                                  const EdgeInsets.fromLTRB(
                                                      12, 6, 12, 12),
                                              child: chipGroup(dietaryOptions,
                                                  selectedDietary))
                                        ]),
                                    ExpansionTile(
                                        title: const Text('Ethnicity',
                                            style: TextStyle(
                                                color: Colors.black87)),
                                        children: [
                                          Padding(
                                              padding:
                                                  const EdgeInsets.fromLTRB(
                                                      12, 6, 12, 12),
                                              child: chipGroup(cultureOptions,
                                                  selectedCulture))
                                        ]),

                                    // University tile (REPLACED: behaves like Country autocomplete + multi-select)
                                    ExpansionTile(
                                      title: const Text('University',
                                          style:
                                              TextStyle(color: Colors.black87)),
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12.0),
                                          child: CompositedTransformTarget(
                                            link: uniLayerLink,
                                            child: TextField(
                                              controller: universityController,
                                              focusNode: universityFocus,
                                              decoration: InputDecoration(
                                                hintText:
                                                    'Search universities...',
                                                isDense: true,
                                                filled: true,
                                                fillColor: Colors.grey[50],
                                                border: OutlineInputBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            6),
                                                    borderSide: BorderSide(
                                                        color:
                                                            Colors.grey[300]!)),
                                                suffixIcon: universityController
                                                        .text.isNotEmpty
                                                    ? IconButton(
                                                        icon: const Icon(
                                                            Icons.clear),
                                                        onPressed: () =>
                                                            setState(() {
                                                          universityController
                                                              .clear();
                                                        }),
                                                      )
                                                    : const Icon(Icons.search),
                                              ),
                                              onChanged: (_) => setState(() {}),
                                              onTap: () => setState(() {}),
                                            ),
                                          ),
                                        ),
                                        // university overlay suggestions (NEW)
                                        Builder(builder: (overlayCtx) {
                                          final input =
                                              universityController.text.trim();
                                          final matches = input.isEmpty
                                              ? const <String>[]
                                              : universityOptions
                                                  .where((u) => u
                                                      .toLowerCase()
                                                      .contains(
                                                          input.toLowerCase()))
                                                  .toList();
                                          if (!universityFocus.hasFocus ||
                                              matches.isEmpty)
                                            return const SizedBox.shrink();
                                          return CompositedTransformFollower(
                                            link: uniLayerLink,
                                            offset: const Offset(0, 48),
                                            showWhenUnlinked: false,
                                            child: Material(
                                              elevation: 6,
                                              color: Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                              child: ConstrainedBox(
                                                constraints: BoxConstraints(
                                                    maxHeight: 220,
                                                    minWidth: dialogW - 48,
                                                    maxWidth: dialogW - 48),
                                                child: ListView.builder(
                                                  padding: EdgeInsets.zero,
                                                  shrinkWrap: true,
                                                  itemCount: matches.length,
                                                  itemBuilder: (_, i) =>
                                                      InkWell(
                                                    onTap: () => setState(() {
                                                      final picked = matches[i];
                                                      // add if not already added (multi-select)
                                                      if (!selectedUniversities
                                                          .contains(picked))
                                                        selectedUniversities
                                                            .add(picked);
                                                      universityController
                                                          .clear();
                                                      universityFocus.unfocus();
                                                    }),
                                                    child: Container(
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                horizontal: 12,
                                                                vertical: 12),
                                                        child: Text(matches[i],
                                                            style: const TextStyle(
                                                                color: Colors
                                                                    .black87))),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          );
                                        }),
                                        const SizedBox(height: 8),
                                        Padding(
                                          padding: const EdgeInsets.only(
                                              left: 12, right: 12, bottom: 12),
                                          child: chipGroup(universityOptions,
                                              selectedUniversities),
                                        ),
                                      ],
                                    ),
                                    ExpansionTile(
                                        title: const Text('Assigned To',
                                            style: TextStyle(
                                                color: Colors.black87)),
                                        initiallyExpanded: false,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.fromLTRB(
                                                12, 6, 12, 12),
                                            child: Wrap(
                                              spacing: 8,
                                              runSpacing: 8,
                                              children: [
                                                // Unassigned chip
                                                FilterChip(
                                                  label:
                                                      const Text('Unassigned'),
                                                  selected: selectedAssignees
                                                      .contains('UNASSIGNED'),
                                                  onSelected: (v) {
                                                    setState(() {
                                                      if (v) {
                                                        selectedAssignees
                                                            .add('UNASSIGNED');
                                                      } else {
                                                        selectedAssignees
                                                            .remove(
                                                                'UNASSIGNED');
                                                      }
                                                    });
                                                  },
                                                  selectedColor: Colors.black87,
                                                  backgroundColor:
                                                      Colors.grey[100],
                                                  labelStyle: TextStyle(
                                                      color: selectedAssignees
                                                              .contains(
                                                                  'UNASSIGNED')
                                                          ? Colors.white
                                                          : Colors.black87),
                                                ),

                                                // dynamic chips for each assignee (Coach/Practitioner)
                                                ...dashboardProvider.assignees
                                                    .map((a) {
                                                  final label =
                                                      '${a.firstName} ${a.lastName}'
                                                              .trim()
                                                              .isNotEmpty
                                                          ? '${a.firstName} ${a.lastName}'
                                                          : (a.email ?? a.id);
                                                  final isSelected =
                                                      selectedAssignees
                                                          .contains(a.id);
                                                  return FilterChip(
                                                    label: Text(label),
                                                    avatar: a.picture != null &&
                                                            a.picture!
                                                                .isNotEmpty
                                                        ? CircleAvatar(
                                                            radius: 10,
                                                            backgroundImage:
                                                                NetworkImage(
                                                                    a.picture!))
                                                        : null,
                                                    selected: isSelected,
                                                    onSelected: (v) {
                                                      setState(() {
                                                        if (v) {
                                                          if (!selectedAssignees
                                                              .contains(a.id))
                                                            selectedAssignees
                                                                .add(a.id);
                                                        } else {
                                                          selectedAssignees
                                                              .remove(a.id);
                                                        }
                                                      });
                                                    },
                                                    selectedColor:
                                                        Colors.black87,
                                                    backgroundColor:
                                                        Colors.grey[100],
                                                    labelStyle: TextStyle(
                                                        color: isSelected
                                                            ? Colors.white
                                                            : Colors.black87),
                                                  );
                                                }).toList(),
                                              ],
                                            ),
                                          )
                                        ]),

                                    const SizedBox(height: 6),
                                  ]),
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
                                      selectedDietary.clear();
                                      selectedCulture.clear();
                                      selectedUniversities.clear();
                                      selectedCountry = null;
                                      occupationSearch = '';
                                      universityController.clear();
                                      countryController.clear();
                                      // unfocus to hide overlays
                                      countryFocus.unfocus();
                                      universityFocus.unfocus();
                                    });
                                    dashboardProvider.clearFilter();
                                    Navigator.of(ctx).pop();
                                  },
                                  child: Text('Clear All',
                                      style:
                                          TextStyle(color: Colors.grey[800])),
                                ),
                                const SizedBox(width: 8),
                                TextButton(
                                    onPressed: () => Navigator.of(ctx).pop(),
                                    child: Text('Cancel',
                                        style: TextStyle(
                                            color: Colors.grey[800]))),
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
                                          selectedDietary,
                                      selectedCultureFlags: selectedCulture,
                                      selectedUniversities:
                                          selectedUniversities,
                                      selectedAssignees: selectedAssignees,
                                    );
                                    Navigator.of(ctx).pop();
                                  },
                                  child: const Text('Apply Filter',
                                      style: TextStyle(color: Colors.white)),
                                ),
                              ]),
                        ]),
                  ),
                ),
              );
            });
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

  Widget _buildUserList(
      DashboardProvider dashboardProvider, BuildContext context) {
    double tableWidth = MediaQuery.of(context).size.width < 1024
        ? MediaQuery.of(context).size.width
        : MediaQuery.of(context).size.width * 0.82;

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

    final _hCtrl = ScrollController();
    final _vCtrl = ScrollController();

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
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Listener(
                  onPointerSignal: (ps) {
                    if (ps is PointerScrollEvent && _hCtrl.hasClients) {
                      final deltaY = ps.scrollDelta.dy;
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
                          headerCell('Engagement', expanded: true),
                          headerCell('Note', expanded: true),
                          headerCell('Assign To', expanded: true),
                          headerCell('Email', expanded: true),
                          headerCell('Birthdate', expanded: true),
                          headerCell('Reminder', expanded: true),
                          headerCell('Action',
                              expanded: true, align: TextAlign.center),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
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
                                bodyCell(
                                  _buildAssignDropdown(
                                      user, dashboardProvider, context),
                                  expanded: true,
                                ),

                                bodyCell(
                                    Text(user.email ?? '-',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis),
                                    expanded: true),

                                // Birthdate
                                bodyCell(Text(formatBirthdate(user.birthdate)),
                                    expanded: true),

                                // Reminder Note
                                bodyCell(
                                  Text(
                                    user.reminderNote != null &&
                                            user.reminderNote!.isNotEmpty
                                        ? user.reminderNote!
                                        : 'No Reminder',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  expanded: true,
                                ),

                                // Actions
                                bodyCell(
                                    Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          if (isBirthday)
                                            IconButton(
                                              tooltip: 'Send birthday wish',
                                              iconSize: 18,
                                              icon: const FaIcon(
                                                FontAwesomeIcons.birthdayCake,
                                                color: Colors.pinkAccent,
                                              ),
                                              onPressed: () =>
                                                  _showBirthdayWishDialog(
                                                      context, user),
                                            ),
                                          IconButton(
                                            icon: const Icon(
                                              Icons.event_note_outlined,
                                              color: Colors.blue,
                                            ),
                                            tooltip: 'Note & Follow-up',
                                            onPressed: () =>
                                                _onReminderFollowUp(user),
                                          ),
                                          IconButton(
                                              icon: FaIcon(
                                                FontAwesomeIcons.whatsapp,
                                                size: 18,
                                                color: user.phone != "" &&
                                                        user.phone != null
                                                    ? Colors.green
                                                    : Colors.grey,
                                              ),
                                              tooltip: 'Whatsapp',
                                              onPressed: user.phone != "" &&
                                                      user.phone != null
                                                  ? () => _openWhatsApp(
                                                      user.phone!,
                                                      'Hi ${user.firstName}, ...')
                                                  : null),
                                        ]),
                                    expanded: true)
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

  Widget _buildAssignDropdown(UserModel user,
      DashboardProvider dashboardProvider, BuildContext context) {
    if (dashboardProvider.assignees.isEmpty) {
      dashboardProvider.fetchAssignees();
    }

    // deduplicate by id to prevent DropdownButton assertion errors
    final seen = <String>{};
    final List<UserModel> assignees = dashboardProvider.assignees
        .where((a) => seen.add(a.id))
        .toList();
    final List<DropdownMenuItem<String>> items = [];

    items.add(const DropdownMenuItem<String>(
      value: '',
      child: Text(
        'Unassign',
        style: TextStyle(fontSize: 12),
      ),
    ));

    for (final a in assignees) {
      final label = '${a.firstName} ${a.lastName}'.trim().isNotEmpty
          ? '${a.firstName} ${a.lastName}'
          : (a.email ?? '');
      items.add(
        DropdownMenuItem<String>(
          value: a.id,
          child: Text(
            '$label (${a.role})',
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12),
          ),
        ),
      );
    }

    return DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        hint: const Text(
          "Assign To",
          style: TextStyle(fontSize: 12),
        ),
        isExpanded: true,
        value: user.assignTo ?? '',
        onChanged: (value) async {
          try {
            if (value == null || value.isEmpty) {
              await dashboardProvider.assignUserToAssignee(user.id, null);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Unassigned successfully')),
              );
            } else {
              final selected = assignees.firstWhere((a) => a.id == value);
              await dashboardProvider.assignUserToAssignee(user.id, selected);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                    content: Text(
                        'Assigned to ${selected.firstName} ${selected.lastName}')),
              );
            }
          } catch (e) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Failed to assign: $e')),
            );
          }
        },
        items: items,
      ),
    );
  }

  Future<void> _openWhatsApp(String phone, String message) async {
    final encoded = Uri.encodeComponent(message);
    final sanitizedPhone = phone.replaceAll(RegExp(r'\D'), '');
    final uri = Uri.parse('https://wa.me/$sanitizedPhone?text=$encoded');
    if (await canLaunchUrl(uri))
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    else
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open WhatsApp')));
  }

  void _openCalendar(
      DateTime followUpDate, String leadName, String? phone, String note) {
    final start = followUpDate
            .toUtc()
            .toIso8601String()
            .replaceAll('-', '')
            .replaceAll(':', '')
            .split('.')
            .first +
        'Z';
    final end = followUpDate
            .add(const Duration(hours: 1))
            .toUtc()
            .toIso8601String()
            .replaceAll('-', '')
            .replaceAll(':', '')
            .split('.')
            .first +
        'Z';
    final details = Uri.encodeComponent('Phone: $phone\n\nNote:\n$note');
    final url = Uri.parse(
      'https://calendar.google.com/calendar/r/eventedit'
      '?text=Follow+Up+with+${Uri.encodeComponent(leadName)}'
      '&dates=$start/$end'
      '&details=$details',
    );
    launchUrl(url, mode: LaunchMode.externalApplication);
  }

  Future<void> _onReminderFollowUp(UserModel user) async {
    final noteCtrl = TextEditingController(text: user.reminderNote ?? '');

    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Add Reminder for ${user.firstName} ${user.lastName}'),
        content: TextField(
          controller: noteCtrl,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'Reminder Note',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Save & Schedule'),
          ),
        ],
      ),
    );

    if (ok != true) return;
    final reminderText = noteCtrl.text.trim();
    if (reminderText.isEmpty) return;

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.id)
          .update({'reminderNote': reminderText});

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reminder saved successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving reminder: $e')),
      );
      return;
    }

    final now = DateTime.now();
    final followUpDate = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: DateTime(now.year + 2),
    );
    if (followUpDate == null) return;

    final followUpTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (followUpTime == null) return;

    final scheduledDate = DateTime(
      followUpDate.year,
      followUpDate.month,
      followUpDate.day,
      followUpTime.hour,
      followUpTime.minute,
    );

    _openCalendar(
      scheduledDate,
      '${user.firstName} ${user.lastName}',
      user.phone,
      reminderText,
    );
  }

  String formatBirthdate(dynamic birthdate) {
    if (birthdate == null) return '-';

    DateTime? date;

    try {
      if (birthdate is DateTime) {
        date = birthdate;
      } else if (birthdate is String) {
        final str = birthdate.trim();

        // Try ISO first
        try {
          date = DateTime.parse(str);
        } catch (_) {
          // Fallback formats (same as in _isBirthdayToday)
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
              date = DateFormat(f).parseStrict(str);
              if (date != null) break;
            } catch (_) {}
          }
        }
      }
    } catch (_) {
      return '-';
    }

    if (date == null) return '-';

    // Final display format → Month/Day/Year
    return DateFormat('MM/dd/yyyy').format(date);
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
