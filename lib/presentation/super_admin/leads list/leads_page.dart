import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gitfit_admin/model/user_model.dart';
import 'package:gitfit_admin/presentation/super_admin/leads%20list/leads_model.dart';
import 'package:gitfit_admin/presentation/super_admin/leads%20list/leads_provider.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class LeadsPage extends StatefulWidget {
  const LeadsPage({Key? key}) : super(key: key);

  @override
  State<LeadsPage> createState() => _LeadsPageState();
}

class _LeadsPageState extends State<LeadsPage> {
  final TextEditingController _searchCtrl = TextEditingController();
  final TextEditingController _locationCtrl = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final Set<String> _selectedIds = {};

  final _dateFmt = DateFormat('MMM d, y');

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _locationCtrl.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final prov = context.read<LeadsProvider>();
    if (!_scrollController.hasClients) return;
    final pos = _scroll_controller_position(_scrollController);
    if (pos.pixels >= pos.maxScrollExtent - 200) {
      if (!prov.isLoading && prov.hasMore) prov.loadNextPage();
    }
  }

  ScrollPosition _scroll_controller_position(ScrollController controller) {
    return controller.position;
  }

  Future<void> _pickDateRange(BuildContext context, LeadsProvider prov) async {
    final now = DateTime.now();
    final initial = DateTimeRange(
      start: prov.selectedDateFrom ?? now.subtract(const Duration(days: 30)),
      end: prov.selectedDateTo ?? now,
    );
    final picked = await showDateRangePicker(
      context: context,
      initialDateRange: initial,
      firstDate: DateTime(2020),
      lastDate: now,
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: Colors.black, onPrimary: Colors.white),
        ),
        child: child!,
      ),
    );
    if (picked != null) prov.setDateRange(picked.start, picked.end);
  }

  Future<void> _openWhatsApp(String phone, String message) async {
    final encoded = Uri.encodeComponent(message);
    final sanitizedPhone = phone.replaceAll(RegExp(r'\D'), '');
    final uri = Uri.parse('https://wa.me/$sanitizedPhone?text=$encoded');
    if (await canLaunchUrl(uri))
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    else
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open WhatsApp')));
  }

  void _openCalendar(DateTime followUpDate, String leadName, String phone, String note) {
    final start = followUpDate.toUtc().toIso8601String().replaceAll('-', '').replaceAll(':', '').split('.').first + 'Z';
    final end = followUpDate.add(const Duration(hours: 1)).toUtc().toIso8601String().replaceAll('-', '').replaceAll(':', '').split('.').first + 'Z';
    final details = Uri.encodeComponent('Phone: $phone\n\nNote:\n$note');
    final url = Uri.parse(
      'https://calendar.google.com/calendar/r/eventedit'
          '?text=Follow+Up+with+${Uri.encodeComponent(leadName)}'
          '&dates=$start/$end'
          '&details=$details',
    );
    launchUrl(url, mode: LaunchMode.externalApplication);
  }

  Future<void> _onNoteFollowUp(Lead lead) async {
    final prov = context.read<LeadsProvider>();
    final noteCtrl = TextEditingController(text: lead.note);

    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Follow-Up: ${lead.firstName} ${lead.lastName}'),
        content: TextField(
          controller: noteCtrl,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'Note (will appear in calendar)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Save & Schedule')),
        ],
      ),
    );

    if (ok != true) return;

    final followUpNote = noteCtrl.text.trim();
    await prov.updateLeadNote(lead.id, followUpNote);

    final now = DateTime.now();
    final followUpDate = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: DateTime(now.year + 2),
    );
    if (followUpDate == null) return;

    final followUpTime = await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (followUpTime == null) return;

    final scheduledDate = DateTime(followUpDate.year, followUpDate.month, followUpDate.day, followUpTime.hour, followUpTime.minute);
    _openCalendar(scheduledDate, '${lead.firstName} ${lead.lastName}', lead.phone, followUpNote);
  }

  Future<void> _showAddLeadDialog() async {
    final prov = context.read<LeadsProvider>();

    // controllers
    final firstNameCtrl = TextEditingController();
    final lastNameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final cityCtrl = TextEditingController();
    final stateCtrl = TextEditingController();
    final sourceCtrl = TextEditingController();
    final campaignCtrl = TextEditingController();
    final noteCtrl = TextEditingController();

    final formKey = GlobalKey<FormState>();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        // use StatefulBuilder so we can show loading / live checks inside sheet
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: StatefulBuilder(builder: (context, setState) {
            bool isSaving = false;
            bool autoDetectingUser = false;
            bool isExistingUser = false;

            // helper: validate phone (simple)
            bool _isPhoneValid(String p) {
              final s = p.replaceAll(RegExp(r'\s+|-|\(|\)|\+'), '');
              return s.length >= 7 && RegExp(r'^[0-9]+$').hasMatch(s);
            }

            // helper: validate email (simple)
            bool _isEmailValid(String e) {
              return e.isEmpty || RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(e);
            }

            // UI contents
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // drag handle
                    Container(width: 48, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
                    const SizedBox(height: 12),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      const Text('Add new lead', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                      IconButton(onPressed: () => Navigator.of(ctx).pop(), icon: const Icon(Icons.close))
                    ]),
                    const SizedBox(height: 6),
                    const Divider(),
                    const SizedBox(height: 6),

                    Form(
                      key: formKey,
                      child: Column(
                        children: [
                          Row(children: [
                            Expanded(
                              child: TextFormField(
                                controller: firstNameCtrl,
                                textCapitalization: TextCapitalization.words,
                                decoration: const InputDecoration(labelText: 'First name', hintText: 'John'),
                                validator: (v) => (v == null || v.trim().isEmpty) ? 'First name required' : null,
                              ),
                            ),
                            const SizedBox(width: 10),
                            SizedBox(
                              width: 120,
                              child: TextFormField(
                                controller: lastNameCtrl,
                                textCapitalization: TextCapitalization.words,
                                decoration: const InputDecoration(labelText: 'Last name', hintText: 'Doe'),
                              ),
                            ),
                          ]),

                          const SizedBox(height: 12),

                          Row(children: [
                            Expanded(
                              child: TextFormField(
                                controller: emailCtrl,
                                keyboardType: TextInputType.emailAddress,
                                decoration: const InputDecoration(labelText: 'Email', hintText: 'name@example.com'),
                                validator: (v) {
                                  if (v == null || v.trim().isEmpty) return null; // optional
                                  return _isEmailValid(v.trim()) ? null : 'Invalid email';
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            SizedBox(
                              width: 140,
                              child: TextFormField(
                                controller: phoneCtrl,
                                keyboardType: TextInputType.phone,
                                decoration: const InputDecoration(labelText: 'Phone', hintText: '+91 98765 43210'),
                                validator: (v) {
                                  if (v == null || v.trim().isEmpty) return null; // optional
                                  return _isPhoneValid(v.trim()) ? null : 'Invalid phone';
                                },
                              ),
                            )
                          ]),

                          const SizedBox(height: 12),

                          Row(children: [
                            Expanded(child: TextFormField(controller: cityCtrl, decoration: const InputDecoration(labelText: 'City'))),
                            const SizedBox(width: 10),
                            SizedBox(width: 140, child: TextFormField(controller: stateCtrl, decoration: const InputDecoration(labelText: 'State'))),
                          ]),

                          const SizedBox(height: 12),

                          // Source: either pick from known sources or free text
                          Row(children: [
                            Expanded(
                              flex: 2,
                              child: InputDecorator(
                                decoration: const InputDecoration(labelText: 'Source (choose or type)'),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    isExpanded: true,
                                    hint: const Text('Select source'),
                                    value: prov.sources.length > 1 && prov.sources[1] == sourceCtrl.text.trim() ? prov.sources[1] : null,
                                    items: prov.sources.where((s) => s != 'All').map((s) {
                                      return DropdownMenuItem(value: s, child: Text(s));
                                    }).toList(),
                                    onChanged: (v) {
                                      if (v != null) {
                                        sourceCtrl.text = v;
                                        setState(() {});
                                      }
                                    },
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextFormField(controller: sourceCtrl, decoration: const InputDecoration(labelText: 'Or type source')),
                            ),
                          ]),

                          const SizedBox(height: 12),

                          TextFormField(controller: campaignCtrl, decoration: const InputDecoration(labelText: 'Campaign (optional)')),

                          const SizedBox(height: 12),

                          TextFormField(
                            controller: noteCtrl,
                            decoration: const InputDecoration(labelText: 'Note (optional)', alignLabelWithHint: true),
                            maxLines: 3,
                          ),

                          const SizedBox(height: 12),

                          const SizedBox(height: 16),

                          // Actions row
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: isSaving ? null : () => Navigator.of(ctx).pop(),
                                  child: const Padding(padding: EdgeInsets.symmetric(vertical: 14), child: Text('Cancel')),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: isSaving
                                      ? null
                                      : () async {
                                    // validate
                                    if (!formKey.currentState!.validate()) return;

                                    setState(() => isSaving = true);
                                    try {
                                      // call provider addLead (assumes that method exists)
                                      final newLead = await prov.addLead(
                                        firstName: firstNameCtrl.text.trim(),
                                        lastName: lastNameCtrl.text.trim(),
                                        email: emailCtrl.text.trim().toLowerCase(),
                                        phone: phoneCtrl.text.trim(),
                                        city: cityCtrl.text.trim(),
                                        state: stateCtrl.text.trim(),
                                        source: sourceCtrl.text.trim(),
                                        campaign: campaignCtrl.text.trim(),
                                        note: noteCtrl.text.trim(),
                                      );

                                      // immediate feedback then close
                                      if (mounted) {
                                        Navigator.of(ctx).pop();
                                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Added: ${newLead.firstName} ${newLead.lastName}')));
                                      }
                                    } catch (e) {
                                      // show error inline
                                      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to add lead: $e')));
                                    } finally {
                                      if (mounted) setState(() => isSaving = false);
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                                  child: isSaving ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Colors.white))) : const Text('Add lead'),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _wideRow(Lead lead, LeadsProvider prov) {
    final isSelected = _selectedIds.contains(lead.id);

    String _cell(String? v) => (v == null || v.isEmpty) ? '-' : v;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.grey.shade200))),
      child: Row(children: [
        SizedBox(
          width: 36,
          child: Checkbox(
            value: isSelected,
            onChanged: (v) => setState(() => v! ? _selectedIds.add(lead.id) : _selectedIds.remove(lead.id)),
          ),
        ),
        Expanded(flex: 2, child: Text('${lead.firstName} ${lead.lastName}', style: const TextStyle(fontWeight: FontWeight.w600))),
        Expanded(child: Text(_dateFmt.format(lead.createdAt.toLocal()), style: const TextStyle(fontSize: 12))),
        Expanded(flex: 2, child: Text(_cell(lead.phone))),
        Expanded(flex: 2, child: SelectableText(lead.email.isEmpty ? '-' : lead.email)),
        Expanded(child: Text(_cell(lead.city), overflow: TextOverflow.ellipsis)),
        Expanded(child: Text(_cell(lead.state), overflow: TextOverflow.ellipsis)),
        Expanded(child: Text(_cell(lead.university), overflow: TextOverflow.ellipsis)),
        Expanded(child: Text(_cell(lead.school), overflow: TextOverflow.ellipsis)),
        Expanded(child: Text(_cell(lead.company), overflow: TextOverflow.ellipsis)),
        Expanded(child: Text(_cell(lead.source), overflow: TextOverflow.ellipsis)),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: lead.isUser ? Colors.green : Colors.red),
                color: lead.isUser ? Colors.green.shade50 : Colors.red.shade50),
            child: Center(child: Text(lead.isUser ? 'Yes' : 'No', style: TextStyle(fontSize: 12, color: lead.isUser ? Colors.green : Colors.red))),
          ),
        ),
        Expanded(
          child: Text(
            lead.assignedName != null && lead.assignedName!.isNotEmpty
                ? lead.assignedName!
                : context.read<LeadsProvider>().getCoachNameById(lead.assignedTo),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Expanded(
          flex: 2,
          child: lead.note.isNotEmpty
              ? Text(lead.note, maxLines: 1, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis, style: const TextStyle(fontStyle: FontStyle.italic))
              : Center(child: Text('No note', style: TextStyle(color: Colors.grey.shade600))),
        ),
        SizedBox(
          width: 120,
          child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            IconButton(icon: const Icon(Icons.event_note_outlined, color: Colors.blue), tooltip: 'Note & Follow-up', onPressed: () => _onNoteFollowUp(lead)),
            IconButton(icon: const FaIcon(FontAwesomeIcons.whatsapp, size: 18, color: Colors.green), tooltip: 'WhatsApp', onPressed: () => _openWhatsApp(lead.phone, 'Hi ${lead.firstName}, ...')),
            IconButton(icon: const Icon(Icons.delete_outline, color: Colors.redAccent), tooltip: 'Delete', onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (c) => AlertDialog(
                  title: const Text('Confirm delete'),
                  content: const Text('Delete this lead?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
                    TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Delete')),
                  ],
                ),
              );
              if (ok == true) await prov.deleteLead(lead.id);
            }),
          ]),
        ),
      ]),
    );
  }

  Widget _compactCard(Lead lead) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('${lead.firstName} ${lead.lastName}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            Text('${lead.createdAt.toLocal()}'.split('.')[0], style: const TextStyle(fontSize: 12)),
          ]),
          const SizedBox(height: 8),
          Text('Phone: ${lead.phone}'),
          const SizedBox(height: 4),
          SelectableText('Email: ${lead.email}', style: TextStyle(overflow: TextOverflow.ellipsis),),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: Text('City: ${lead.city}')),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: lead.isUser ? Colors.green : Colors.red), color: lead.isUser ? Colors.green.shade50 : Colors.red.shade50),
              child: Text(lead.isUser ? 'Yes' : 'No', style: TextStyle(fontSize: 12, color: lead.isUser ? Colors.green : Colors.red)),
            ),
          ]),
          if (lead.note.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text('Note: ${lead.note}', style: const TextStyle(fontStyle: FontStyle.italic)),
          ],
          if ((lead.assignedName ?? '').isNotEmpty) ...[
            const SizedBox(height: 8),
            Text('Assigned to: ${lead.assignedName}', style: const TextStyle(fontWeight: FontWeight.w600)),
          ],

          const SizedBox(height: 8),
          Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            IconButton(icon: const Icon(Icons.event_note_outlined, color: Colors.blue), onPressed: () => _onNoteFollowUp(lead)),
            IconButton(icon: const FaIcon(FontAwesomeIcons.whatsapp, size: 18, color: Colors.green), onPressed: () => _openWhatsApp(lead.phone, 'Hi ${lead.firstName}, ...')),
          ])
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LeadsProvider>(builder: (context, prov, _) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Leads List'),
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          elevation: 0,
          actions: [
            IconButton(
              icon: const Icon(Icons.add),
              tooltip: 'Add lead',
              onPressed: _showAddLeadDialog,
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: _showAddLeadDialog,
          backgroundColor: Colors.black,
          child: const Icon(Icons.add, color: Colors.white,),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(children: [
              // ── Row 1: Search + Source + Coach + Upload ──────────────────
              Row(children: [
                Expanded(
                  flex: 3,
                  child: SizedBox(
                    height: 48,
                    child: TextField(
                      controller: _searchCtrl,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search),
                        hintText: 'Search by name, email, phone, city, university…',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                      ),
                      onChanged: (v) => prov.setSearchQuery(v),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // Source filter
                _FilterDropdown(
                  hint: 'Source',
                  value: prov.selectedSource.isEmpty ? 'All' : prov.selectedSource,
                  items: prov.sources,
                  onChanged: (v) { if (v != null) prov.setSource(v); },
                ),
                const SizedBox(width: 10),
                // Coach filter
                _FilterDropdown(
                  hint: 'Coach',
                  value: prov.selectedCoachFilterId.isEmpty ? 'All' : prov.selectedCoachFilterId,
                  items: ['All', ...prov.coaches.map((c) => '${c.firstName} ${c.lastName}'.trim().isEmpty ? c.email : '${c.firstName} ${c.lastName}')],
                  idItems: ['All', ...prov.coaches.map((c) => c.id)],
                  onChanged: (v) {
                    if (v == null) return;
                    prov.setCoachFilter(v == 'All' ? '' : v);
                  },
                ),
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  onPressed: prov.isLoading ? null : () => prov.uploadExcel(context),
                  icon: const Icon(Icons.upload_file, color: Colors.white, size: 18),
                  label: prov.isLoading ? const Text('Uploading…') : const Text('Upload Excel'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ]),

              const SizedBox(height: 10),

              // ── Row 2: Date Added filter + Location filter + active chips ─
              Row(children: [
                // Date range picker button
                InkWell(
                  onTap: () => _pickDateRange(context, prov),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: (prov.selectedDateFrom != null) ? Colors.black : Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: (prov.selectedDateFrom != null) ? Colors.black : Colors.grey.shade300),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.date_range, size: 16,
                          color: prov.selectedDateFrom != null ? Colors.white : Colors.black54),
                      const SizedBox(width: 6),
                      Text(
                        prov.selectedDateFrom != null
                            ? '${_dateFmt.format(prov.selectedDateFrom!)} – ${_dateFmt.format(prov.selectedDateTo!)}'
                            : 'Date Added',
                        style: TextStyle(
                          fontSize: 13,
                          color: prov.selectedDateFrom != null ? Colors.white : Colors.black54,
                          fontWeight: prov.selectedDateFrom != null ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                      if (prov.selectedDateFrom != null) ...[
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: () { prov.clearDateRange(); setState(() {}); },
                          child: const Icon(Icons.close, size: 15, color: Colors.white),
                        ),
                      ],
                    ]),
                  ),
                ),
                const SizedBox(width: 10),
                // Location filter
                SizedBox(
                  width: 200,
                  height: 40,
                  child: TextField(
                    controller: _locationCtrl,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.location_on_outlined, size: 18),
                      hintText: 'City or State',
                      filled: true,
                      fillColor: prov.selectedLocation.isNotEmpty ? Colors.black : Colors.white,
                      hintStyle: TextStyle(fontSize: 13, color: prov.selectedLocation.isNotEmpty ? Colors.white70 : Colors.black38),
                      contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 8),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: prov.selectedLocation.isNotEmpty ? Colors.black : Colors.grey.shade300),
                      ),
                    ),
                    style: TextStyle(fontSize: 13, color: prov.selectedLocation.isNotEmpty ? Colors.white : Colors.black),
                    onChanged: (v) { setState(() {}); prov.setLocation(v); },
                  ),
                ),
                const SizedBox(width: 10),
                // clear all filters
                if (prov.selectedDateFrom != null || prov.selectedLocation.isNotEmpty || prov.selectedSource.isNotEmpty)
                  TextButton(
                    onPressed: () {
                      prov.clearDateRange();
                      prov.setLocation('');
                      prov.setSource('All');
                      _locationCtrl.clear();
                      setState(() {});
                    },
                    style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
                    child: const Text('Clear filters'),
                  ),
                const Spacer(),
              ]),

              const SizedBox(height: 14),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Leads (${prov.leads.length})', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                if (_selectedIds.isNotEmpty)
                  Row(
                    children: [
                      Consumer<LeadsProvider>(
                        builder: (context, prov, _) {
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                hint: const Text('Assign to'),
                                value: prov.selectedAssignId.isEmpty ? null : prov.selectedAssignId,
                                isDense: true,
                                items: prov.coaches.map((coach) {
                                  final label = '${coach.firstName} ${coach.lastName}'.trim().isEmpty
                                      ? coach.email
                                      : '${coach.firstName} ${coach.lastName}';
                                  return DropdownMenuItem(
                                    value: coach.id,
                                    child: Text(label, overflow: TextOverflow.ellipsis),
                                  );
                                }).toList(),
                                onChanged: (v) {
                                  prov.setSelectedAssignId(v ?? '');
                                },
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(width: 12),

                      TextButton.icon(
                        onPressed: () async {
                          final ids = _selectedIds.toList();
                          final prov = context.read<LeadsProvider>();
                          final coachId = prov.selectedAssignId;
                          if (coachId.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Please select a coach first.')),
                            );
                            return;
                          }

                          final coach = prov.coaches.firstWhere((c) => c.id == coachId, orElse: () => UserModel(
                            id: coachId,
                            firstName: '',
                            lastName: '',
                            email: '',
                            role: 'Coach',
                          ));

                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (c) => AlertDialog(
                              title: const Text('Confirm Assignment'),
                              content: Text('Assign ${ids.length} lead(s) to ${coach.firstName} ${coach.lastName}?'),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
                                TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Assign')),
                              ],
                            ),
                          );
                          if (confirm != true) return;

                          await prov.bulkAssignLeads(ids, coachId);
                          setState(() => _selectedIds.clear());

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Leads assigned successfully!')),
                          );
                        },
                        label: const Text('Assign'),
                      ),

                      const SizedBox(width: 8),

                      TextButton.icon(
                        onPressed: () async {
                          final ids = _selectedIds.toList();
                          final prov = context.read<LeadsProvider>();
                          await prov.deleteLeadsBulk(ids);
                          setState(() => _selectedIds.clear());
                        },
                        icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                        label: const Text('Delete selected', style: TextStyle(color: Colors.redAccent)),
                      ),
                    ],
                  )
              ]),
              const SizedBox(height: 12),
              Expanded(
                child: LayoutBuilder(builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 900;

                  if (prov.isLoading && prov.leads.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (isWide) {
                    // table-like view
                    return Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: Column(children: [
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                          decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: const BorderRadius.vertical(top: Radius.circular(12))),
                          child: const Row(children: [
                            SizedBox(width: 36),
                            Expanded(flex: 2, child: Text('Name', style: TextStyle(fontWeight: FontWeight.bold))),
                            Expanded(child: Text('Date Added', style: TextStyle(fontWeight: FontWeight.bold))),
                            Expanded(flex: 2, child: Text('Phone', style: TextStyle(fontWeight: FontWeight.bold))),
                            Expanded(flex: 2, child: Text('Email', style: TextStyle(fontWeight: FontWeight.bold))),
                            Expanded(child: Text('City', style: TextStyle(fontWeight: FontWeight.bold))),
                            Expanded(child: Text('State', style: TextStyle(fontWeight: FontWeight.bold))),
                            Expanded(child: Text('University', style: TextStyle(fontWeight: FontWeight.bold))),
                            Expanded(child: Text('School', style: TextStyle(fontWeight: FontWeight.bold))),
                            Expanded(child: Text('Company', style: TextStyle(fontWeight: FontWeight.bold))),
                            Expanded(child: Text('Source', style: TextStyle(fontWeight: FontWeight.bold))),
                            Expanded(child: Text('Is User', style: TextStyle(fontWeight: FontWeight.bold))),
                            Expanded(child: Text('Assign To', style: TextStyle(fontWeight: FontWeight.bold))),
                            Expanded(flex: 2, child: Center(child: Text('Note', style: TextStyle(fontWeight: FontWeight.bold)))),
                            SizedBox(width: 120),
                          ]),
                        ),
                        Expanded(
                          child: ListView.builder(
                            controller: _scroll_controller_fix(_scrollController),
                            itemCount: prov.leads.length + (prov.hasMore ? 1 : 0),
                            itemBuilder: (context, idx) {
                              if (idx >= prov.leads.length) {
                                if (prov.isLoading) return const Padding(padding: EdgeInsets.all(12.0), child: Center(child: CircularProgressIndicator()));
                                return TextButton(onPressed: prov.loadNextPage, child: const Text('Load more'));
                              }
                              final lead = prov.leads[idx];
                              return _wideRow(lead, prov);
                            },
                          ),
                        ),
                      ]),
                    );
                  } else {
                    // compact card list
                    return ListView.builder(
                      controller: _scroll_controller_fix(_scrollController),
                      itemCount: prov.leads.length + (prov.hasMore ? 1 : 0),
                      itemBuilder: (context, idx) {
                        if (idx >= prov.leads.length) {
                          if (prov.isLoading) return const Padding(padding: EdgeInsets.all(12.0), child: Center(child: CircularProgressIndicator()));
                          return TextButton(onPressed: prov.loadNextPage, child: const Text('Load more'));
                        }
                        final lead = prov.leads[idx];
                        return _compactCard(lead);
                      },
                    );
                  }
                }),
              ),
            ]),
          ),
        ),
      );
    });
  }

  bool _scrollListenerAttached = false;

  ScrollController _scroll_controller_fix(ScrollController controller) {
    if (!_scrollListenerAttached) {
      controller.addListener(_onScroll);
      _scrollListenerAttached = true;
    }
    return controller;
  }
}

// ── Reusable filter dropdown ───────────────────────────────────────────────────

class _FilterDropdown extends StatelessWidget {
  const _FilterDropdown({
    required this.hint,
    required this.value,
    required this.items,
    required this.onChanged,
    this.idItems,
  });

  final String hint;
  final String value;
  final List<String> items;
  final List<String>? idItems; // parallel list of ids; if provided value is matched against ids
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final effectiveItems = idItems ?? items;
    final effectiveValue = effectiveItems.contains(value) ? value : effectiveItems.first;

    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: effectiveValue,
          isDense: true,
          hint: Text(hint),
          items: List.generate(items.length, (i) {
            return DropdownMenuItem(
              value: effectiveItems[i],
              child: Text(items[i], overflow: TextOverflow.ellipsis),
            );
          }),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
