import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:gitfit_admin/notification/notification.dart';
import 'package:intl/intl.dart';

class UserDetailScreen extends StatefulWidget {
  final String userId;
  const UserDetailScreen({super.key, required this.userId});

  @override
  State<UserDetailScreen> createState() => _UserDetailScreenState();
}

class _UserDetailScreenState extends State<UserDetailScreen> {
  final legends = const {
    "Rockstar": Colors.purple,
    "Needs follow-up to next stage": Colors.orange,
    "Not started": Colors.blue,
    "Onboarding": Colors.green,
    "No engagement": Colors.red,
    "Completed": Colors.grey,
  };

  final statusOptions = const [
    "View Profile",
    "Send Follow-Up Email",
    "Schedule Zoom Invite",
    "Update Stage (Lead, Engaged, Billing)",
    "Add Note",
    "Mark as Billing Ready"
  ];

  bool _isSaving = false;

  Future<void> _updateUser(Map<String, dynamic> patch) async {
    try {
      setState(() => _isSaving = true);
      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.userId)
          .update(patch);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Updated')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: const Text('User Detail'),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(widget.userId)
            .snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snap.data!.exists) {
            return const Center(child: Text('User not found'));
          }

          final data = snap.data!.data() as Map<String, dynamic>;
          final firstName = data['firstName'] ?? '';
          final lastName  = data['lastName'] ?? '';
          final email     = data['email'] ?? '-';
          final phone     = data['phone'] ?? 'N/A';
          final picture   = (data['photoUrl'] ?? '') as String;
          final address   = data['city'] ?? 'Unknown';
          final birthday = formatBirthdate(data['birthdate']) ?? '-';
          final role = data['role'] ?? 'Unknown';
          String? universityName = data['universityName'];
          final streakWidget = FutureBuilder<DocumentSnapshot>(
            future: FirebaseFirestore.instance
                .collection('rewards')
                .doc(widget.userId)
                .get(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Text('Loading...');
              } else if (snapshot.hasError) {
                return const Text('Error');
              } else if (!snapshot.hasData || !snapshot.data!.exists) {
                return const Text('0');
              } else {
                final data = snapshot.data!.data() as Map<String, dynamic>;
                return Text('${data['streak'] ?? '0'}');
              }
            },
          );

          // Insurance
          final insuranceWidget = FutureBuilder<DocumentSnapshot>(
            future: FirebaseFirestore.instance
                .collection('userResponses')
                .doc(widget.userId)
                .get(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Text('Loading...');
              } else if (snapshot.hasError) {
                return const Text('Error');
              } else if (!snapshot.hasData || !snapshot.data!.exists) {
                return const Text('No Insurance');
              } else {
                final data = snapshot.data!.data() as Map<String, dynamic>;
                final personalInfo = data['personalInfo'];
                if (personalInfo is Map<String, dynamic>) {
                  return Text('${personalInfo['healthInsurance'] ?? 'No Insurance'}');
                }
                return const Text('No Insurance',);
              }
            },
          );

          final healthScore = FutureBuilder<DocumentSnapshot>(
            future: FirebaseFirestore.instance
                .collection('usercoins')
                .doc(widget.userId)
                .get(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Text('Loading...');
              } else if (snapshot.hasError) {
                return const Text('Error');
              } else if (!snapshot.hasData || !snapshot.data!.exists) {
                return const Text('0');
              } else {
                final data = snapshot.data!.data() as Map<String, dynamic>;
                final personalInfo = data['coins'].toString() ?? '0';
                return Text(personalInfo);
              }
            },
          );

          // Latest engagement + status from your arrays if present:
          String? latestLegend;
          if ((data['colorHistory'] is List) && (data['colorHistory'] as List).isNotEmpty) {
            final hist = List<Map<String, dynamic>>.from(data['colorHistory']);
            hist.sort((a, b) => ((b['timestamp'] as Timestamp?)?.toDate() ?? DateTime(2000))
                .compareTo((a['timestamp'] as Timestamp?)?.toDate() ?? DateTime(2000)));
            latestLegend = hist.first['label'] as String?;
          }

          String? lastSelectedAction;
          if ((data['notes'] is List) && (data['notes'] as List).isNotEmpty) {
            final notes = List<Map<String, dynamic>>.from(data['notes']);
            notes.sort((a, b) => ((b['timestamp'] as Timestamp?)?.toDate() ?? DateTime(2000))
                .compareTo((a['timestamp'] as Timestamp?)?.toDate() ?? DateTime(2000)));
            lastSelectedAction = notes.first['action'] as String?;
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // HEADER
                Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      radius: 26,
                      backgroundImage: NetworkImage(
                        picture.isNotEmpty
                            ? picture
                            : 'https://thumbs.dreamstime.com/b/d-icon-avatar-cartoon-character-man-businessman-business-suit-looking-camera-isolated-transparent-png-background-277029050.jpg',
                      ),
                    ),
                    title: Text('$firstName $lastName', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                    subtitle: Text(role, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                ),

                const SizedBox(height: 12),

                // SUMMARY (limited fields to avoid scroll)
                Row(
                  children: [
                    Expanded(child: _InfoCard(title: 'Email', child: Text(email))),
                    const SizedBox(width: 12),
                    Expanded(child: _InfoCard(title: 'Health Score', child: healthScore)),
                    const SizedBox(width: 12),
                    Expanded(child: _InfoCard(title: 'City', child: Text(address))),
                  ],
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(child: _InfoCard(title: 'Birthday', child: Text(birthday))),
                    const SizedBox(width: 12),
                    Expanded(child: _InfoCard(title: 'Insurance', child: insuranceWidget)),
                    const SizedBox(width: 12),
                    Expanded(child: _InfoCard(title: 'Streak', child: streakWidget)),
                  ],
                ),

                const SizedBox(height: 12,),

                // ENGAGEMENT & STATUS (editable)
                Row(
                  children: [
                    Expanded(
                      child: _EditableDropdownCard(
                        title: 'Engagement',
                        value: latestLegend,
                        items: legends.keys.toList(),
                        itemBuilder: (v) => Row(
                          children: [
                            CircleAvatar(radius: 6, backgroundColor: legends[v]!),
                            const SizedBox(width: 6),
                            Flexible(child: Text(v, overflow: TextOverflow.ellipsis)),
                          ],
                        ),
                        onChanged: (val) async {
                          final color = legends[val]!;
                          final newEntry = {
                            'label': val,
                            'color': '#${color.value.toRadixString(16).padLeft(8, '0')}',
                            'timestamp': Timestamp.now(),
                          };
                          await _updateUser({
                            'colorHistory': FieldValue.arrayUnion([newEntry]),
                          });
                          // final notificationService = NotificationService();
                          // await notificationService.sendTaskNotification(
                          //   userId: widget.userId,
                          //   title: 'New Engagement has been set by Admin',
                          //   body: '$val engagement has been assigned to you',
                          //   taskId: '',
                          //   senderId: FirebaseAuth.instance.currentUser!.uid,
                          //   senderType: 'admin',
                          // );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _EditableDropdownCard(
                        title: 'Status',
                        value: lastSelectedAction,
                        items: statusOptions,
                        onChanged: (val) async {
                          final newNote = {
                            'note': 'Status updated from detail screen',
                            'action': val,
                            'timestamp': Timestamp.now(),
                          };
                          await _updateUser({'notes': FieldValue.arrayUnion([newNote])});
                          // final notificationService = NotificationService();
                          // await notificationService.sendTaskNotification(
                          //   userId: widget.userId,
                          //   title: 'New Status updated by Admin',
                          //   body: '$val',
                          //   taskId: '',
                          //   senderId: FirebaseAuth.instance.currentUser!.uid,
                          //   senderType: 'admin',
                          // );
                        },
                      ),
                    ),
                    if(universityName != null && universityName.isNotEmpty)
                      Expanded(child: _InfoCard(title: 'University Name', child: Text(universityName))),
                  ],
                ),
                const SizedBox(height: 12,),
                Row(
                  children: [
                    Expanded(child: _InfoCard(title: 'Phone', child: Text(phone))),
                    if(universityName != null && universityName.isNotEmpty)
                      Expanded(child: _InfoCard(title: 'University Name', child: Text(universityName))),
                  ],
                ),
                const SizedBox(height: 12),

                // NOTES (latest only + view all)
                _NotesCompact(
                  notes: List<Map<String, dynamic>>.from((data['notes'] ?? []) as List),
                  onAdd: (text) async {
                    final newNote = {
                      'note': text,
                      'action': 'Add Note',
                      'timestamp': Timestamp.now(),
                    };
                    await _updateUser({'notes': FieldValue.arrayUnion([newNote])});
                    // final notificationService = NotificationService();
                    // await notificationService.sendTaskNotification(
                    //   userId: widget.userId,
                    //   title: 'New message by Admin',
                    //   body: '$text',
                    //   taskId: '',
                    //   senderId: FirebaseAuth.instance.currentUser!.uid,
                    //   senderType: 'admin',
                    // );
                  },
                  onViewAll: () {
                    showDialog(
                      context: context,
                      builder: (_) => _AllNotesDialog(notes: List<Map<String, dynamic>>.from((data['notes'] ?? []) as List)),
                    );
                  },
                ),

                const SizedBox(height: 12),

                // QUICK ACTIONS
                Row(
                  children: [
                    Expanded(
                      child: _ActionCard(
                        icon: Icons.schedule,
                        title: 'Availability',
                        subtitle: 'View weekly slots',
                        onTap: () => _openAvailability(context, widget.userId),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ActionCard(
                        icon: Icons.group_outlined,
                        title: 'Referrals',
                        subtitle: 'View referred users',
                        onTap: () => _openReferrals(context, widget.userId),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _openAvailability(BuildContext context, String userId) async {
    // reuse your _showAvailabilityPopup logic (or navigate to a small screen)
    final doc = await FirebaseFirestore.instance.collection('userAvailability').doc(userId).get();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Availability'),
        content: Text(doc.exists ? (doc.data()?['notes'] ?? 'No notes') : 'Not set'),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
      ),
    );
  }

  Future<void> _openReferrals(BuildContext context, String userId) async {
    final q = await FirebaseFirestore.instance.collection('users').where('referredBy', isEqualTo: userId).get();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Total Referrals: ${q.docs.length}'),
        content: SizedBox(
          width: 420,
          child: ListView(
            shrinkWrap: true,
            children: q.docs.map((d) {
              final name = "${d['firstName'] ?? ''} ${d['lastName'] ?? ''}".trim();
              return ListTile(title: Text(name.isEmpty ? 'Unknown' : name), subtitle: Text(d['email'] ?? ''));
            }).toList(),
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final Widget child;
  const _InfoCard({required this.title, required this.child});
  @override
  Widget build(BuildContext context) {
    return Card(

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 6),
          child,
        ]),
      ),
    );
  }
}

class _EditableDropdownCard extends StatelessWidget {
  final String title;
  final String? value;
  final List<String> items;
  final Widget Function(String)? itemBuilder;
  final ValueChanged<String?> onChanged;
  const _EditableDropdownCard({
    required this.title,
    required this.value,
    required this.items,
    required this.onChanged,
    this.itemBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        dense: true,
        title: Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        subtitle: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            isExpanded: true,
            value: value,
            hint: const Text('Select', style: TextStyle(fontSize: 12)),
            items: items.map((e) {
              final child = itemBuilder != null ? itemBuilder!(e) : Text(e, overflow: TextOverflow.ellipsis);
              return DropdownMenuItem<String>(value: e, child: child);
            }).toList(),
            onChanged: onChanged,
          ),
        ),
      ),
    );
  }
}

class _NotesCompact extends StatefulWidget {
  final List<Map<String, dynamic>> notes;
  final Future<void> Function(String text) onAdd;
  final VoidCallback onViewAll;
  const _NotesCompact({required this.notes, required this.onAdd, required this.onViewAll});
  @override
  State<_NotesCompact> createState() => _NotesCompactState();
}

class _NotesCompactState extends State<_NotesCompact> {
  final _c = TextEditingController();
  bool _sending = false;

  @override
  Widget build(BuildContext context) {
    widget.notes.sort((a, b) => ((b['timestamp'] as Timestamp?)?.toDate() ?? DateTime(2000))
        .compareTo((a['timestamp'] as Timestamp?)?.toDate() ?? DateTime(2000)));
    final latest = widget.notes.isNotEmpty ? widget.notes.first : null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(
            children: [
              const Text('Notes', style: TextStyle(fontWeight: FontWeight.w600)),
              const Spacer(),
              TextButton(onPressed: widget.onViewAll, child: const Text('View all'))
            ],
          ),
          if (latest != null) ...[
            Text(latest['note'] ?? '', maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 8),
          ] else const Text('No notes yet'),
          Row(
            children: [
              Expanded(child: TextField(controller: _c, decoration: const InputDecoration(hintText: 'Add a note'))),
              const SizedBox(width: 8),
              _sending
                  ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
                  : IconButton(
                icon: const Icon(Icons.send),
                onPressed: () async {
                  if (_c.text.trim().isEmpty) return;
                  setState(() => _sending = true);
                  await widget.onAdd(_c.text.trim());
                  _c.clear();
                  if (mounted) setState(() => _sending = false);
                },
              ),
            ],
          ),
        ]),
      ),
    );
  }
}

class _AllNotesDialog extends StatelessWidget {
  final List<Map<String, dynamic>> notes;
  const _AllNotesDialog({required this.notes});
  @override
  Widget build(BuildContext context) {
    notes.sort((a, b) => ((b['timestamp'] as Timestamp?)?.toDate() ?? DateTime(2000))
        .compareTo((a['timestamp'] as Timestamp?)?.toDate() ?? DateTime(2000)));
    return AlertDialog(
      title: const Text('All Notes'),
      content: SizedBox(
        width: 480,
        child: ListView(
          shrinkWrap: true,
          children: notes.map((n) {
            final ts = (n['timestamp'] as Timestamp?)?.toDate();
            return ListTile(
              title: Text(n['note'] ?? ''),
              subtitle: Text(n['action'] ?? ''),
              trailing: Text(ts?.toString() ?? '', style: const TextStyle(fontSize: 12)),
            );
          }).toList(),
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;
  const _ActionCard({required this.icon, required this.title, required this.subtitle, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        onTap: onTap,
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
