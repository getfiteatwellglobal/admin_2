import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AdminUserAvailabilityScreen extends StatefulWidget {
  const AdminUserAvailabilityScreen({Key? key}) : super(key: key);

  @override
  State<AdminUserAvailabilityScreen> createState() =>
      _AdminUserAvailabilityScreenState();
}

class _AdminUserAvailabilityScreenState
    extends State<AdminUserAvailabilityScreen> {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  // usersData: key = userId, value = map including availability info
  Map<String, Map<String, dynamic>> usersData = {};
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchUsersAvailability();
  }

  Future<void> _fetchUsersAvailability() async {
    setState(() {
      isLoading = true;
    });

    try {
      final snapshot = await firestore.collection('userAvailability').get();

      if (snapshot.docs.isEmpty) {
        setState(() {
          usersData = {};
          isLoading = false;
        });
        return;
      }

      Map<String, Map<String, dynamic>> allUsersData = {};

      for (var userDoc in snapshot.docs) {
        final userId = userDoc.id;
        final userData = userDoc.data();

        // Assuming you store name/email on user doc too, else fallback
        final userName = userData['user_name'] ?? 'User $userId';
        final userEmail = userData['email'] ?? 'No email';

        final availabilityMap = userData['availability'] as Map<String, dynamic>?;

        if (availabilityMap == null || availabilityMap.isEmpty) {
          // No availability stored for this user, skip or show empty
          continue;
        }

        Map<String, Map<String, dynamic>> dailyStats = {};

        availabilityMap.forEach((dateStr, dayDataRaw) {
          final dayData = Map<String, dynamic>.from(dayDataRaw);

          final startTime = _parseTimeOfDay(dayData['startTime']);
          final endTime = _parseTimeOfDay(dayData['endTime']);
          final breakStart = _parseTimeOfDay(dayData['breakTime']?['start']);
          final breakEnd = _parseTimeOfDay(dayData['breakTime']?['end']);

          if (startTime == null || endTime == null) {
            // Invalid data, skip this day
            return;
          }

          final workDuration = _timeDifference(startTime, endTime);
          Duration breakDuration = Duration.zero;

          if (breakStart != null && breakEnd != null) {
            breakDuration = _timeDifference(breakStart, breakEnd);
          }

          final netWorkDuration = workDuration - breakDuration >= Duration.zero
              ? workDuration - breakDuration
              : Duration.zero;

          dailyStats[dateStr] = {
            'startTime': startTime,
            'endTime': endTime,
            'workDuration': workDuration,
            'breakDuration': breakDuration,
            'netWorkDuration': netWorkDuration,
          };
        });

        if (dailyStats.isEmpty) {
          continue;
        }

        final now = DateTime.now();
        final currentMonth = DateTime(now.year, now.month);
        final previousMonth = DateTime(now.year, now.month - 1);

        Duration currentMonthTotal = Duration.zero;
        Duration previousMonthTotal = Duration.zero;

        dailyStats.forEach((dateStr, stats) {
          DateTime date = DateTime.parse(dateStr);
          if (date.year == currentMonth.year && date.month == currentMonth.month) {
            currentMonthTotal += stats['netWorkDuration'];
          } else if (date.year == previousMonth.year && date.month == previousMonth.month) {
            previousMonthTotal += stats['netWorkDuration'];
          }
        });

        allUsersData[userId] = {
          'name': userName,
          'email': userEmail,
          'dailyStats': dailyStats,
          'currentMonthTotal': currentMonthTotal,
          'previousMonthTotal': previousMonthTotal,
        };
      }

      setState(() {
        usersData = allUsersData;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      print('Error fetching availability: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to load user availability')),
      );
    }
  }

  TimeOfDay? _parseTimeOfDay(String? timeString) {
    if (timeString == null) return null;
    try {
      final parts = timeString.split(':');
      if (parts.length != 2) return null;
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);
      return TimeOfDay(hour: hour, minute: minute);
    } catch (_) {
      return null;
    }
  }

  Duration _timeDifference(TimeOfDay start, TimeOfDay end) {
    final startMinutes = start.hour * 60 + start.minute;
    final endMinutes = end.hour * 60 + end.minute;
    int diff = endMinutes - startMinutes;
    if (diff < 0) diff += 24 * 60; // handle overnight shifts
    return Duration(minutes: diff);
  }

  String _durationToString(Duration d) {
    final hours = d.inHours;
    final minutes = d.inMinutes % 60;
    return '${hours}h ${minutes}m';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin - User Availability'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchUsersAvailability,
          )
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : usersData.isEmpty
              ? const Center(child: Text('No users found'))
              : ListView.builder(
                  itemCount: usersData.length,
                  itemBuilder: (context, index) {
                    final userId = usersData.keys.elementAt(index);
                    final user = usersData[userId]!;

                    return ExpansionTile(
                      title: Text('${user['name']} (${user['email']})'),
                      children: [
                        _buildDailyStatsTable(user['dailyStats']),
                        const SizedBox(height: 12),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Current Month Total: ${_durationToString(user['currentMonthTotal'])}',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                'Previous Month Total: ${_durationToString(user['previousMonthTotal'])}',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                    );
                  },
                ),
    );
  }

  Widget _buildDailyStatsTable(Map<String, Map<String, dynamic>> dailyStats) {
    if (dailyStats.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(8.0),
        child: Text('No daily stats available'),
      );
    }

    final sortedDates = dailyStats.keys.toList()..sort();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: const [
          DataColumn(label: Text('Date')),
          DataColumn(label: Text('Start')),
          DataColumn(label: Text('End')),
          DataColumn(label: Text('Working Hours')),
          DataColumn(label: Text('Break')),
          DataColumn(label: Text('Net Hours')),
        ],
        rows: sortedDates.map((dateStr) {
          final stats = dailyStats[dateStr]!;

          return DataRow(cells: [
            DataCell(Text(dateStr)),
            DataCell(Text(stats['startTime']?.format(context) ?? '--:--')),
            DataCell(Text(stats['endTime']?.format(context) ?? '--:--')),
            DataCell(Text(_durationToString(stats['workDuration']))),
            DataCell(Text(_durationToString(stats['breakDuration']))),
            DataCell(Text(_durationToString(stats['netWorkDuration']))),
          ]);
        }).toList(),
      ),
    );
  }
}
