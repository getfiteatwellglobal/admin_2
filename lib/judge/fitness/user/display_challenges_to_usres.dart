import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

class DisplayChallengesToUsers extends StatefulWidget {
  final String challengeId;

  const DisplayChallengesToUsers({super.key, required this.challengeId});

  @override
  State<DisplayChallengesToUsers> createState() => _DisplayChallengesToUsersState();
}

class _DisplayChallengesToUsersState extends State<DisplayChallengesToUsers> {
  late DocumentReference challengeRef;
  Map<String, dynamic>? challengeData;
  bool isLoading = true;
  String? error;
  int daysRemaining = 40;
  int currentDay = 1;
  int streak = 0;
  double totalMiles = 0;
  int participantsCount = 0;
  bool isParticipant = false;
  bool todayCompleted = false;
  bool isMarkingComplete = false;
  int totalPoints = 0;
  DateTime? _selectedDay;
  List<Map<String, dynamic>> _dailyProgress = [];
  CalendarFormat _calendarFormat = CalendarFormat.week;
  DateTime _focusedDay = DateTime.now();
  StreamSubscription<DocumentSnapshot>? _progressSubscription;

  @override
  void initState() {
    super.initState();
    challengeRef = FirebaseFirestore.instance
        .collection('fitnessChallenges')
        .doc(widget.challengeId);
    _loadChallengeData();
    _selectedDay = DateTime.now();
  }

  @override
  void dispose() {
    _progressSubscription?.cancel();
    super.dispose();
  }

  Future<void> _loadChallengeData() async {
    try {
      final snapshot = await challengeRef.get();

      if (!snapshot.exists) {
        setState(() {
          error = 'Challenge not found';
          isLoading = false;
        });
        return;
      }

      final data = snapshot.data() as Map<String, dynamic>;
      final userId = FirebaseAuth.instance.currentUser!.uid;
      final participants = List<String>.from(data['participants'] ?? []);

      if (!participants.contains(userId)) {
        setState(() {
          error = 'You are not a participant in this challenge.';
          isLoading = false;
        });
        return;
      }

      // Set up real-time listener for progress updates
      _setupProgressListener(userId);

      final now = DateTime.now();
      final startDate = (data['startDate'] as Timestamp).toDate();

      currentDay = now.difference(startDate).inDays + 1;
      daysRemaining = 40 - currentDay + 1;

      await _loadUserProgress(userId);

      setState(() {
        challengeData = data;
        participantsCount = participants.length;
        isParticipant = true;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        error = 'Failed to load challenge: $e';
        isLoading = false;
      });
    }
  }

  void _setupProgressListener(String userId) {
    _progressSubscription = challengeRef
        .collection('participantProgress')
        .doc(userId)
        .snapshots()
        .listen((snapshot) {
      if (snapshot.exists) {
        _processProgressData(snapshot.data()!);
      }
    });
  }

  void _processProgressData(Map<String, dynamic> data) {
    final completedDays = Map<String, dynamic>.from(data['completedDays'] ?? {});
    final newTotalPoints = data['totalPoints'] ?? 0;

    // Convert to our list format
    final newDailyProgress = <Map<String, dynamic>>[];
    completedDays.forEach((dateStr, dayData) {
      newDailyProgress.add({
        'date': dateStr,
        ...Map<String, dynamic>.from(dayData)
      });
    });

    // Check today's completion
    final todayKey = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final newTodayCompleted = completedDays[todayKey]?['completed'] ?? false;

    // Calculate streak
    int currentStreak = 0;
    double miles = 0;
    final now = DateTime.now();

    for (int i = 0; i < currentDay; i++) {
      final date = now.subtract(Duration(days: i));
      final dateKey = DateFormat('yyyy-MM-dd').format(date);
      if (completedDays[dateKey]?['completed'] == true) {
        currentStreak = i == 0 ? 1 : currentStreak + 1;
        miles += 1;
      } else {
        break;
      }
    }

    if (mounted) {
      setState(() {
        _dailyProgress = newDailyProgress;
        totalPoints = newTotalPoints;
        todayCompleted = newTodayCompleted;
        streak = currentStreak;
        totalMiles = miles;
      });
    }
  }

  Future<void> _loadUserProgress(String userId) async {
    try {
      final progressRef = challengeRef.collection('participantProgress').doc(userId);
      final snapshot = await progressRef.get();

      if (snapshot.exists) {
        final data = snapshot.data()!;
        final completedDays = data['completedDays'] ?? {};

        // Convert the completedDays map to our list format
        List<Map<String, dynamic>> progressList = [];
        completedDays.forEach((dateStr, dayData) {
          progressList.add({
            'date': dateStr,
            ...Map<String, dynamic>.from(dayData)
          });
        });

        // Check today's completion
        final todayKey = DateFormat('yyyy-MM-dd').format(DateTime.now());
        final todayCompletedData = progressList.any((entry) =>
        entry['date'] == todayKey && entry['completed'] == true);

        setState(() {
          _dailyProgress = progressList;
          totalPoints = data['totalPoints'] ?? 0;
          todayCompleted = todayCompletedData;
        });
      }
    } catch (e) {
      print('Error loading progress: $e');
    }
  }

  Future<void> _toggleDayCompletion(bool value) async {
    if (isMarkingComplete) return;

    setState(() {
      isMarkingComplete = true;
    });

    try {
      final userId = FirebaseAuth.instance.currentUser!.uid;
      final today = DateTime.now();
      final todayKey = DateFormat('yyyy-MM-dd').format(today);
      final progressRef = challengeRef.collection('participantProgress').doc(userId);

      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final snapshot = await transaction.get(progressRef);
        final existingData = snapshot.exists ? snapshot.data()! : {};
        final completedDays = Map<String, dynamic>.from(existingData['completedDays'] ?? {});
        final currentTotalPoints = existingData['totalPoints'] ?? 0;

        if (value) {
          completedDays[todayKey] = {
            'completed': true,
            'points': 5,
            'task': challengeData?['type'] ?? '1 Mile Run',
            'timestamp': FieldValue.serverTimestamp(),
          };
        } else {
          completedDays.remove(todayKey);
        }

        final newTotalPoints = value
            ? currentTotalPoints + 5
            : (currentTotalPoints - 5).clamp(0, double.infinity).toInt();

        transaction.set(progressRef, {
          'completedDays': completedDays,
          'totalPoints': newTotalPoints,
          'lastUpdated': FieldValue.serverTimestamp(),
          'userId': userId,
        }, SetOptions(merge: true));
      });

      // Update local state
      setState(() {
        todayCompleted = value;
        totalPoints = value ? totalPoints + 5 : totalPoints - 5;

        if (value) {
          streak++;
          totalMiles++;
          // Add or update today's entry in _dailyProgress
          final existingIndex = _dailyProgress.indexWhere((entry) => entry['date'] == todayKey);
          if (existingIndex >= 0) {
            _dailyProgress[existingIndex] = {
              'date': todayKey,
              'completed': true,
              'points': 5,
              'task': challengeData?['type'] ?? '1 Mile Run'
            };
          } else {
            _dailyProgress.add({
              'date': todayKey,
              'completed': true,
              'points': 5,
              'task': challengeData?['type'] ?? '1 Mile Run'
            });
          }
        } else {
          streak = streak > 0 ? streak - 1 : 0;
          totalMiles = totalMiles > 0 ? totalMiles - 1 : 0;
          // Remove today's entry from _dailyProgress
          _dailyProgress.removeWhere((entry) => entry['date'] == todayKey);
        }
        isMarkingComplete = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(value ? 'Earned 5 points!' : 'Removed 5 points')),
      );
    } catch (e) {
      setState(() {
        isMarkingComplete = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (error != null) {
      return Scaffold(
        body: Center(child: Text(error!)),
      );
    }

    if (challengeData == null) {
      return Scaffold(
        body: const Center(child: Text('No challenge data available')),
      );
    }

    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeaderSection(),
              const SizedBox(height: 20),
              _buildChallengeCard(),
              const SizedBox(height: 20),
              _buildCalendarView(),
              const SizedBox(height: 20),
              _buildProgressSection(),
              const SizedBox(height: 20),
              _buildActionButtons(),
              const SizedBox(height: 20),
              if (isParticipant) _buildDailyCompletion(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          challengeData?['name'] ?? 'Challenge',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
        ),
        const SizedBox(height: 5),
        Text(
          challengeData?['description'] ?? '',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildChallengeCard() {
    final dateFormat = DateFormat('MMM d, yyyy');
    final startDate = (challengeData?['startDate'] as Timestamp?)?.toDate();
    final endDate = (challengeData?['endDate'] as Timestamp?)?.toDate();

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            if (startDate != null && endDate != null) ...[
              Row(
                children: [
                  const Icon(Icons.calendar_today, size: 18, color: Colors.blue),
                  const SizedBox(width: 8),
                  Text(
                    '${dateFormat.format(startDate)} - ${dateFormat.format(endDate)}',
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            _buildInfoRow(Icons.emoji_events, 'Rewards: ${challengeData?['rewards'] ?? ''}'),
            _buildInfoRow(Icons.people, 'Participants: $participantsCount'),
            _buildInfoRow(Icons.leaderboard, 'Leaderboard: ${challengeData?['leaderboardType'] ?? ''}'),
            _buildInfoRow(Icons.fitness_center, 'Fitness Level: ${challengeData?['fitnessLevel'] ?? ''}'),
            _buildInfoRow(Icons.phone_android, 'Tracking: ${challengeData?['submissionMethod'] ?? ''}'),
            _buildInfoRow(Icons.rule, 'Rules: ${challengeData?['rules'] ?? ''}'),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.blue),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14, overflow: TextOverflow.ellipsis))),
        ],
      ),
    );
  }

  Widget _buildProgressSection() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Your Progress',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    height: 150,
                    width: 150,
                    child: CircularProgressIndicator(
                      value: currentDay / 40,
                      strokeWidth: 10,
                      backgroundColor: Colors.grey[200],
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$daysRemaining Days',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
                      ),
                      const Text(
                        'Remaining',
                        style: TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildStreakRow(),
            const SizedBox(height: 16),
            _buildDailyGoal(),
            const SizedBox(height: 16),
            const Text(
              'Your Status',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildStatRow('Total Points', '$totalPoints pts'),
            _buildStatRow('Total Miles Completed', '$totalMiles'),
            _buildStatRow('Days Completed', '$currentDay/40'),
            // _buildStatRow('Current Position', '#1'),
          ],
        ),
      ),
    );
  }

  Widget _buildCalendarView() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TableCalendar(
              firstDay: (challengeData?['startDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
              lastDay: (challengeData?['endDate'] as Timestamp?)?.toDate() ?? DateTime.now().add(Duration(days: 40)),
              focusedDay: _focusedDay,
              calendarFormat: _calendarFormat,
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
              },
              onFormatChanged: (format) {
                setState(() {
                  _calendarFormat = format;
                });
              },
              calendarBuilders: CalendarBuilders(
                markerBuilder: (context, date, events) {
                  final dateKey = DateFormat('yyyy-MM-dd').format(date);
                  // Find if any progress entry matches this date
                  final hasEntry = _dailyProgress.any((entry) =>
                  entry['date'] == dateKey && entry['completed'] == true);

                  if (hasEntry) {
                    return Positioned(
                      bottom: 1,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                        ),
                        width: 8,
                        height: 8,
                      ),
                    );
                  }
                  return SizedBox.shrink();
                },
              ),
            ),
            SizedBox(height: 16),
            if (_selectedDay != null) _buildDayDetails(_selectedDay!),
          ],
        ),
      ),
    );
  }

  Widget _buildDayDetails(DateTime day) {
    final dateKey = DateFormat('yyyy-MM-dd').format(day);
    // Find the entry for this date
    Map<String, dynamic>? dayData;
    try {
      dayData = _dailyProgress.firstWhere(
            (entry) => entry['date'] == dateKey,
        orElse: () => {},
      );
    } catch (e) {
      dayData = {};
    }

    final dateFormat = DateFormat('MMMM d, yyyy');
    final isToday = isSameDay(day, DateTime.now());

    return Column(
      children: [
        Text(
          dateFormat.format(day),
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        SizedBox(height: 8),
        if (dayData != null && dayData.isNotEmpty && dayData['completed'] == true)
          Column(
            children: [
              ListTile(
                leading: Icon(Icons.check_circle, color: Colors.green),
                title: Text('Task Completed'),
                subtitle: Text(dayData['task'] ?? '1 Mile Run'),
                trailing: Text('+${dayData['points'] ?? 5} pts'),
              ),
              if (dayData['notes'] != null)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text(dayData['notes']!),
                ),
            ],
          )
        else if (isToday)
          Text('No task completed yet for today')
        else
          Text('No task completed on this day'),
      ],
    );
  }

  Widget _buildStreakRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.local_fire_department,
          color: streak > 0 ? Colors.orange : Colors.grey,
        ),
        const SizedBox(width: 5),
        Text(
          'Current Streak: $streak days',
          style: const TextStyle(fontSize: 16),
        ),
      ],
    );
  }

  Widget _buildDailyGoal() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Today's Goal:",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Checkbox(
              value: todayCompleted,
              onChanged: isParticipant
                  ? (value) => _toggleDayCompletion(value ?? false)
                  : null,
            ),
            const SizedBox(width: 8),
            Text('${challengeData?['type'] ?? ''}'),
          ],
        ),
      ],
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Expanded(
          child: ElevatedButton.icon(
            icon: const Icon(Icons.leaderboard),
            onPressed: () {
              // Navigate to leaderboard
            },
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            label: const Text('Leaderboard'),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ElevatedButton.icon(
            icon: const Icon(Icons.share),
            onPressed: () {
              // Share challenge
            },
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            label: const Text('Share'),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ElevatedButton.icon(
            icon: const Icon(Icons.person_add),
            onPressed: () {
              // Invite friends
            },
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            label: const Text('Invite'),
          ),
        ),
      ],
    );
  }

  Widget _buildDailyCompletion() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              todayCompleted ? 'You earned 5 coins today!' : 'Complete today to earn 5 coins!',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: todayCompleted || isMarkingComplete
                  ? null
                  : () => _toggleDayCompletion(true),
              child: isMarkingComplete
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(todayCompleted ? 'Completed Today' : 'Mark Day Complete'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
                backgroundColor: todayCompleted ? Colors.grey : Colors.blue,
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _getMotivationalMessage(),
              style: TextStyle(
                fontSize: 14,
                fontStyle: FontStyle.italic,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getMotivationalMessage() {
    if (todayCompleted) {
      return 'Great job! Keep it up!';
    }

    if (currentDay == 1) {
      return 'First step to greatness!';
    } else if (currentDay < 10) {
      return 'You\'re just getting started!';
    } else if (currentDay < 20) {
      return 'You\'re building momentum!';
    } else if (currentDay < 30) {
      return 'You\'re over halfway there!';
    } else if (currentDay < 40) {
      return 'Almost there! Finish strong!';
    } else {
      return 'Final day! Make it count!';
    }
  }
}
