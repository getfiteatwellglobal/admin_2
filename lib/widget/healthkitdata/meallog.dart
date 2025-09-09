import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../utils/colors.dart' show AppColors;

class MealLogPage extends StatefulWidget {
  @override
  _MealLogPageState createState() => _MealLogPageState();
}

class _MealLogPageState extends State<MealLogPage> {
  final user = FirebaseAuth.instance.currentUser;
  List<DocumentSnapshot> recipes = [];
  List<DocumentSnapshot> scheduledMeals = [];
  List<DocumentSnapshot> adminScheduledMeals = [];
  List<DocumentSnapshot> weeklyScheduledMeals = [];
  double totalCalories = 0.0;

  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  Map<DateTime, List<Map<String, dynamic>>> _events = {};

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    _fetchAllMeals();
  }

  Future<void> _fetchAllMeals() async {
    try {
      QuerySnapshot recipesSnapshot = await FirebaseFirestore.instance
          .collection('userrecipes')
          .doc(user!.uid)
          .collection('recipes')
          .orderBy('createdAt', descending: true)
          .get();

      QuerySnapshot scheduledMealsSnapshot = await FirebaseFirestore.instance
          .collection('scheduledMeals')
          .where('userId', isEqualTo: user!.uid)
          .orderBy('date', descending: true)
          .get();

      QuerySnapshot adminScheduledMealsSnapshot = (await FirebaseFirestore
          .instance
          .collection('adminScheduledMeals')
          .orderBy('scheduledDate', descending: true)
          .get());

      QuerySnapshot weeklyScheduledMealsSnapshot =
          (await FirebaseFirestore.instance.collection('mealPlans').get());

      setState(() {
        recipes = recipesSnapshot.docs;
        scheduledMeals = scheduledMealsSnapshot.docs;
        adminScheduledMeals = adminScheduledMealsSnapshot.docs;
        weeklyScheduledMeals = weeklyScheduledMealsSnapshot.docs;
        _organizeAllMealsByDate();
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error fetching meals: $e')),
        );
      }
    }
  }

  void _organizeAllMealsByDate() {
    _events = {};

    for (var recipe in recipes) {
      var data = recipe.data() as Map<String, dynamic>;
      Timestamp? createdAt = data['createdAt'];
      if (createdAt != null) {
        DateTime date = createdAt.toDate();
        DateTime dateOnly = DateTime.utc(date.year, date.month, date.day);

        _events.putIfAbsent(dateOnly, () => []).add({
          'type': 'logged',
          'data': data,
          'calories': _calculateRecipeCalories(data['ingredients']),
          'documentId': recipe.id,
        });
      }
    }

    for (var meal in scheduledMeals) {
      var data = meal.data() as Map<String, dynamic>;
      Timestamp? mealDate = data['date'];
      if (mealDate != null) {
        DateTime date = mealDate.toDate();
        DateTime dateOnly = DateTime.utc(date.year, date.month, date.day);

        _events.putIfAbsent(dateOnly, () => []).add({
          'type': 'scheduled',
          'data': data,
          'documentId': meal.id,
        });
      }
    }

    for (var meal in adminScheduledMeals) {
      var data = meal.data() as Map<String, dynamic>;
      Timestamp? mealDate = data['scheduledDate'];
      if (mealDate != null) {
        DateTime date = mealDate.toDate();
        DateTime dateOnly = DateTime.utc(date.year, date.month, date.day);

        _events.putIfAbsent(dateOnly, () => []).add({
          'type': 'adminMeal',
          'data': data,
          'documentId': meal.id,
        });
      }
    }

    for (var doc in weeklyScheduledMeals) {
      final data = doc.data() as Map<String, dynamic>;

      data.forEach((day, dayMeals) {
        if (dayMeals is Map && dayMeals['date'] != null) {
          try {
            final date = DateTime.parse(dayMeals['date']);
            DateTime dateOnly = DateTime.utc(date.year, date.month, date.day);

            for (var mealType in ['breakfast', 'lunch', 'dinner', 'snacks']) {
              if (dayMeals[mealType] != null && dayMeals[mealType].isNotEmpty) {
                _events.putIfAbsent(dateOnly, () => []).add({
                  'type': 'weeklyMeal',
                  'mealType': mealType,
                  'data': dayMeals[mealType],
                  'documentId': doc.id
                });
              }
            }
          } catch (e) {
            print('Error ${e.toString()}');
          }
        }
      });
    }
  }

  double _calculateTotalCalories(List<DocumentSnapshot> recipes) {
    double total = 0.0;
    for (var recipe in recipes) {
      var data = recipe.data() as Map<String, dynamic>;
      total += _calculateRecipeCalories(data['ingredients']);
    }
    return total;
  }

  double _calculateRecipeCalories(List<dynamic>? ingredients) {
    if (ingredients == null) return 0.0;

    double totalCalories = 0.0;
    for (var ingredient in ingredients) {
      double protein = double.tryParse(ingredient['protein'].toString()) ?? 0.0;
      double carbs = double.tryParse(ingredient['carbs'].toString()) ?? 0.0;
      double fats = double.tryParse(ingredient['fat'].toString()) ?? 0.0;

      totalCalories += (protein * 4) + (carbs * 4) + (fats * 9);
    }
    return totalCalories;
  }

  Future<void> logMealEntry(
      String name, double calories, String mealType) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance.collection('loggedMeals').add({
      'userId': user.uid,
      'recipeName': name,
      'mealType': mealType.toUpperCase(),
      'calories': calories,
      'timestamp': FieldValue.serverTimestamp(),
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Meal logged successfully.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meal Planner',
            style: TextStyle(fontSize: 24, color: AppColors.primaryColor)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 1,
      ),
      body: Column(
        children: [
          TableCalendar(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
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
            onPageChanged: (focusedDay) {
              _focusedDay = focusedDay;
            },
            eventLoader: (day) {
              DateTime normalizedDay =
                  DateTime.utc(day.year, day.month, day.day);
              return _events[normalizedDay] ?? [];
            },
            calendarBuilders: CalendarBuilders(
              markerBuilder: (context, date, events) {
                if (events.isEmpty) return null;

                final hasLogged = events
                    .any((e) => e != null && e is Map && e['type'] == 'logged');
                final hasScheduled = events.any(
                    (e) => e != null && e is Map && e['type'] == 'scheduled');
                final hasAdminScheduled = events.any(
                    (e) => e != null && e is Map && e['type'] == 'adminMeal');
                final hasWeeklyMeal = events.any(
                    (e) => e != null && e is Map && e['type'] == 'weeklyMeal');

                return Positioned(
                  right: 1,
                  bottom: 1,
                  child: Row(
                    children: [
                      if (hasLogged)
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: Colors.green,
                            shape: BoxShape.circle,
                          ),
                        ),
                      if (hasScheduled)
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: Colors.blue,
                            shape: BoxShape.circle,
                          ),
                        ),
                      if (hasAdminScheduled)
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                        ),
                      if (hasWeeklyMeal)
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: Colors.purple,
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
                color: AppColors.primaryColor,
                shape: BoxShape.circle,
              ),
              todayDecoration: BoxDecoration(
                color: AppColors.primaryColor.withOpacity(0.5),
                shape: BoxShape.circle,
              ),
            ),
            headerStyle: HeaderStyle(
              formatButtonVisible: true,
              titleCentered: true,
              formatButtonDecoration: BoxDecoration(
                color: AppColors.primaryColor,
                borderRadius: BorderRadius.circular(20),
              ),
              formatButtonTextStyle: const TextStyle(color: Colors.white),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(child: _buildDayEvents()),
        ],
      ),
    );
  }

  Widget _buildDayEvents() {
    if (_selectedDay == null) return Container();

    DateTime normalizedDay = DateTime.utc(
        _selectedDay!.year, _selectedDay!.month, _selectedDay!.day);
    List<dynamic>? dayEvents = _events[normalizedDay];

    if (dayEvents == null || dayEvents.isEmpty) {
      return const Center(
          child: Text('No meals scheduled or logged for this day'));
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            'Meals for ${DateFormat('MMMM d, yyyy').format(_selectedDay!)}',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: dayEvents.length,
            itemBuilder: (context, index) {
              final event = dayEvents[index];
              return event['type'] == 'logged'
                  ? _buildLoggedMealCard(event)
                  : event['type'] == 'scheduled'
                      ? _buildScheduledMealCard(event)
                      : event['type'] == 'adminMeal'
                          ? _buildAdminScheduledMealCard(event)
                          : _buildWeeklyMealCard(event);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildLoggedMealCard(Map<String, dynamic> event) {
    final recipe = event['data'];
    final double recipeCalories = event['calories'] ?? 0.0;

    Timestamp? createdAt = recipe['createdAt'];
    String mealType = recipe['healthGoals'][0];
    String formattedTime = createdAt != null
        ? DateFormat('kk:mm').format(createdAt.toDate())
        : 'No time available';

    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Chip(
              label: Text(mealType),
              backgroundColor: Colors.grey[200],
            ),
            Text(recipe['recipeName'] ?? 'Unnamed Recipe',
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Text('Calories: $recipeCalories'),
            TextButton(
              onPressed: () => logMealEntry(
                recipe['recipeName'] ?? 'Unnamed Recipe',
                recipeCalories,
                mealType,
              ),
              child: const Text('Log Meal'),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _buildScheduledMealCard(Map<String, dynamic> event) {
    final data = event['data'];
    String? mealId = data['mealId'];
    String? restaurantId = data['restaurantId'];
    Timestamp? mealTime = data['time'];

    if (mealId == null || mealId.isEmpty) {
      return Card(
        margin: const EdgeInsets.symmetric(vertical: 8),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text('Meal ID is missing', style: TextStyle(color: Colors.red)),
            ],
          ),
        ),
      );
    }

    String timeStr = mealTime != null
        ? DateFormat('h:mm a').format(mealTime.toDate())
        : 'No time specified';

    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance
          .collection('restaurants')
          .doc(restaurantId)
          .collection('meals')
          .doc(mealId)
          .get(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: const Padding(
              padding: EdgeInsets.all(12.0),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        if (!snapshot.hasData || !snapshot.data!.exists) {
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Scheduled Meal',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black)),
                  Text(timeStr, style: TextStyle(color: Colors.grey[600])),
                  const SizedBox(height: 8),
                  Text('Meal data not found',
                      style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          );
        }

        final mealDoc = snapshot.data!;
        final mealData = mealDoc.data() as Map<String, dynamic>;

        return Card(
          margin: const EdgeInsets.symmetric(vertical: 8),
          elevation: 4,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Chip(
                  label: Text('LUNCH'),
                  backgroundColor: Colors.grey[200],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      mealData['name'] ?? 'Scheduled Meal',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    // Text(timeStr, style: TextStyle(color: Colors.grey[600])),
                  ],
                ),
                Text('Calories: 0.0'),
                TextButton(
                  onPressed: () => logMealEntry(
                    mealData['name'] ?? 'Scheduled Meal',
                    0.0,
                    'LUNCH',
                  ),
                  child: const Text('Log Meal'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAdminScheduledMealCard(Map<String, dynamic> event) {
    final recipe = event['data'];
    final double recipeCalories = event['calories'] ?? 0.0;

    Timestamp? createdAt = recipe['createdAt'];
    String formattedTime = createdAt != null
        ? DateFormat('kk:mm').format(createdAt.toDate())
        : 'No time available';

    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Chip(
              label: Text(
                  recipe['category'].toString().toUpperCase() ?? 'Unknown'),
              backgroundColor: Colors.grey[200],
            ),
            // Text(recipe['category'] ?? 'Unknown'),
            Text(recipe['recipeName'] ?? 'Unnamed Recipe',
                maxLines: 2,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  overflow: TextOverflow.ellipsis,
                )),
            Text('Calories: 0.0'),
            TextButton(
              onPressed: () => logMealEntry(
                  recipe['recipeName'] ?? 'Unnamed Recipe',
                  0.0,
                  recipe['category'].toString().toUpperCase()),
              child: const Text('Log Meal'),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _buildWeeklyMealCard(Map<String, dynamic> event) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Chip(
              label: Text(event['mealType'].toString().toUpperCase()),
              backgroundColor: Colors.grey[200],
            ),
            const SizedBox(
              height: 8,
            ),
            Text(
              event['data'] ?? 'Unknown',
              style: TextStyle(fontSize: 16),
            ),
            Text('Calories: 0.0'),
            TextButton(
              onPressed: () => logMealEntry(event['data'] ?? 'Unknown', 0.0,
                  event['mealType'].toString().toUpperCase()),
              child: const Text('Log Meal'),
            ),
          ],
        ),
      ),
    );
  }
}
