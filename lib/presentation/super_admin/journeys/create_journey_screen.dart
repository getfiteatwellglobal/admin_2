import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:gitfit_admin/model/journey_model.dart';
import 'journey_provider.dart';
import 'journey_templates.dart';

class CreateJourneyScreen extends StatefulWidget {
  final JourneyModel? existing;
  const CreateJourneyScreen({super.key, this.existing});

  @override
  State<CreateJourneyScreen> createState() => _CreateJourneyScreenState();
}

class _CreateJourneyScreenState extends State<CreateJourneyScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleCtrl;
  late TextEditingController _descCtrl;
  late TextEditingController _xpCtrl;
  late TextEditingController _ipCtrl;

  String _selectedTag = kJourneyTags.first;
  bool _isActive = false;
  List<JourneyStep> _steps = [];

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final j = widget.existing;
    _titleCtrl = TextEditingController(text: j?.title ?? '');
    _descCtrl = TextEditingController(text: j?.description ?? '');
    _xpCtrl = TextEditingController(text: (j?.xpReward ?? 35).toString());
    _ipCtrl = TextEditingController(text: (j?.ipReward ?? 10).toString());
    _selectedTag = j?.tag ?? kJourneyTags.first;
    _isActive = j?.isActive ?? false;
    _steps = j?.steps.map(_cloneStep).toList() ?? [];
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _xpCtrl.dispose();
    _ipCtrl.dispose();
    super.dispose();
  }

  JourneyStep _cloneStep(JourneyStep s) => JourneyStep(
        type: s.type,
        learnCards: List.from(s.learnCards),
        quizQuestion: s.quizQuestion,
        quizOptions: List.from(s.quizOptions),
        actionInstruction: s.actionInstruction,
        actionTip: s.actionTip,
        actionType: s.actionType,
      );

  void _applyTemplate(String tag) {
    final t = buildTemplate(tag);
    setState(() {
      _selectedTag = tag;
      _titleCtrl.text = t.title;
      _descCtrl.text = t.description;
      _xpCtrl.text = t.xpReward.toString();
      _ipCtrl.text = t.ipReward.toString();
      _steps = t.steps;
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_steps.isEmpty) {
      _showSnack('Add at least one step before saving.');
      return;
    }
    final journey = JourneyModel(
      id: widget.existing?.id ?? '',
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      tag: _selectedTag,
      isActive: _isActive,
      xpReward: int.tryParse(_xpCtrl.text) ?? 35,
      ipReward: int.tryParse(_ipCtrl.text) ?? 10,
      steps: _steps,
    );
    final ok = await context.read<JourneyProvider>().saveJourney(journey);
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
    } else {
      _showSnack('Error saving journey. Please try again.');
    }
  }

  void _showSnack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: Text(
          _isEditing ? 'Edit Journey' : 'Create Journey',
          style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600, fontSize: 18, color: Colors.black),
        ),
        actions: [
          if (!_isEditing)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: OutlinedButton.icon(
                icon: const Icon(Icons.auto_fix_high, size: 16),
                label: Text('Use Template',
                    style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                onPressed: _showTemplatePicker,
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: _save,
              child: Text('Save & Publish',
                  style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left column — meta
            Expanded(
              flex: 2,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionTitle('Journey Details'),
                    const SizedBox(height: 16),
                    _label('Title'),
                    TextFormField(
                      controller: _titleCtrl,
                      decoration: _inputDec('e.g. Understanding Diabetes'),
                      validator: (v) =>
                          v == null || v.isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    _label('Description'),
                    TextFormField(
                      controller: _descCtrl,
                      maxLines: 3,
                      decoration:
                          _inputDec('Short description shown on the card'),
                    ),
                    const SizedBox(height: 16),
                    _label('Tag (Goal / Interest)'),
                    DropdownButtonFormField<String>(
                      value: _selectedTag,
                      decoration: _inputDec(''),
                      items: kJourneyTags
                          .map((t) => DropdownMenuItem(
                                value: t,
                                child: Text(t),
                              ))
                          .toList(),
                      onChanged: (v) =>
                          setState(() => _selectedTag = v ?? _selectedTag),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _label('XP Reward'),
                              TextFormField(
                                controller: _xpCtrl,
                                keyboardType: TextInputType.number,
                                decoration: _inputDec('35'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _label('IP Reward'),
                              TextFormField(
                                controller: _ipCtrl,
                                keyboardType: TextInputType.number,
                                decoration: _inputDec('10'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('Publish immediately',
                          style: GoogleFonts.inter(
                              fontWeight: FontWeight.w600, fontSize: 14)),
                      subtitle: Text(
                          'Toggle ON to make visible in the user app.',
                          style: GoogleFonts.inter(
                              fontSize: 12, color: Colors.grey)),
                      value: _isActive,
                      onChanged: (v) => setState(() => _isActive = v),
                    ),
                  ],
                ),
              ),
            ),
            const VerticalDivider(width: 1),
            // Right column — steps
            Expanded(
              flex: 3,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Steps',
                            style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w600, fontSize: 16)),
                        _addStepButton(),
                      ],
                    ),
                  ),
                  Expanded(
                    child: _steps.isEmpty
                        ? Center(
                            child: Text(
                              'No steps yet.\nAdd a Learn, Quiz, or Action step.',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.inter(color: Colors.grey),
                            ),
                          )
                        : ReorderableListView.builder(
                            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                            itemCount: _steps.length,
                            onReorder: (oldIndex, newIndex) {
                              setState(() {
                                if (newIndex > oldIndex) newIndex -= 1;
                                final item = _steps.removeAt(oldIndex);
                                _steps.insert(newIndex, item);
                              });
                            },
                            itemBuilder: (context, i) {
                              return _StepTile(
                                key: ValueKey(i),
                                step: _steps[i],
                                index: i,
                                onEdit: () => _editStep(i),
                                onRemove: () =>
                                    setState(() => _steps.removeAt(i)),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _addStepButton() {
    return PopupMenuButton<JourneyStepType>(
      child: ElevatedButton.icon(
        icon: const Icon(Icons.add, size: 16),
        label: Text('Add Step',
            style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        onPressed: null, // handled by PopupMenuButton
      ),
      onSelected: (type) => _editStep(null, defaultType: type),
      itemBuilder: (_) => [
        const PopupMenuItem(
          value: JourneyStepType.learn,
          child: ListTile(
            leading: Icon(Icons.book_outlined),
            title: Text('Learn'),
            dense: true,
          ),
        ),
        const PopupMenuItem(
          value: JourneyStepType.quiz,
          child: ListTile(
            leading: Icon(Icons.quiz_outlined),
            title: Text('Quiz'),
            dense: true,
          ),
        ),
        const PopupMenuItem(
          value: JourneyStepType.action,
          child: ListTile(
            leading: Icon(Icons.camera_alt_outlined),
            title: Text('Action'),
            dense: true,
          ),
        ),
      ],
    );
  }

  void _editStep(int? index,
      {JourneyStepType defaultType = JourneyStepType.learn}) {
    final existing = index != null ? _steps[index] : null;
    showDialog(
      context: context,
      builder: (_) => _StepEditorDialog(
        existing: existing,
        defaultType: defaultType,
        onSave: (step) {
          setState(() {
            if (index != null) {
              _steps[index] = step;
            } else {
              _steps.add(step);
            }
          });
        },
      ),
    );
  }

  void _showTemplatePicker() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Choose a Template',
            style:
                GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 16)),
        content: SizedBox(
          width: 360,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: kJourneyTags.map((tag) {
              return ActionChip(
                label: Text(tag, style: GoogleFonts.inter(fontSize: 13)),
                onPressed: () {
                  Navigator.pop(context);
                  _applyTemplate(tag);
                },
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
        ],
      ),
    );
  }

  Widget _sectionTitle(String t) => Text(
        t,
        style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 16),
      );

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(t,
            style: GoogleFonts.inter(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: Colors.grey.shade700)),
      );

  InputDecoration _inputDec(String hint) => InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      );
}

// ─── Step Tile ─────────────────────────────────────────────────────────────

class _StepTile extends StatelessWidget {
  final JourneyStep step;
  final int index;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  const _StepTile({
    super.key,
    required this.step,
    required this.index,
    required this.onEdit,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final icons = {
      JourneyStepType.learn: Icons.book_outlined,
      JourneyStepType.quiz: Icons.quiz_outlined,
      JourneyStepType.action: Icons.camera_alt_outlined,
    };
    final colors = {
      JourneyStepType.learn: Colors.blue,
      JourneyStepType.quiz: Colors.orange,
      JourneyStepType.action: Colors.green,
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 2))
        ],
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: colors[step.type]!.withOpacity(0.12),
          child: Icon(icons[step.type], color: colors[step.type], size: 20),
        ),
        title: Text(
          '${index + 1}. ${step.type.name[0].toUpperCase()}${step.type.name.substring(1)}',
          style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        subtitle: Text(
          _stepSubtitle(step),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.inter(fontSize: 12, color: Colors.grey.shade600),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, size: 18)),
            IconButton(
                onPressed: onRemove,
                icon: const Icon(Icons.delete_outline,
                    size: 18, color: Colors.red)),
            const Icon(Icons.drag_handle, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  String _stepSubtitle(JourneyStep step) {
    switch (step.type) {
      case JourneyStepType.learn:
        return '${step.learnCards.length} card(s) — ${step.learnCards.isNotEmpty ? step.learnCards.first.title : ''}';
      case JourneyStepType.quiz:
        return step.quizQuestion;
      case JourneyStepType.action:
        return step.actionInstruction;
    }
  }
}

// ─── Step Editor Dialog ────────────────────────────────────────────────────

class _StepEditorDialog extends StatefulWidget {
  final JourneyStep? existing;
  final JourneyStepType defaultType;
  final ValueChanged<JourneyStep> onSave;

  const _StepEditorDialog({
    required this.existing,
    required this.defaultType,
    required this.onSave,
  });

  @override
  State<_StepEditorDialog> createState() => _StepEditorDialogState();
}

class _StepEditorDialogState extends State<_StepEditorDialog> {
  late JourneyStepType _type;

  // Learn
  final List<Map<String, TextEditingController>> _learnCtrlList = [];

  // Quiz
  late TextEditingController _questionCtrl;
  final List<TextEditingController> _optionCtrls = [];
  int _correctIndex = 0;

  // Action
  late TextEditingController _instructionCtrl;
  late TextEditingController _tipCtrl;
  String _actionType = 'photo';

  @override
  void initState() {
    super.initState();
    final s = widget.existing;
    _type = s?.type ?? widget.defaultType;
    _questionCtrl = TextEditingController(text: s?.quizQuestion ?? '');
    _instructionCtrl = TextEditingController(text: s?.actionInstruction ?? '');
    _tipCtrl = TextEditingController(text: s?.actionTip ?? '');
    _actionType = s?.actionType ?? 'photo';

    // Learn cards
    final cards = s?.learnCards ?? [];
    if (cards.isEmpty) {
      _addLearnCard();
    } else {
      for (final c in cards) {
        _learnCtrlList.add({
          'title': TextEditingController(text: c.title),
          'body': TextEditingController(text: c.body),
        });
      }
    }

    // Quiz options
    final opts = s?.quizOptions ?? [];
    _correctIndex = opts.indexWhere((o) => o.isCorrect);
    if (_correctIndex < 0) _correctIndex = 0;
    if (opts.isEmpty) {
      for (var i = 0; i < 4; i++) {
        _optionCtrls.add(TextEditingController());
      }
    } else {
      for (final o in opts) {
        _optionCtrls.add(TextEditingController(text: o.text));
      }
    }
  }

  @override
  void dispose() {
    for (final m in _learnCtrlList) {
      m['title']?.dispose();
      m['body']?.dispose();
    }
    _questionCtrl.dispose();
    for (final c in _optionCtrls) {
      c.dispose();
    }
    _instructionCtrl.dispose();
    _tipCtrl.dispose();
    super.dispose();
  }

  void _addLearnCard() {
    setState(() {
      _learnCtrlList.add({
        'title': TextEditingController(),
        'body': TextEditingController(),
      });
    });
  }

  JourneyStep _buildStep() {
    switch (_type) {
      case JourneyStepType.learn:
        return JourneyStep(
          type: JourneyStepType.learn,
          learnCards: _learnCtrlList
              .map((m) => LearnCard(
                    title: m['title']!.text.trim(),
                    body: m['body']!.text.trim(),
                  ))
              .toList(),
        );
      case JourneyStepType.quiz:
        return JourneyStep(
          type: JourneyStepType.quiz,
          quizQuestion: _questionCtrl.text.trim(),
          quizOptions: List.generate(
            _optionCtrls.length,
            (i) => QuizOption(
              text: _optionCtrls[i].text.trim(),
              isCorrect: i == _correctIndex,
            ),
          ),
        );
      case JourneyStepType.action:
        return JourneyStep(
          type: JourneyStepType.action,
          actionInstruction: _instructionCtrl.text.trim(),
          actionTip: _tipCtrl.text.trim(),
          actionType: _actionType,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SizedBox(
        width: 560,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.fromLTRB(24, 20, 16, 16),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Row(
                children: [
                  Text('Configure Step',
                      style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600, fontSize: 16)),
                  const Spacer(),
                  // Type toggle
                  SegmentedButton<JourneyStepType>(
                    segments: const [
                      ButtonSegment(
                          value: JourneyStepType.learn,
                          icon: Icon(Icons.book_outlined, size: 16),
                          label: Text('Learn')),
                      ButtonSegment(
                          value: JourneyStepType.quiz,
                          icon: Icon(Icons.quiz_outlined, size: 16),
                          label: Text('Quiz')),
                      ButtonSegment(
                          value: JourneyStepType.action,
                          icon: Icon(Icons.camera_alt_outlined, size: 16),
                          label: Text('Action')),
                    ],
                    selected: {_type},
                    onSelectionChanged: (s) => setState(() => _type = s.first),
                    style: ButtonStyle(
                      textStyle: WidgetStateProperty.all(
                          GoogleFonts.inter(fontSize: 12)),
                    ),
                  ),
                ],
              ),
            ),
            // Body
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: _buildBody(),
              ),
            ),
            // Footer
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: () {
                      widget.onSave(_buildStep());
                      Navigator.pop(context);
                    },
                    child: Text('Save Step',
                        style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    switch (_type) {
      case JourneyStepType.learn:
        return _buildLearnBody();
      case JourneyStepType.quiz:
        return _buildQuizBody();
      case JourneyStepType.action:
        return _buildActionBody();
    }
  }

  Widget _buildLearnBody() {
    return Column(
      children: [
        ...List.generate(_learnCtrlList.length, (i) {
          final m = _learnCtrlList[i];
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('Card ${i + 1}',
                        style: GoogleFonts.inter(
                            fontWeight: FontWeight.w700, fontSize: 13)),
                    const Spacer(),
                    if (_learnCtrlList.length > 1)
                      IconButton(
                        onPressed: () =>
                            setState(() => _learnCtrlList.removeAt(i)),
                        icon: const Icon(Icons.close,
                            size: 16, color: Colors.red),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: m['title'],
                  decoration: _inputDec('Card Title'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: m['body'],
                  maxLines: 4,
                  decoration: _inputDec('Card body text'),
                ),
              ],
            ),
          );
        }),
        OutlinedButton.icon(
          icon: const Icon(Icons.add, size: 16),
          label: const Text('Add Card'),
          onPressed: _addLearnCard,
        ),
      ],
    );
  }

  Widget _buildQuizBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Question',
            style:
                GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13)),
        const SizedBox(height: 6),
        TextField(
          controller: _questionCtrl,
          maxLines: 2,
          decoration: _inputDec('e.g. Which nutrient helps improve mood?'),
        ),
        const SizedBox(height: 20),
        Text('Options (select the correct one)',
            style:
                GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13)),
        const SizedBox(height: 8),
        ...List.generate(_optionCtrls.length, (i) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Radio<int>(
                  value: i,
                  groupValue: _correctIndex,
                  onChanged: (v) => setState(() => _correctIndex = v ?? 0),
                ),
                Expanded(
                  child: TextField(
                    controller: _optionCtrls[i],
                    decoration:
                        _inputDec('Option ${String.fromCharCode(65 + i)}'),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildActionBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Instruction',
            style:
                GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13)),
        const SizedBox(height: 6),
        TextField(
          controller: _instructionCtrl,
          maxLines: 2,
          decoration: _inputDec('e.g. Take a photo of your meal prep station'),
        ),
        const SizedBox(height: 16),
        Text('Tip',
            style:
                GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13)),
        const SizedBox(height: 6),
        TextField(
          controller: _tipCtrl,
          decoration: _inputDec('e.g. A tidy space helps calm your mind.'),
        ),
        const SizedBox(height: 16),
        Text('Action Type',
            style:
                GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13)),
        const SizedBox(height: 8),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(
                value: 'photo',
                icon: Icon(Icons.camera_alt_outlined, size: 16),
                label: Text('Photo')),
            ButtonSegment(
                value: 'text',
                icon: Icon(Icons.edit_note_outlined, size: 16),
                label: Text('Text')),
            ButtonSegment(
                value: 'checkin',
                icon: Icon(Icons.check_circle_outline, size: 16),
                label: Text('Check-in')),
          ],
          selected: {_actionType},
          onSelectionChanged: (s) => setState(() => _actionType = s.first),
        ),
      ],
    );
  }

  InputDecoration _inputDec(String hint) => InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      );
}
