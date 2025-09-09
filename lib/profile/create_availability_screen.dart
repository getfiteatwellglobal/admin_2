import 'package:add_2_calendar/add_2_calendar.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class CreateAvailabilityScreen extends StatefulWidget {
  const CreateAvailabilityScreen({super.key});

  @override
  State<CreateAvailabilityScreen> createState() => _CreateAvailabilityScreenState();
}

class _CreateAvailabilityScreenState extends State<CreateAvailabilityScreen> {
  // Initialize with all days and time slots
  final Map<String, List<bool>> availability = {
    'Monday': [false, false, false, false],
    'Tuesday': [false, false, false, false],
    'Wednesday': [false, false, false, false],
    'Thursday': [false, false, false, false],
    'Friday': [false, false, false, false],
    'Saturday': [false, false, false, false],
    'Sunday': [false, false, false, false],
  };

  // Time periods for each day
  final List<String> timePeriods = ['Morning', 'Afternoon', 'Evening', 'Night'];
  late String _selectedDay; // Changed to late initialization
  final TextEditingController notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedDay = availability.keys.first;
    _fetchAvailability();
  }

  String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }

  void _fetchAvailability() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    final snapshot = await FirebaseFirestore.instance
        .collection('userAvailability')
        .doc(user.uid)
        .get();

    if (snapshot.exists) {
      final data = snapshot.data();
      if (data != null) {
        final weeklyAvailability = Map<String, dynamic>.from(data['weeklyAvailability'] ?? {});
        final notes = data['notes'] ?? '';

        // Map Firestore data to your local availability Map
        weeklyAvailability.forEach((day, periods) {
          if (availability.containsKey(_capitalize(day))) {
            List<bool> updatedSlots = [false, false, false, false];
            List<dynamic> periodsList = periods as List<dynamic>;

            for (var period in periodsList) {
              final index = timePeriods.indexWhere(
                    (p) => p.toLowerCase() == period.toString().toLowerCase(),
              );
              if (index != -1) {
                updatedSlots[index] = true;
              }
            }
            availability[_capitalize(day)] = updatedSlots;
          }
        });

        notesController.text = notes;

        setState(() {}); // Refresh UI
      }
    }
  }

  void _saveAvailability() async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User not logged in')),
        );
        return;
      }

      // Map your availability to the desired format
      Map<String, List<String>> formattedAvailability = {};

      availability.forEach((day, slots) {
        List<String> availablePeriods = [];
        for (int i = 0; i < slots.length; i++) {
          if (slots[i]) {
            availablePeriods.add(timePeriods[i].toLowerCase()); // "morning", "afternoon" etc.
          }
        }
        formattedAvailability[day.toLowerCase()] = availablePeriods;
      });

      // Prepare final data
      Map<String, dynamic> data = {
        'userId': user.uid,
        'weeklyAvailability': formattedAvailability,
        'notes': notesController.text.trim(),
        'syncedCalendar': true,
      };

      // Save to Firestore
      await FirebaseFirestore.instance.collection('userAvailability').doc(user.uid).set(data);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Weekly availability saved')),
      );
      _addAvailabilityToCalendar();

    } catch (e) {
      debugPrint('Error saving availability: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save availability: $e')),
      );
    }
  }

  void _addAvailabilityToCalendar() {
    final now = DateTime.now();

    for (var entry in availability.entries) {
      final day = entry.key;
      final slots = entry.value;

      for (int i = 0; i < slots.length; i++) {
        if (slots[i]) {
          String period = timePeriods[i];

          DateTime eventDate = _getNextWeekdayDate(day, period);

          final Event event = Event(
            title: 'Available - $day $period',
            description: notesController.text.trim(),
            location: '', // optional
            startDate: eventDate,
            endDate: eventDate.add(const Duration(hours: 1)),
            allDay: false,
          );

          Add2Calendar.addEvent2Cal(event);
        }
      }
    }
  }

  DateTime _getNextWeekdayDate(String weekday, String period) {
    final now = DateTime.now();
    final weekdays = {
      'Monday': DateTime.monday,
      'Tuesday': DateTime.tuesday,
      'Wednesday': DateTime.wednesday,
      'Thursday': DateTime.thursday,
      'Friday': DateTime.friday,
      'Saturday': DateTime.saturday,
      'Sunday': DateTime.sunday,
    };

    int desiredWeekday = weekdays[weekday] ?? DateTime.monday;
    int currentWeekday = now.weekday;

    int daysUntilNext = (desiredWeekday - currentWeekday) % 7;
    if (daysUntilNext == 0) daysUntilNext = 7; // if today, push to next week

    DateTime baseDate = now.add(Duration(days: daysUntilNext));

    // Set specific times based on the period
    switch (period.toLowerCase()) {
      case 'morning':
        return DateTime(baseDate.year, baseDate.month, baseDate.day, 9, 0);
      case 'afternoon':
        return DateTime(baseDate.year, baseDate.month, baseDate.day, 13, 0);
      case 'evening':
        return DateTime(baseDate.year, baseDate.month, baseDate.day, 17, 0);
      case 'night':
        return DateTime(baseDate.year, baseDate.month, baseDate.day, 20, 0);
      default:
        return baseDate;
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Set Availability'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10.0),
            child: ElevatedButton(
              onPressed: _saveAvailability,
              child: const Text(
                'Save',
                style: TextStyle(color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header text
            const Padding(
              padding: EdgeInsets.only(bottom: 16.0),
              child: Text(
                'Set your weekly availability',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            // Days of week tabs
            _buildDayTabs(),

            // Time slots grid for selected day
            Expanded(
              child: _buildTimeSlotsGrid(),
            ),

            // Add Notes section
            Padding(
              padding: const EdgeInsets.only(top: 16.0),
              child: TextField(
                controller: notesController,
                decoration: const InputDecoration(
                  labelText: 'Add Notes',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                ),
                maxLines: 3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDayTabs() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: availability.keys.map((day) {
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text(day),
              selected: _selectedDay == day,
              onSelected: (selected) {
                setState(() {
                  _selectedDay = day;
                });
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTimeSlotsGrid() {
    // Safe access to the selected day's availability
    final dayAvailability = availability[_selectedDay] ?? [false, false, false, false];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Day header
        Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: Text(
            _selectedDay,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),

        // Time slots
        Expanded(
          child: GridView.count(
            crossAxisCount: 2,
            childAspectRatio: 3,
            children: timePeriods.map((period) {
              final index = timePeriods.indexOf(period);
              final isSelected = index < dayAvailability.length ? dayAvailability[index] : false;

              return GestureDetector(
                onTap: () {
                  setState(() {
                    if (index < dayAvailability.length) {
                      dayAvailability[index] = !dayAvailability[index];
                    }
                  });
                },
                child: Card(
                  color: isSelected ? Colors.green[100] : null,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.green : Colors.grey[200],
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected ? Colors.green : Colors.grey,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              '✓',
                              style: TextStyle(
                                color: isSelected ? Colors.white : Colors.transparent,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(period),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    notesController.dispose();
    super.dispose();
  }
}
