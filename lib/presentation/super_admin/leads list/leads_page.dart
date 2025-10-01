import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gitfit_admin/presentation/super_admin/leads%20list/leads_model.dart';
import 'package:gitfit_admin/presentation/super_admin/leads%20list/leads_provider.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class LeadsPage extends StatefulWidget {
  const LeadsPage({Key? key}) : super(key: key);

  @override
  State<LeadsPage> createState() => _LeadsPageState();
}

class _LeadsPageState extends State<LeadsPage> {
  final TextEditingController _searchCtrl = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final Set<String> _selectedIds = {};

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final prov = context.read<LeadsProvider>();
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 200) {
      if (!prov.isLoading && prov.hasMore) prov.loadNextPage();
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _scrollController.dispose();
    super.dispose();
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
      DateTime followUpDate, String leadName, String phone, String note) {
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
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Save & Schedule')),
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

    final followUpTime =
        await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (followUpTime == null) return;

    final scheduledDate = DateTime(followUpDate.year, followUpDate.month,
        followUpDate.day, followUpTime.hour, followUpTime.minute);
    _openCalendar(scheduledDate, '${lead.firstName} ${lead.lastName}',
        lead.phone, followUpNote);
  }

  Widget _wideRow(Lead lead, LeadsProvider prov) {
    final isSelected = _selectedIds.contains(lead.id);
    final badgeColor = lead.isUser ? Colors.black : Colors.transparent;
    final badgeBorder =
        Border.all(color: lead.isUser ? Colors.black : Colors.black26);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.grey.shade200))),
      child: Row(children: [
        SizedBox(
          width: 36,
          child: Checkbox(
            value: isSelected,
            onChanged: (v) => setState(() =>
                v! ? _selectedIds.add(lead.id) : _selectedIds.remove(lead.id)),
          ),
        ),
        Expanded(
            flex: 2,
            child: Text('${lead.firstName} ${lead.lastName}',
                style: const TextStyle(fontWeight: FontWeight.w600))),
        Expanded(child: Text('${lead.createdAt.toLocal()}'.split('.')[0])),
        Expanded(flex: 2, child: Text(lead.phone)),
        Expanded(
            flex: 2, child: Text(lead.email, overflow: TextOverflow.ellipsis)),
        Expanded(child: Text(lead.city)),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border:
                    Border.all(color: lead.isUser ? Colors.green : Colors.red),
                color: lead.isUser ? Colors.green.shade50 : Colors.red.shade50),
            child: Center(
                child: Text(lead.isUser ? 'Yes' : 'No',
                    style: TextStyle(
                        fontSize: 12,
                        color: lead.isUser ? Colors.green : Colors.red))),
          ),
        ),
        Expanded(
          flex: 2,
          child: lead.note.isNotEmpty
              ? Text(lead.note,
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontStyle: FontStyle.italic))
              : Center(child: Text('No note', style: TextStyle(color: Colors.grey.shade600))),
        ),
        SizedBox(
          width: 120,
          child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            IconButton(
                icon: const Icon(
                  Icons.event_note_outlined,
                  color: Colors.blue,
                ),
                tooltip: 'Note & Follow-up',
                onPressed: () => _onNoteFollowUp(lead)),
            IconButton(
                icon: const FaIcon(
                  FontAwesomeIcons.whatsapp,
                  size: 18,
                  color: Colors.green,
                ),
                tooltip: 'WhatsApp',
                onPressed: () =>
                    _openWhatsApp(lead.phone, 'Hi ${lead.firstName}, ...')),
            IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                tooltip: 'Delete',
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (c) => AlertDialog(
                      title: const Text('Confirm delete'),
                      content: const Text('Delete this lead?'),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(c, false),
                            child: const Text('Cancel')),
                        TextButton(
                            onPressed: () => Navigator.pop(c, true),
                            child: const Text('Delete')),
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
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Colors.grey.shade200)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('${lead.firstName} ${lead.lastName}',
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            Text('${lead.createdAt.toLocal()}'.split('.')[0],
                style: const TextStyle(fontSize: 12)),
          ]),
          const SizedBox(height: 8),
          Text('Phone: ${lead.phone}'),
          const SizedBox(height: 4),
          Text('Email: ${lead.email}', overflow: TextOverflow.ellipsis),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: Text('City: ${lead.city}')),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: lead.isUser ? Colors.green : Colors.red),
                  color:
                      lead.isUser ? Colors.green.shade50 : Colors.red.shade50),
              child: Text(lead.isUser ? 'Yes' : 'No',
                  style: TextStyle(
                      fontSize: 12,
                      color: lead.isUser ? Colors.green : Colors.red)),
            ),
          ]),
          if (lead.note.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text('Note: ${lead.note}',
                style: const TextStyle(fontStyle: FontStyle.italic)),
          ],
          const SizedBox(height: 8),
          Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            IconButton(
                icon: const Icon(
                  Icons.event_note_outlined,
                  color: Colors.blue,
                ),
                onPressed: () => _onNoteFollowUp(lead)),
            IconButton(
                icon: const FaIcon(
                  FontAwesomeIcons.whatsapp,
                  size: 18,
                  color: Colors.green,
                ),
                onPressed: () =>
                    _openWhatsApp(lead.phone, 'Hi ${lead.firstName}, ...')),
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
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(children: [
              // Search + upload
              Row(children: [
                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: TextField(
                      controller: _searchCtrl,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search),
                        hintText: 'Search leads by name, email, phone, city...',
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      onChanged: prov.setSearchQuery,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed:
                      prov.isLoading ? null : () => prov.uploadExcel(context),
                  icon: const Icon(
                    Icons.upload_file,
                    color: Colors.white,
                  ),
                  label: prov.isLoading
                      ? const Text('Uploading...')
                      : const Text('Upload Excel'),
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white),
                ),
              ]),
              const SizedBox(height: 18),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Leads (${prov.leads.length})',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
                if (_selectedIds.isNotEmpty)
                  TextButton.icon(
                    onPressed: () async {
                      final ids = _selectedIds.toList();
                      await prov.deleteLeadsBulk(ids);
                      setState(() => _selectedIds.clear());
                    },
                    icon: const Icon(Icons.delete_outline,
                        color: Colors.redAccent),
                    label: const Text('Delete selected',
                        style: TextStyle(color: Colors.redAccent)),
                  ),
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
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      child: Column(children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              vertical: 12, horizontal: 10),
                          decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(12))),
                          child: Row(children: const [
                            SizedBox(width: 36),
                            Expanded(
                                flex: 2,
                                child: Text('Name',
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold))),
                            Expanded(child: Text('Date')),
                            Expanded(flex: 2, child: Text('Contact Number')),
                            Expanded(flex: 2, child: Text('Email')),
                            Expanded(child: Text('City')),
                            Expanded(child: Text('Is User')),
                            Expanded(flex: 2, child: Center(child: Text('Note'))),
                            SizedBox(width: 120),
                          ]),
                        ),
                        Expanded(
                          child: ListView.builder(
                            controller:
                                _scroll_controller_fix(_scrollController),
                            itemCount:
                                prov.leads.length + (prov.hasMore ? 1 : 0),
                            itemBuilder: (context, idx) {
                              if (idx >= prov.leads.length) {
                                if (prov.isLoading)
                                  return const Padding(
                                      padding: EdgeInsets.all(12.0),
                                      child: Center(
                                          child: CircularProgressIndicator()));
                                return TextButton(
                                    onPressed: prov.loadNextPage,
                                    child: const Text('Load more'));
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
                          if (prov.isLoading)
                            return const Padding(
                                padding: EdgeInsets.all(12.0),
                                child:
                                    Center(child: CircularProgressIndicator()));
                          return TextButton(
                              onPressed: prov.loadNextPage,
                              child: const Text('Load more'));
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

  ScrollController _scroll_controller_fix(ScrollController controller) {
    if (controller.hasListeners) return controller;
    controller.addListener(_onScroll);
    return controller;
  }
}
