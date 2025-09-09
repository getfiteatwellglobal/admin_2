import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

class LogWorkoutScreen extends StatefulWidget {
  const LogWorkoutScreen({super.key});

  @override
  State<LogWorkoutScreen> createState() => _LogWorkoutScreenState();
}

class _LogWorkoutScreenState extends State<LogWorkoutScreen> {
  DateTime _selectedDate = DateTime.now();
  late Future<HealthData?> _futureHealthData;
  CalendarFormat _calendarFormat = CalendarFormat.month;
  final List<DateTime> _datesWithData = [];
  final Map<String, List<Map<String, dynamic>>> _coachScheduleByDate = {};

  @override
  void initState() {
    super.initState();
    _futureHealthData = fetchHealthData();
    fetchChallenges();
  }

  Future<void> fetchChallenges() async {
    final userId = FirebaseAuth.instance.currentUser!.uid;

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('coachChallenges')
          .where('clientId', isEqualTo: userId)
          .get();

      if (snapshot.docs.isEmpty) {
        print("No challenges found for this user.");
        return;
      }

      for (var doc in snapshot.docs) {
        final challengeId = doc.id;
        await fetchCoachChallengeSchedule(challengeId);
      }
    } catch (e) {
      print("Error fetching challenges: $e");
    }
  }

  Future<HealthData?> fetchHealthData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;

    try {
      final doc = await FirebaseFirestore.instance
          .collection('healthkittarget')
          .doc(user.uid)
          .get();

      if (doc.exists) {
        final data = doc.data()!;

        // Clear existing dates
        _datesWithData.clear();

        // Get dates from activities if they exist
        if (data['activities'] != null && data['activities'] is List) {
          for (var activity in data['activities']) {
            if (activity['date'] != null) {
              final activityDate = (activity['date'] as Timestamp).toDate();
              if (!_datesWithData.any((d) => isSameDay(d, activityDate))) {
                _datesWithData.add(activityDate);
              }
            }
          }
        }

        return HealthData.fromMap(data);
      }
    } catch (e) {
      print('Error fetching health data: $e');
    }
    return null;
  }

  Future<void> fetchCoachChallengeSchedule(String challengeId) async {
    try {
      final query = await FirebaseFirestore.instance
          .collection('coachChallengeSchedules')
          .where('challengeId', isEqualTo: challengeId)
          .get();

      final schedule = <String, List<Map<String, dynamic>>>{};

      for (var doc in query.docs) {
        final data = doc.data();
        if (data['date'] != null && data['exercises'] != null) {
          final date = (data['date'] as Timestamp).toDate();
          final dateKey = DateFormat('yyyy-MM-dd').format(date);
          final exercises = List<Map<String, dynamic>>.from(data['exercises'] ?? []);

          if (schedule.containsKey(dateKey)) {
            schedule[dateKey]!.addAll(exercises);
          } else {
            schedule[dateKey] = exercises;
          }
        }
      }

      setState(() {
        for (final entry in schedule.entries) {
          if (_coachScheduleByDate.containsKey(entry.key)) {
            _coachScheduleByDate[entry.key]!.addAll(entry.value);
          } else {
            _coachScheduleByDate[entry.key] = List<Map<String, dynamic>>.from(entry.value);
          }
        }
      });
    } catch (e) {
      print('Error loading schedule for challenge $challengeId: $e');
    }
  }

  Future<void> logWorkoutToFirestore({
    required String type, // 'self' or 'coach'
    required Map<String, dynamic> data,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final logData = {
      'userId': user.uid,
      'date': Timestamp.fromDate(_selectedDate),
      'type': type,
      'data': data,
      'loggedAt': FieldValue.serverTimestamp(),
    };

    await FirebaseFirestore.instance.collection('loggedWorkout').add(logData);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Workout logged successfully!")),
    );
  }


  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Workout Log"),
          bottom: const TabBar(
            tabs: [
              Tab(text: "Workout Plan"),
              Tab(text: "Logged Workouts"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildWorkoutPlanTab(),
            _buildWorkoutLogTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildWorkoutPlanTab() {
    final selectedDateKey = DateFormat('yyyy-MM-dd').format(_selectedDate);
    final coachExercises = _coachScheduleByDate[selectedDateKey] ?? [];

    return Column(
      children: [
        Card(
          margin: const EdgeInsets.all(8),
          elevation: 4,
          child: TableCalendar(
            focusedDay: _selectedDate,
            firstDay: DateTime(2023),
            lastDay: DateTime.now().add(const Duration(days: 365)),
            calendarFormat: _calendarFormat,
            onFormatChanged: (format) =>
                setState(() => _calendarFormat = format),
            selectedDayPredicate: (day) => isSameDay(day, _selectedDate),
            onDaySelected: (selectedDay, focusedDay) => setState(() {
              _selectedDate = selectedDay;
            }),
            calendarBuilders: CalendarBuilders(
              markerBuilder: (context, date, events) {
                final dateKey = DateFormat('yyyy-MM-dd').format(date);
                final isHealthData =
                _datesWithData.any((d) => isSameDay(d, date));
                final isCoachExercise =
                _coachScheduleByDate.containsKey(dateKey);

                if (!isHealthData && !isCoachExercise) return null;

                return Positioned(
                  bottom: 1,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (isHealthData)
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: Colors.orange,
                            shape: BoxShape.circle,
                          ),
                        ),
                      if (isCoachExercise)
                        Container(
                          width: 6,
                          height: 6,
                          margin: const EdgeInsets.only(left: 2),
                          decoration: const BoxDecoration(
                            color: Colors.green,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
            calendarStyle: CalendarStyle(
              selectedDecoration: const BoxDecoration(
                color: Colors.black,
                shape: BoxShape.circle,
              ),
              todayDecoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.5),
                shape: BoxShape.circle,
              ),
            ),
            headerStyle: HeaderStyle(
              formatButtonVisible: true,
              titleCentered: true,
              formatButtonDecoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(20),
              ),
              formatButtonTextStyle: const TextStyle(color: Colors.white),
            ),
          ),
        ),
        Expanded(
          child: FutureBuilder<HealthData?>(
            future: _futureHealthData,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(child: Text('Error: \${snapshot.error}'));
              }

              final data = snapshot.data;
              final filteredActivities = (data?.activities ?? []).where((activity) {
                if (activity['date'] == null) return false;
                final activityDate = (activity['date'] as Timestamp).toDate();
                return isSameDay(activityDate, _selectedDate);
              }).toList();

              final hasWorkoutLog = filteredActivities.isNotEmpty;
              final hasCoachExercises = coachExercises.isNotEmpty;

              if (!hasWorkoutLog && !hasCoachExercises) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.fitness_center, size: 50, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        "No workouts for ${DateFormat('MMM d, yyyy').format(_selectedDate)}",
                        style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () async {
                  setState(() {
                    _futureHealthData = fetchHealthData();
                  });
                },
                child: ListView(
                  padding: const EdgeInsets.all(8),
                  children: [
                    if (hasWorkoutLog) ...[
                      const Text("Your Activities:", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      ...filteredActivities.map((activity) {
                        final activityDate = (activity['date'] as Timestamp).toDate();
                        return _buildActivityCard(activity, activityDate);
                      }),
                      const SizedBox(height: 16),
                    ],
                    if (hasCoachExercises) ...[
                      const Text("Coach's Scheduled Exercises:", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      ...coachExercises.map((e) => Card(
                        child: ListTile(
                          leading: const Icon(Icons.fitness_center),
                          title: Text('${e['exercise']} - ${e['sets']} sets x ${e['reps']} reps'),
                          subtitle: Align( alignment: Alignment.centerLeft,child: TextButton(onPressed: (){
                            _showEditCoachLogDialog(e);
                          }, child: Text("Log Workout"))),
                        ),
                      )),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildWorkoutLogTab() {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return const Center(child: Text('User not found'));

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('loggedWorkout')
          .where('userId', isEqualTo: userId)
          .orderBy('date', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.history, size: 48, color: Colors.grey),
                SizedBox(height: 12),
                Text("No workouts logged yet"),
              ],
            ),
          );
        }

        final docs = snapshot.data!.docs;

        // Group logs by date
        final Map<String, List<Map<String, dynamic>>> groupedLogs = {};
        final Map<String, double> totalCaloriesByDate = {};

        for (var doc in docs) {
          final data = doc.data() as Map<String, dynamic>;
          final loggedAt = (data['date'] as Timestamp).toDate();
          final dateKey = DateFormat('yyyy-MM-dd').format(loggedAt);

          final calories = data['data']?['caloriesBurned'] ?? 0.0;
          if (!groupedLogs.containsKey(dateKey)) {
            groupedLogs[dateKey] = [];
            totalCaloriesByDate[dateKey] = 0.0;
          }

          groupedLogs[dateKey]!.add(data);
          totalCaloriesByDate[dateKey] =
              totalCaloriesByDate[dateKey]! + (calories is num ? calories.toDouble() : 0.0);
        }

        final sortedKeys = groupedLogs.keys.toList()
          ..sort((a, b) => b.compareTo(a));

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: sortedKeys.length,
          itemBuilder: (context, index) {
            final dateKey = sortedKeys[index];
            final logs = groupedLogs[dateKey]!;
            final totalCalories = totalCaloriesByDate[dateKey] ?? 0;

            return Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 2,
              margin: const EdgeInsets.symmetric(vertical: 6),
              child: ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                childrenPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                title: Text(
                  '$dateKey - Total: ${totalCalories.toStringAsFixed(1)} kcal',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                children: logs.map((log) {
                  final type = log['type'] ?? '';
                  final data = log['data'] as Map<String, dynamic>;

                  if (type == 'self') {
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 4),
                      title: Text("${data['activity'] ?? 'Activity'} - ${data['caloriesBurned'] ?? 0} kcal"),
                      subtitle: Text("Duration: ${data['duration'] ?? 'N/A'} mins"),
                    );
                  } else {
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 4),
                      title: Text("${data['exercise'] ?? 'Exercise'}"),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Sets: ${data['sets']} / ${data['originalSets']}"),
                          Text("Reps: ${data['reps']} / ${data['originalReps']}"),
                        ],
                      ),
                    );
                  }
                }).toList(),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildActivityCard(Map<String, dynamic> activity, DateTime? docDate) {
    final name = activity['activity']?.toString() ?? 'Unknown Activity';
    final calories = activity['caloriesBurned']?.toDouble() ?? 0.0;
    final duration = activity['duration']?.toInt() ?? 0;
    final steps = activity['stepsTaken']?.toInt() ?? 0;
    final water = activity['waterIntake']?.toDouble() ?? 0.0;
    final sleep = activity['sleepHours']?.toDouble() ?? 0.0;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _getActivityIcon(name),
                  color: Colors.black,
                  size: 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (docDate != null)
              Text(
                DateFormat('MMM d, yyyy - h:mm a').format(docDate),
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
              ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildMetricTile(
                    '${duration.toString()} min', 'Duration', Icons.timer),
                _buildMetricTile('${calories.toStringAsFixed(1)} kcal',
                    'Burned', Icons.local_fire_department),
              ],
            ),
            const SizedBox(height: 8),
            if (steps > 0 || water > 0 || sleep > 0)
              Column(
                children: [
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (steps > 0)
                        _buildMetricTile(
                            steps.toString(), 'Steps', Icons.directions_walk),
                      if (water > 0)
                        _buildMetricTile('${water.toStringAsFixed(1)} L',
                            'Water', Icons.water_drop),
                      if (sleep > 0)
                        _buildMetricTile('${sleep.toStringAsFixed(1)} hrs',
                            'Sleep', Icons.bedtime),
                    ],
                  ),
                ],
              ),
            TextButton(onPressed: () async{
              await logWorkoutToFirestore(type: 'self', data: activity);
            }, child: Text('Log Workout'))
          ],
        ),
      ),
    );
  }

  Widget _buildMetricTile(String value, String label, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 20, color: Colors.black),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      ],
    );
  }

  IconData _getActivityIcon(String activityName) {
    switch (activityName.toLowerCase()) {
      case 'bicycling':
        return Icons.directions_bike;
      case 'basketball':
        return Icons.sports_basketball;
      case 'running':
        return Icons.directions_run;
      case 'swimming':
        return Icons.pool;
      case 'walking':
        return Icons.directions_walk;
      default:
        return Icons.fitness_center;
    }
  }

  void _showEditCoachLogDialog(Map<String, dynamic> exercise) {
    final TextEditingController _setsController =
    TextEditingController(text: exercise['sets']?.toString() ?? '');
    final TextEditingController _repsController =
    TextEditingController(text: exercise['reps']?.toString() ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log Coach Workout'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Exercise: ${exercise['exercise']}'),
            const SizedBox(height: 12),
            TextField(
              controller: _setsController,
              decoration: const InputDecoration(labelText: 'Sets Completed'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: _repsController,
              decoration: const InputDecoration(labelText: 'Reps Per Set'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final updated = {
                'exercise': exercise['exercise'],
                'sets': int.tryParse(_setsController.text) ?? 0,
                'reps': int.tryParse(_repsController.text) ?? 0,
                'originalSets': exercise['sets'],
                'originalReps': exercise['reps'],
              };
              await logWorkoutToFirestore(type: 'coach', data: updated);
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

}

class HealthData {
  final double totalCaloriesBurned;
  final double weight;
  final double height;
  final List<Map<String, dynamic>> activities;
  final DateTime? createdAt;

  HealthData({
    required this.totalCaloriesBurned,
    required this.weight,
    required this.height,
    required this.activities,
    required this.createdAt,
  });

  factory HealthData.fromMap(Map<String, dynamic> map) {
    List<Map<String, dynamic>> filteredActivities = [];
    if (map['activities'] != null && map['activities'] is List) {
      filteredActivities = List<Map<String, dynamic>>.from(
        map['activities'].where((a) => a['activity'] != null),
      );
    }

    return HealthData(
      totalCaloriesBurned: (map['totalCaloriesBurned'] ?? 0).toDouble(),
      weight: (map['weight'] ?? 0).toDouble(),
      height: (map['height'] ?? 0).toDouble(),
      activities: filteredActivities,
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as Timestamp).toDate()
          : null,
    );
  }
}

