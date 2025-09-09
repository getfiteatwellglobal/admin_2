import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../presentation/super_admin/meals_data/meal_model.dart';
import '../presentation/super_admin/meals_data/meal_provider.dart';

class RestaurantsDetailsScreen extends StatefulWidget {
  final String restaurantId;
  const RestaurantsDetailsScreen({super.key, required this.restaurantId});

  @override
  State<RestaurantsDetailsScreen> createState() =>
      _RestaurantsDetailsScreenState();
}

class _RestaurantsDetailsScreenState extends State<RestaurantsDetailsScreen> {
  String _selectedCategory = 'All';
  bool _isLoading = true;
  List<Meal> _meals = [];
  Map<String, dynamic>? _restaurantDetails;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    try {
      final mealProvider = Provider.of<MealProvider>(context, listen: false);
      final restaurant = await FirebaseFirestore.instance
          .collection('excel_data')
          .doc(widget.restaurantId)
          .get();

      if (restaurant.exists) {
        setState(() {
          _restaurantDetails = restaurant.data();
        });
      }
      final meals =
          await mealProvider.fetchMealByRestaurants(widget.restaurantId);
      setState(() {
        _meals = meals;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      debugPrint('Error loading data: $e');
      // Consider showing an error to the user
    }
  }


  List<Meal> get _filterMeals {
    if (_selectedCategory == 'All') return _meals;
    return _meals.where((meal) => meal.category == _selectedCategory).toList();
  }

  final List<String> mealsCategories = [
    'All',
    'Juices',
    'Smoothies',
    'Smoothie Bowls',
    'Salads',
    'Wraps',
    'Wellness Shots',
    'Tasty Treats',
    'other',
  ];

  Future<Map<String, dynamic>?> _showScheduleDialog(
      BuildContext context, Meal meal) async {
    DateTime selectedDate = DateTime.now();
    TimeOfDay selectedTime = TimeOfDay.now();
    bool syncWithCalendar = true;

    return await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Schedule Meal'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      title: const Text('Meal'),
                      subtitle: Text(meal.name ?? ''),
                    ),
                    ListTile(
                      title: const Text('Select Date'),
                      subtitle: Text(
                        '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                      ),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime.now(),
                          lastDate:
                              DateTime.now().add(const Duration(days: 365)),
                        );
                        if (date != null) {
                          setState(() {
                            selectedDate = date;
                          });
                        }
                      },
                    ),
                    ListTile(
                      title: const Text('Select Time'),
                      subtitle: Text(
                        selectedTime.format(context),
                      ),
                      trailing: const Icon(Icons.access_time),
                      onTap: () async {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: selectedTime,
                        );
                        if (time != null) {
                          setState(() {
                            selectedTime = time;
                          });
                        }
                      },
                    ),
                    SwitchListTile(
                      title: const Text('Sync with Calendar'),
                      value: syncWithCalendar,
                      onChanged: (value) {
                        setState(() {
                          syncWithCalendar = value;
                        });
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () {
                    final scheduledDateTime = DateTime(
                      selectedDate.year,
                      selectedDate.month,
                      selectedDate.day,
                      selectedTime.hour,
                      selectedTime.minute,
                    );
                    Navigator.pop(context, {
                      'dateTime': scheduledDateTime,
                      'syncWithCalendar': false,
                    });
                  },
                  child: const Text('Schedule'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_restaurantDetails?['Name'] ?? 'Unknown'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: mealsCategories.map((category) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ChoiceChip(
                            label: Text(category),
                            selected: _selectedCategory == category,
                            onSelected: (selected) {
                              setState(() {
                                _selectedCategory = selected ? category : 'All';
                              });
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: _filterMeals.isEmpty
                        ? const Center(
                            child: Text('No Meals Available'),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 6),
                            itemCount: _filterMeals.length,
                            itemBuilder: (context, index) {
                              final meal = _filterMeals[index];
                              return Card(
                                color: Colors.white,
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Row(
                                    children: [
                                      Container(
                                        height: 100,
                                        width: 100,
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          image: DecorationImage(
                                            image: NetworkImage(
                                                meal.imageUrl ?? ''),
                                            fit: BoxFit.cover,
                                            onError: (exception, stackTrace) =>
                                                const Icon(Icons.food_bank),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              meal.name ?? 'No name',
                                              style: const TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(height: 5),
                                            Text(
                                              meal.category ?? 'No Category',
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.normal,
                                              ),
                                            ),
                                            const SizedBox(height: 5),
                                            Text(
                                              meal.description ??
                                                  'No Description',
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.normal,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              maxLines: 2,
                                            ),
                                            const SizedBox(height: 5),
                                            Text(
                                              '\$${(meal.price ?? 0).toStringAsFixed(2)}',
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.green,
                                              ),
                                            ),
                                            Align(
                                              alignment: Alignment.bottomRight,
                                              child: IconButton(
                                                onPressed: () async {
                                                  final result =
                                                      await _showScheduleDialog(
                                                          context, meal);
                                                  if (result != null) {
                                                    final userId = FirebaseAuth
                                                            .instance
                                                            .currentUser
                                                            ?.uid ??
                                                        '';
                                                    if (userId.isEmpty) {
                                                      ScaffoldMessenger.of(
                                                              context)
                                                          .showSnackBar(
                                                        const SnackBar(
                                                            content: Text(
                                                                'Please login to schedule meals')),
                                                      );
                                                      return;
                                                    }

                                                    try {
                                                      await Provider.of<
                                                                  MealProvider>(
                                                              context,
                                                              listen: false)
                                                          .scheduleMeal(
                                                        userId: userId,
                                                        mealId: meal.id ?? '',
                                                        restaurantId:
                                                            widget.restaurantId,
                                                        dateTime:
                                                            result['dateTime'],
                                                        syncWithCalendar: result[
                                                            'syncWithCalendar'],
                                                      );

                                                      ScaffoldMessenger.of(
                                                          context)
                                                          .showSnackBar(
                                                        const SnackBar(
                                                            content: Text(
                                                                'Meal scheduled successfully!')),
                                                      );

                                                      // if (result[
                                                      // 'syncWithCalendar']) {
                                                      //   await _addToCalendar(
                                                      //     meal: meal,
                                                      //     dateTime: result[
                                                      //     'dateTime'],
                                                      //     restaurant:
                                                      //     _restaurantDetails,
                                                      //   );
                                                      // }

                                                    } catch (e) {
                                                      ScaffoldMessenger.of(
                                                              context)
                                                          .showSnackBar(
                                                        SnackBar(
                                                            content: Text(
                                                                'Error scheduling meal: $e')),
                                                      );
                                                    }
                                                  }
                                                },
                                                icon: const Icon(
                                                    Icons.restaurant),
                                                tooltip: 'Schedule Meal',
                                              ),
                                            )
                                          ],
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  )
                ],
              ),
            ),
    );
  }
}
