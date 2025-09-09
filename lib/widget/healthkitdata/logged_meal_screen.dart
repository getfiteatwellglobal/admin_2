import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class LoggedMealScreen extends StatefulWidget {
  const LoggedMealScreen({super.key});

  @override
  State<LoggedMealScreen> createState() => _LoggedMealScreenState();
}

class _LoggedMealScreenState extends State<LoggedMealScreen> {
  final user = FirebaseAuth.instance.currentUser;
  Map<String, Map<String, List<Map<String, dynamic>>>> mealsByDate = {};
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchLoggedMeals();
  }

  Future<void> fetchLoggedMeals() async {
    if (user == null) return;

    final snapshot = await FirebaseFirestore.instance
        .collection('loggedMeals')
        .where('userId', isEqualTo: user!.uid)
        .orderBy('timestamp', descending: true)
        .get();

    final data = snapshot.docs.map((doc) => doc.data()).toList();

    for (final entry in data) {
      final timestamp = (entry['timestamp'] as Timestamp?)?.toDate();
      if (timestamp == null) continue;

      final dateStr = DateFormat('yyyy-MM-dd').format(timestamp);
      final mealType = entry['mealType'] ?? 'Unknown';

      mealsByDate.putIfAbsent(dateStr, () => {});
      mealsByDate[dateStr]!.putIfAbsent(mealType, () => []);
      mealsByDate[dateStr]![mealType]!.add(entry);
    }

    setState(() {
      isLoading = false;
    });
  }

  double _calculateCalories(List<Map<String, dynamic>> meals) {
    return meals.fold(0.0, (sum, item) => sum + (item['calories'] ?? 0.0));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Logged Meals')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : mealsByDate.isEmpty
          ? const Center(child: Text('No meals logged yet.'))
          : ListView(
        padding: const EdgeInsets.all(12.0),
        children: mealsByDate.entries.map((dateEntry) {
          final date = dateEntry.key;
          final mealTypes = dateEntry.value;
          final totalCalories = mealTypes.values
              .fold(0.0, (sum, meals) => sum + _calculateCalories(meals));

          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            child: ExpansionTile(
              title: Text(
                '$date - Total: ${totalCalories.toStringAsFixed(1)} kcal',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              children: mealTypes.entries.map((mealEntry) {
                final type = mealEntry.key;
                final meals = mealEntry.value;
                final mealCalories = _calculateCalories(meals);

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 16, top: 8),
                      child: Text('$type - ${mealCalories.toStringAsFixed(1)} kcal',
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w600)),
                    ),
                    ...meals.map((meal) => ListTile(
                      title: Text(meal['recipeName'] ?? 'Unnamed'),
                      subtitle: Text('${meal['calories'].toStringAsFixed(1)} kcal'),
                    )),
                  ],
                );
              }).toList(),
            ),
          );
        }).toList(),
      ),
    );
  }
}

