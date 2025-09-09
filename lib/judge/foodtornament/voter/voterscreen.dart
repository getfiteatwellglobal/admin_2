
import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:gitfit_admin/host/create_event/foodtournament/view_tournaments_results.dart';
import 'package:intl/intl.dart';

class VotingScreen extends StatefulWidget {
  final String eventId;
  final String battleName;
  final String audienceVotesScore;

  const VotingScreen({
    super.key,
    required this.eventId,
    required this.battleName,
    required this.audienceVotesScore,
  });

  @override
  State<VotingScreen> createState() => _VotingScreenState();
}

class _VotingScreenState extends State<VotingScreen> {
  List<Map<String, dynamic>> competitionEntries = [];
  bool isLoading = true;
  String? selectedEntryId;
  bool hasVoted = false;
  bool isSubmitting = false;
  final _random = Random();

  int? _selectedOption;
  int _correctAnswerIndex = 0;
  Set<String> _answeredQuestionIds = {};
  List<Map<String, dynamic>> _pendingQuestions = [];
  int _currentQuestionIndex = 0;
  bool _isQuestionDialogOpen = false;
  String? _activeQuestionId;
  bool _isSubmittingAnswer = false;


  @override
  void initState() {
    super.initState();
    _fetchCompetitionEntries();
    _listenForActiveQuestion();
  }

  StreamSubscription<DocumentSnapshot>? _questionSubscription;

  void _listenForActiveQuestion() {
    _questionSubscription = FirebaseFirestore.instance
        .collection('events')
        .doc(widget.eventId)
        .snapshots()
        .listen((snapshot) async {
      if (!snapshot.exists) return;
      final data = snapshot.data();
      if (data == null) return;

      final List<dynamic> questions = data['questions'] ?? [];
      final List<dynamic> rawVoters = data['voters'] ?? [];

      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) return;

      // Build answered set (only for current user)
      _answeredQuestionIds = rawVoters
          .whereType<Map>()
          .where((v) => v['userId'] == userId)
          .map((v) => (v['questionId'] ?? '').toString())
          .where((q) => q.isNotEmpty)
          .toSet();

      // Compute pending
      _pendingQuestions = questions
          .map((q) => Map<String, dynamic>.from(q as Map))
          .where((q) {
        final qId = (q['id']?.toString() ?? q['question']?.toString() ?? '');
        return qId.isNotEmpty && !_answeredQuestionIds.contains(qId);
      })
          .toList();

      if (_pendingQuestions.isEmpty) return;
      if (_isQuestionDialogOpen) return;

      _currentQuestionIndex = 0;

      // Schedule showing the dialog on next frame (avoids rebuild timing issues)
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_isQuestionDialogOpen && _pendingQuestions.isNotEmpty) {
          _launchNextQuestion(null);
        }
      });
    });
  }

  void _launchNextQuestion(DateTime? expiry) {
    if (_currentQuestionIndex < _pendingQuestions.length) {
      final q = _pendingQuestions[_currentQuestionIndex];
      final qId = q['id']?.toString() ?? q['question'];

      _selectedOption = null;
      _correctAnswerIndex = (q['correctOption'] as num).toInt();

      _showQuestionDialog(q, expiry, qId);
    }
  }

  void _showQuestionDialog(
      Map<String, dynamic> question,
      DateTime? _ignoredExpiryTime,
      String questionId,
      ) {
    // If already answered (race condition safety), do not open
    if (_answeredQuestionIds.contains(questionId) || _isQuestionDialogOpen) {
      return;
    }

    _isQuestionDialogOpen = true;
    _activeQuestionId = questionId;

    int remainingSeconds = 30;
    const totalSeconds = 30;
    Timer? timer;

    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          timer ??= Timer.periodic(const Duration(seconds: 1), (t) {
            if (!mounted) return;
            if (remainingSeconds > 0) {
              setState(() => remainingSeconds--);
            } else {
              t.cancel();
              if (!_answeredQuestionIds.contains(questionId)) {
                Navigator.pop(context);
                _submitAnswer(null, 0, questionId);
              }
            }
          });

          final progress = remainingSeconds / totalSeconds;

          return Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Row
                  Row(
                    children: [
                      const Icon(Icons.question_answer_rounded, color: Colors.black, size: 28),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "Quick Questions",
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: remainingSeconds <= 5 ? Colors.red.shade100 : Colors.deepPurple.shade100,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          "$remainingSeconds s",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: remainingSeconds <= 5 ? Colors.red : Colors.black,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Timer bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progress.clamp(0.0, 1.0),
                      minHeight: 10,
                      backgroundColor: Colors.grey.shade300,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        remainingSeconds <= 5 ? Colors.red : Colors.black,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Question text
                  Text(
                    question['question'],
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Options
                  ...question['options'].asMap().entries.map((entry) {
                    final index = entry.key;
                    final option = entry.value;
                    final isSelected = _selectedOption == index;

                    return GestureDetector(
                      onTap: () => setState(() => _selectedOption = index),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected ? Colors.deepPurple : Colors.grey.shade300,
                            width: 2,
                          ),
                          color: isSelected ? Colors.deepPurple.shade50 : Colors.white,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                option,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                  color: isSelected ? Colors.deepPurple : Colors.black87,
                                ),
                              ),
                            ),
                            Icon(
                              isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                              color: isSelected ? Colors.deepPurple : Colors.grey,
                            )
                          ],
                        ),
                      ),
                    );
                  }),

                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 45,
                    child: ElevatedButton(
                      onPressed: () {
                        timer?.cancel();
                        Navigator.pop(context);
                        _submitAnswer(_selectedOption, remainingSeconds, questionId);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text("Submit Answer", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    ).then((_) {
      timer?.cancel();
      _isQuestionDialogOpen = false;
      _activeQuestionId = null;
    });
  }

  Future<void> _submitAnswer(int? selectedOption, int remainingSeconds, String questionId) async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;

    // Local guards: prevent double-submit
    if (_isSubmittingAnswer) return;
    if (_answeredQuestionIds.contains(questionId)) {
      // Already answered; just advance UI
      _advanceToNextQuestion();
      return;
    }
    _isSubmittingAnswer = true;

    final eventRef = FirebaseFirestore.instance.collection('events').doc(widget.eventId);

    try {
      await FirebaseFirestore.instance.runTransaction((tx) async {
        final snap = await tx.get(eventRef);
        if (!snap.exists) return;

        final data = snap.data() as Map<String, dynamic>? ?? {};
        final List<dynamic> voters = List<dynamic>.from(data['voters'] ?? []);

        final already = voters.whereType<Map>().any((v) =>
        v['userId'] == userId &&
            (v['questionId']?.toString() ?? '') == questionId);

        if (already) {
          // Nothing to do
          return;
        }

        final int scoreVal =
        (selectedOption == _correctAnswerIndex) ? remainingSeconds : 0;

        // Append new record
        final newVote = {
          'userId': userId,
          'selectedOption': selectedOption,
          'isCorrect': selectedOption == _correctAnswerIndex,
          'score': scoreVal.toString(), // keep as string to match your schema
          'questionId': questionId,
        };

        final updated = List<dynamic>.from(voters)..add(newVote);
        tx.update(eventRef, {'voters': updated});
      });

      // Update local cache so UI won’t show popup again
      _answeredQuestionIds.add(questionId);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Answer submitted.")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to submit answer: $e")),
        );
      }
    } finally {
      _isSubmittingAnswer = false;
      _advanceToNextQuestion();
    }
  }

  void _advanceToNextQuestion() {
    // Ensure dialog state is cleared
    _isQuestionDialogOpen = false;
    _activeQuestionId = null;

    if (_currentQuestionIndex + 1 < _pendingQuestions.length) {
      _currentQuestionIndex++;
      _launchNextQuestion(null);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("All questions completed ✅")),
        );
      }
    }
  }

  @override
  void dispose() {
    _questionSubscription?.cancel();
    super.dispose();
  }

  Future<void> _checkIfUserHasVoted() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      for (var entry in competitionEntries) {
        final voters = entry['voters'] as List<dynamic>? ?? [];
        if (voters.contains(user.uid)) {
          setState(() => hasVoted = true);
          return;
        }
      }
    } catch (e) {
      print('Error checking vote status: $e');
    }
  }

  Future<void> _fetchCompetitionEntries() async {
    setState(() => isLoading = true);
    try {
      final eventDoc = await FirebaseFirestore.instance
          .collection('events')
          .doc(widget.eventId)
          .get();

      if (eventDoc.exists) {
        final data = eventDoc.data()!;
        dynamic competitionData = data['competition'];
        List<Map<String, dynamic>> entries = [];

        if (competitionData is Map) {
          // Convert Map to List format
          entries = competitionData.entries.map((entry) {
            return {
              'contestantId': entry.key,
              ...(entry.value as Map<String, dynamic>),
            };
          }).toList();
        } else if (competitionData is List) {
          // Already in List format
          entries = competitionData.map((entry) {
            return Map<String, dynamic>.from(entry as Map<String, dynamic>);
          }).toList();
        }

        setState(() {
          competitionEntries = entries;
          isLoading = false;
        });

        await _checkIfUserHasVoted();
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      setState(() => isLoading = false);
      print('Error fetching entries: $e');
      EasyLoading.showError('Failed to load entries');
    }
  }

  Future<void> _submitVote() async {
    if (selectedEntryId == null) {
      EasyLoading.showError('Please select an entry to vote for');
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      EasyLoading.showError('Please sign in to vote');
      return;
    }

    setState(() => isSubmitting = true);
    EasyLoading.show(status: 'Submitting your vote...');

    try {
      final eventRef =
      FirebaseFirestore.instance.collection('events').doc(widget.eventId);

      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final snapshot = await transaction.get(eventRef);

        if (!snapshot.exists) throw Exception('Event not found');

        final data = snapshot.data()!;
        dynamic competitionData = data['competition'];
        dynamic updatedCompetition;

        if (competitionData is Map) {
          // Handle Map format
          updatedCompetition = Map<String, dynamic>.from(competitionData);

          // Check if user has already voted
          for (var entry in updatedCompetition.values) {
            final voters = entry['voters'] as List<dynamic>? ?? [];
            if (voters.contains(user.uid)) {
              throw Exception('You have already voted in this competition');
            }
          }

          // Update the selected entry
          if (updatedCompetition.containsKey(selectedEntryId)) {
            updatedCompetition[selectedEntryId] = {
              ...updatedCompetition[selectedEntryId],
              'votes': (updatedCompetition[selectedEntryId]['votes'] ?? 0) + 1,
              'voters': [
                ...(updatedCompetition[selectedEntryId]['voters']
                as List<dynamic>? ??
                    []),
                user.uid
              ],
            };
          }
        } else if (competitionData is List) {
          // Handle List format
          updatedCompetition = competitionData.map((entry) {
            final entryMap =
            Map<String, dynamic>.from(entry as Map<String, dynamic>);

            // Check if user has already voted (for List format)
            final voters = entryMap['voters'] as List<dynamic>? ?? [];
            if (voters.contains(user.uid) &&
                entryMap['contestantId'] != selectedEntryId) {
              throw Exception('You have already voted in this competition');
            }

            if (entryMap['contestantId'] == selectedEntryId) {
              return {
                ...entryMap,
                'votes': (entryMap['votes'] ?? 0) + 1,
                'voters': [...voters, user.uid],
              };
            }
            return entryMap;
          }).toList();
        }

        transaction.update(eventRef, {
          'competition': updatedCompetition,
        });
      });

      // Update local state
      setState(() {
        hasVoted = true;
        competitionEntries = competitionEntries.map((entry) {
          if (entry['contestantId'] == selectedEntryId) {
            return {
              ...entry,
              'votes': (entry['votes'] ?? 0) + 1,
              'voters': [
                ...(entry['voters'] as List<dynamic>? ?? []),
                user.uid
              ],
            };
          }
          return entry;
        }).toList();
      });

      EasyLoading.showSuccess('Vote submitted successfully!');
    } catch (e) {
      EasyLoading.showError('Failed to submit vote: ${e.toString()}');
      print('Vote submission error: $e');
    } finally {
      setState(() => isSubmitting = false);
    }
  }

  Color _getRandomColor() {
    return Colors.primaries[_random.nextInt(Colors.primaries.length)]
        .withOpacity(0.2);
  }

  String _formatDate(Timestamp? timestamp) {
    if (timestamp == null) return '';
    return DateFormat('MMM d, y • h:mm a').format(timestamp.toDate());
  }

  @override
  Widget build(BuildContext context) {
    final totalVotes = competitionEntries.fold<int>(
        0, (sum, entry) => sum + ((entry['votes'] as num?)?.toInt() ?? 0));

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.battleName),
            Text(
              'Audience Score: ${widget.audienceVotesScore}',
              style: const TextStyle(fontSize: 14),
            ),
          ],
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchCompetitionEntries,
          ),
          IconButton(
              onPressed: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => ViewTournamentsResults(
                            eventId: widget.eventId, userRole: 'User')));
              },
              icon: Icon(Icons.remove_red_eye))
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : competitionEntries.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.emoji_events,
                size: 50, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'No competition entries yet',
              style: TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _fetchCompetitionEntries,
              child: const Text('Refresh'),
            ),
          ],
        ),
      )
          : Column(
        children: [
          if (hasVoted)
            Container(
              padding: const EdgeInsets.all(12),
              color: Colors.green[50],
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.check_circle, color: Colors.green),
                  SizedBox(width: 8),
                  Text(
                    'You have already voted in this competition',
                    style: TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemCount: competitionEntries.length,
              itemBuilder: (context, index) {
                final entry = competitionEntries[index];
                final isSelected =
                    selectedEntryId == entry['contestantId'];
                final votes = entry['votes'] ?? 0;
                final votePercentage =
                totalVotes > 0 ? (votes / totalVotes) * 100 : 0;

                return Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  color: isSelected
                      ? Theme.of(context)
                      .primaryColor
                      .withOpacity(0.1)
                      : null,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: hasVoted
                        ? null
                        : () {
                      setState(() => selectedEntryId =
                      entry['contestantId']);
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 30,
                                backgroundColor: _getRandomColor(),
                                backgroundImage: entry['imageUrl']
                                    ?.isNotEmpty ==
                                    true
                                    ? NetworkImage(entry['imageUrl'])
                                    : null,
                                child: entry['imageUrl']?.isEmpty ??
                                    true
                                    ? Text(
                                  entry['contestantName']
                                      ?.isNotEmpty ==
                                      true
                                      ? entry['contestantName']
                                  [0]
                                      : '?',
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                )
                                    : null,
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      entry['contestantName'] ??
                                          'Unknown',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '$votes vote${votes != 1 ? 's' : ''}',
                                      style: TextStyle(
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                    if (entry['timestamp'] != null)
                                      Text(
                                        _formatDate(entry['timestamp']
                                        as Timestamp?),
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[500],
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              if (isSelected)
                                const Icon(Icons.check_circle,
                                    color: Colors.green),
                            ],
                          ),
                          if (totalVotes > 0)
                            Column(
                              children: [
                                const SizedBox(height: 12),
                                LinearProgressIndicator(
                                  value: votePercentage / 100,
                                  backgroundColor: Colors.grey[200],
                                  color:
                                  Theme.of(context).primaryColor,
                                  minHeight: 8,
                                  borderRadius:
                                  BorderRadius.circular(4),
                                ),
                                const SizedBox(height: 4),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    '${votePercentage.toStringAsFixed(1)}% of total votes',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (!hasVoted)
            Padding(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton(
                onPressed: isSubmitting || selectedEntryId == null
                    ? null
                    : _submitVote,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: isSubmitting
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Text(
                  'SUBMIT VOTE',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
