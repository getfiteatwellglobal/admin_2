import 'package:add_2_calendar/add_2_calendar.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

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
    // TODO: implement initState
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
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
  }

  List<Meal> get _filterMeals {
    if (_selectedCategory == 'All') return _meals;
    return _meals.where((meal) => meal.category == _selectedCategory).toList();
  }

  List<String> mealsCategories = [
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

  Future<Map<String, dynamic>?> _showScheduleDialog(BuildContext context, Meal meal) async{
    DateTime selectedDate = DateTime.now();
    TimeOfDay selectedTime = TimeOfDay.now();
    bool syncWithCalendar = true;

    return await showDialog<Map<String, dynamic>>(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text('Schedule Meal'),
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
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (date != null) {
                        selectedDate = date;
                        (context as Element).markNeedsBuild();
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
                        selectedTime = time;
                        (context as Element).markNeedsBuild();
                      }
                    },
                  ),

                  SwitchListTile(
                    title: const Text('Sync with Calendar'),
                    value: syncWithCalendar,
                    onChanged: (value) {
                      syncWithCalendar = value;
                      (context as Element).markNeedsBuild();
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
                    'syncWithCalendar': syncWithCalendar,
                  });
                },
                child: const Text('Schedule'),
              ),
            ],
          );
        } ,
    );
  }

  Future<void> _addToCalendar({
    required Meal meal,
    required DateTime dateTime,
    required Map<String, dynamic>? restaurant,
  }) async {
    try {
      final event = Event(
        title: 'Meal: ${meal.name}',
        description: 'Scheduled meal at ${restaurant?['Name']}\n\n'
            'Meal Details:\n'
            '${meal.description}\n\n'
            'Price: \$${meal.price.toStringAsFixed(2)}',
        location: restaurant?['Address'] ?? '',
        startDate: dateTime,
        endDate: dateTime.add(const Duration(hours: 1)),
        iosParams: const IOSParams(reminder: Duration(minutes: 30)),
        androidParams: AndroidParams(
          emailInvites: [], // You can add restaurant email here if needed
        ),
      );

      await Add2Calendar.addEvent2Cal(event);
    } catch (e) {
      debugPrint('Error adding to calendar: $e');
      rethrow;
    }
  }

//   Future<void> _sendEmailToRestaurant({
//     required Meal meal,
//     required DateTime dateTime,
//     required Map<String, dynamic>? restaurant,
//     required String? userEmail,
//   }) async {
//     final Email email = Email(
//       body: '''
// Hello ${restaurant?['Name']},
//
// A new meal has been scheduled.
//
// Details:
// - Meal: ${meal.name}
// - Description: ${meal.description}
// - Price: \$${meal.price}
// - Scheduled Time: ${dateTime.toLocal()}
// - Customer Email: $userEmail
//
// Thank you!
// ''',
//       subject: 'Meal Reservation - ${meal.name}',
//       recipients: [restaurant?['Email'] ?? ''],
//       isHTML: false,
//     );
//
//     try {
//       await FlutterEmailSender.send(email);
//     } catch (e) {
//       debugPrint('Failed to send email: $e');
//     }
//   }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_restaurantDetails?['Name'] ?? 'Unknown'),
      ),
      body: Padding(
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
            SizedBox(
              height: 10,
            ),
            Expanded(
                child: _filterMeals.isEmpty
                    ? const Center(
                        child: Text('No Meals Available'),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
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
                                      borderRadius: BorderRadius.circular(10),
                                      image: DecorationImage(
                                          image: NetworkImage(meal.imageUrl ?? ''),
                                        fit: BoxFit.contain
                                      )
                                    ),
                                  ),
                                  const SizedBox(width: 10,),
                                  Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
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
                                            meal.description ?? 'No Description',
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.normal,
                                              overflow: TextOverflow.ellipsis
                                            ),
                                            maxLines: 2,
                                          ),
                                          const SizedBox(height: 5),
                                          Text(
                                            '\$${meal.price.toStringAsFixed(2) ?? '0.00'}',
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.green,
                                            ),
                                          ),
                                          // const SizedBox(height: 5),
                                          Align(
                                            alignment: Alignment.bottomRight,
                                            child: IconButton(
                                              onPressed: () async {
                                                final result = await _showScheduleDialog(context, meal);
                                                if (result != null) {
                                                  final userId = FirebaseAuth.instance.currentUser?.uid ?? '';
                                                  if (userId.isEmpty) {
                                                    ScaffoldMessenger.of(context).showSnackBar(
                                                      const SnackBar(content: Text('Please login to schedule meals')),
                                                    );
                                                    return;
                                                  }

                                                  try {
                                                    await Provider.of<MealProvider>(context, listen: false).scheduleMeal(
                                                      userId: userId,
                                                      mealId: meal.id ?? '',
                                                      restaurantId: widget.restaurantId,
                                                      dateTime: result['dateTime'],
                                                      syncWithCalendar: result['syncWithCalendar'],
                                                    );

                                                    // Sync with calendar if enabled
                                                    if (result['syncWithCalendar']) {
                                                      await _addToCalendar(
                                                        meal: meal,
                                                        dateTime: result['dateTime'],
                                                        restaurant: _restaurantDetails,
                                                      );
                                                    }

                                                    // Send email to restaurant
                                                    // await _sendEmailToRestaurant(
                                                    //   meal: meal,
                                                    //   dateTime: result['dateTime'],
                                                    //   restaurant: _restaurantDetails,
                                                    //   userEmail: FirebaseAuth.instance.currentUser?.email,
                                                    // );


                                                    ScaffoldMessenger.of(context).showSnackBar(
                                                      const SnackBar(content: Text('Meal scheduled successfully!')),
                                                    );
                                                  } catch (e) {
                                                    ScaffoldMessenger.of(context).showSnackBar(
                                                      SnackBar(content: Text('Error scheduling meal: $e')),
                                                    );
                                                  }
                                                }
                                              },
                                              icon: const Icon(Icons.restaurant),
                                              tooltip: 'Schedule Meal',
                                            ),
                                          )
                                        ],
                                      )
                                  )
                                ],
                              ),
                            ),
                          );
                        },
                      ))
          ],
        ),
      ),
    );
  }
}
