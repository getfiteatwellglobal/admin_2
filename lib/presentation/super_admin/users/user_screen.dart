import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gitfit_admin/model/user_model.dart';
import 'package:gitfit_admin/presentation/super_admin/dashboard/dashboard_provider.dart';
import 'package:gitfit_admin/presentation/super_admin/users/users_details_screen.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart'; // Add shimmer package for loading animation

class DesktopScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.stylus,
    PointerDeviceKind.trackpad,
  };
}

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

  Widget _buildUserDetailPopup(UserModel user, context) {
    return AlertDialog(
      title: Row(
        children: [
          CircleAvatar(
            backgroundImage: user.picture != null
                ? NetworkImage(user.picture!)
                : NetworkImage('https://thumbs.dreamstime.com/b/d-icon-avatar-cartoon-character-man-businessman-business-suit-looking-camera-isolated-transparent-png-background-277029050.jpg'),
            radius: 25,
          ),
          const SizedBox(width: 12),
          Text('${user.firstName} ${user.lastName}'),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow("Email", user.email),
            _buildDetailRow("Phone", user.phone ?? "N/A"),
            _buildDetailRow("Role", user.role),
            _buildDetailRow("Birthdate", user.birthdate ?? "N/A"),
            _buildDetailRow("Gender", user.gender ?? "N/A"),
            _buildDetailRow(
                "Height", user.height != null ? "${user.height} cm" : "N/A"),
            _buildDetailRow(
                "Weight", user.weight != null ? "${user.weight} kg" : "N/A"),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Close"),
        )
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("$label: ",
              style: const TextStyle(
                  fontWeight: FontWeight.bold, color: Colors.grey)),
          Expanded(
            child: Text(value, style: const TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }

  IconButton filterPopup(
      BuildContext context, DashboardProvider dashboardProvider) {
    List<String> selectedRoles = [];
    List<String> selectedStatuses = [];
    List<String> selectedEngagements = [];

    final roleOptions = allRoles;
    final statusOptions = [
      "View Profile",
      "Send Follow-Up Email",
      "Schedule Zoom Invite",
      "Update Stage (Lead, Engaged, Billing)",
      "Add Note",
      "Mark as Billing Ready"
    ];
    final engagementOptions = [
      "Rockstar",
      "Needs follow-up to next stage",
      "Not started",
      "Onboarding",
      "No engagement",
      "Completed"
    ];

    return IconButton(
      onPressed: () async {
        await showDialog(
          context: context,
          builder: (context) {
            return StatefulBuilder(
              builder: (context, setState) {
                return AlertDialog(
                  title: Row(
                    children: const [
                      Icon(Icons.filter_alt_outlined),
                      SizedBox(width: 8),
                      Text("Filter Users"),
                    ],
                  ),
                  content: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        const Text("Filter by Role", style: TextStyle(fontWeight: FontWeight.bold)),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: roleOptions.map((role) {
                            final selected = selectedRoles.contains(role);
                            return FilterChip(
                              label: Text(role),
                              selected: selected,
                              onSelected: (val) {
                                setState(() {
                                  val ? selectedRoles.add(role) : selectedRoles.remove(role);
                                });
                              },
                            );
                          }).toList(),
                        ),
                        const Divider(height: 24),
                        const Text("Filter by Status", style: TextStyle(fontWeight: FontWeight.bold)),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: statusOptions.map((status) {
                            final selected = selectedStatuses.contains(status);
                            return FilterChip(
                              label: Text(status),
                              selected: selected,
                              onSelected: (val) {
                                setState(() {
                                  val ? selectedStatuses.add(status) : selectedStatuses.remove(status);
                                });
                              },
                            );
                          }).toList(),
                        ),
                        const Divider(height: 24),
                        const Text("Filter by Engagement", style: TextStyle(fontWeight: FontWeight.bold)),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: engagementOptions.map((engagement) {
                            final selected = selectedEngagements.contains(engagement);
                            return FilterChip(
                              label: Text(engagement),
                              selected: selected,
                              onSelected: (val) {
                                setState(() {
                                  val
                                      ? selectedEngagements.add(engagement)
                                      : selectedEngagements.remove(engagement);
                                });
                              },
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  actionsPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  actions: [
                    TextButton(
                      onPressed: () {
                        setState(() {
                          selectedRoles.clear();
                          selectedStatuses.clear();
                          selectedEngagements.clear();
                        });
                        dashboardProvider.clearFilter();
                        Navigator.pop(context);
                      },
                      child: const Text("Clear All"),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Cancel"),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        dashboardProvider.filterUsers(
                          selectedRoles: selectedRoles,
                          selectedStatuses: selectedStatuses,
                          selectedEngagements: selectedEngagements,
                        );
                        Navigator.pop(context);
                      },
                      child: const Text("Apply Filter"),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
      icon: const Icon(Icons.filter_alt_outlined),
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

  Widget _buildUserList(DashboardProvider dashboardProvider, BuildContext context) {
    double tableWidth = MediaQuery.of(context).size.width < 1024 ? MediaQuery.of(context).size.width : MediaQuery.of(context).size.width * 0.75;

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

    // NOTE: In production, hoist these to your State to avoid re-creating on rebuilds.
    final _hCtrl = ScrollController(); // shared horizontal controller (header + body)
    final _vCtrl = ScrollController(); // vertical controller for body list
    final _focusNode = FocusNode();

    Widget headerCell(String label, {double? width, bool expanded = false, TextAlign align = TextAlign.left}) {
      final text = Text(label.toUpperCase(), style: headerStyle, textAlign: align, overflow: TextOverflow.ellipsis);
      if (expanded) return Expanded(child: text);
      if (width != null) return SizedBox(width: width, child: text);
      return Expanded(child: text);
    }

    Widget bodyCell(Widget child, {double? width, bool expanded = false, TextAlign align = TextAlign.left}) {
      final content = DefaultTextStyle.merge(
        style: cellStyle,
        child: Align(
          alignment: align == TextAlign.right ? Alignment.centerRight : Alignment.centerLeft,
          child: child,
        ),
      );
      if (expanded) return Expanded(child: content);
      if (width != null) return SizedBox(width: width, child: content);
      return Expanded(child: content);
    }

    return Padding(
      padding: const EdgeInsets.all(12),
      child: ScrollConfiguration(
        behavior: DesktopScrollBehavior().copyWith(overscroll: false),
        child: Focus(
          focusNode: _focusNode,
          autofocus: true,
          child: Shortcuts(
            shortcuts: <LogicalKeySet, Intent>{
              LogicalKeySet(LogicalKeyboardKey.arrowLeft): ScrollIntent(direction: AxisDirection.left),
              LogicalKeySet(LogicalKeyboardKey.arrowRight): ScrollIntent(direction: AxisDirection.right),
              LogicalKeySet(LogicalKeyboardKey.pageUp): ScrollIntent(direction: AxisDirection.left),
              LogicalKeySet(LogicalKeyboardKey.pageDown): ScrollIntent(direction: AxisDirection.right),
              LogicalKeySet(LogicalKeyboardKey.home): ScrollIntent(direction: AxisDirection.up),
              LogicalKeySet(LogicalKeyboardKey.end): ScrollIntent(direction: AxisDirection.down),
            },
            child: Actions(
              actions: <Type, Action<Intent>>{
                ScrollIntent: CallbackAction<ScrollIntent>(onInvoke: (intent) {
                  const step = 200.0;
                  final dir = intent.direction;
                  double target = _hCtrl.offset;
                  if (dir == AxisDirection.left)  target -= step;
                  if (dir == AxisDirection.right) target += step;
                  if (dir == AxisDirection.up)    target = 0; // Home
                  if (dir == AxisDirection.down)  target = _hCtrl.position.maxScrollExtent; // End
                  target = target.clamp(0.0, _hCtrl.position.maxScrollExtent);
                  _hCtrl.animateTo(target, duration: const Duration(milliseconds: 150), curve: Curves.easeOut);
                  return null;
                }),
              },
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
                              final deltaY = ps.scrollDelta.dy; // vertical wheel on header
                              final target = (_hCtrl.offset + deltaY)
                                  .clamp(0.0, _hCtrl.position.maxScrollExtent);
                              _hCtrl.jumpTo(target);
                            }
                          },
                          child: Container(
                            width: tableWidth,
                            color: Colors.black,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            child: InkWell(
                              onTap: (){
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => UserDetailScreen(userId: dashboardProvider.currentUser!.id),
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
                            separatorBuilder: (_, __) => const Divider(height: 1, color: Colors.black12),
                            itemBuilder: (context, index) {
                              final user = dashboardProvider.filteredUsers[index];
                              final rowBg = index.isEven ? Colors.white : const Color(0xFFF7F7F7);

                              return Material(
                                color: rowBg,
                                child: InkWell(
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => UserDetailScreen(userId: user.id),
                                      ),
                                    );
                                  },
                                  hoverColor: Colors.black.withOpacity(0.035),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                    child: Row(
                                      children: [
                                        // Avatar
                                        CircleAvatar(
                                          radius: 20,
                                          backgroundColor: Colors.black12,
                                          backgroundImage: (user.picture != null && user.picture!.isNotEmpty)
                                              ? NetworkImage(user.picture!)
                                              : const NetworkImage('https://thumbs.dreamstime.com/b/d-icon-avatar-cartoon-character-man-businessman-business-suit-looking-camera-isolated-transparent-png-background-277029050.jpg'),
                                        ),
                                        const SizedBox(width: 12),

                                        // Name
                                        bodyCell(
                                          Text('${user.firstName} ${user.lastName}', maxLines: 1, overflow: TextOverflow.ellipsis),
                                          expanded: true,
                                        ),

                                        // Status (Dropdown)
                                        bodyCell(_buildStatusDropdown(user, context), expanded: true),

                                        // Engagement (Legend Dropdown)
                                        bodyCell(buildLegendDropdown(user), expanded: true),

                                        // Note
                                        bodyCell(
                                          GestureDetector(
                                            onTap: () {
                                              final hasNotes = user.notes != null && user.notes!.isNotEmpty;
                                              if (hasNotes) _showAllNotesPopup(context, user.notes!);
                                            },
                                            child: Text(
                                              (user.notes != null && user.notes!.isNotEmpty)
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
                                        bodyCell(Text(user.email ?? '-', maxLines: 1, overflow: TextOverflow.ellipsis), expanded: true),

                                        // Birthdate
                                        bodyCell(Text(user.birthdate ?? '-'), expanded: true),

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
            ),
          ),
        ),
      ),
    );
  }

  void _showReferredUsers(BuildContext context, String userId) async {
    final querySnapshot = await FirebaseFirestore.instance
        .collection('users')
        .where('referredBy', isEqualTo: userId)
        .get();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Total Referrals: ${querySnapshot.docs.length}'),
          content: SizedBox(
            width: double.maxFinite,
            child: querySnapshot.docs.isEmpty
                ? const Center(
                    child: Text('No referrals found.'),
                  )
                : ListView.builder(
                    itemCount: querySnapshot.docs.length,
                    shrinkWrap: true,
                    itemBuilder: (context, index) {
                      final doc = querySnapshot.docs[index];
                      final name =
                          "${doc['firstName'] ?? ''} ${doc['lastName'] ?? ''}";
                      final email = doc['email'] ?? '';
                      return Card(
                        // color: Colors.white,
                        child: ListTile(
                          title: Text(name),
                          subtitle: Text(email),
                        ),
                      );
                    },
                  ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'))
          ],
        );
      },
    );
  }

  void _showAvailabilityPopup(BuildContext context, String userId) async {
    final doc = await FirebaseFirestore.instance
        .collection('userAvailability')
        .doc(userId)
        .get();

    if (!doc.exists || doc.data() == null) {
      _showDialog(context, 'Availability', 'User has not set availability yet');
      return;
    }

    final data = doc.data()!;
    final notes = data['notes'] ?? 'No Notes';
    final synced = data['syncedCalender'] == true ? 'Yes' : 'No';
    final weeklyAvailability =
        data['weeklyAvailability'] as Map<String, dynamic>? ?? {};

    _showDialog(context, 'Availability', '''
    📝 Notes : $notes
    📅 Synced Calender : $synced
    🕒 Weekly Availability : 
      ${weeklyAvailability.entries.map((e) {
      final day = e.key;
      final slots = (e.value as List).join(',');
      return '* $day: $slots';
    }).join('\n')}
    ''');
  }

  void _showDialog(BuildContext context, String title, String content) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(title),
          content: SingleChildScrollView(
            child: Text(
              content,
              textAlign: TextAlign.start,
              style: TextStyle(
                  fontSize: 16, height: 1.4, fontWeight: FontWeight.w600),
            ),
          ),
          actions: [
            TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: Text('Close'))
          ],
        );
      },
    );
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
        hint: const Text("Select Action", style: TextStyle(fontSize: 12),),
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
            child: Text(action, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12),),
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
        hint: const Text("Engagement", style: TextStyle(fontSize: 12),),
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
                Expanded(child: Text(entry.key, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, overflow: TextOverflow.ellipsis),)),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
