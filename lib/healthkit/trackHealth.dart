import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:health/health.dart';
import '../providers/authprovider.dart';
import '../utils/colors.dart';
import '../widget/healthkitdata/Colorieburn.dart';
import '../widget/healthkitdata/healthkitinfo.dart';
import '../widget/healthkitdata/spleep.dart';
import '../widget/healthkitdata/walking.dart';
import '../widget/healthkitdata/waterwidget.dart';

class ActivityTrackingScreen extends StatefulWidget {
  const ActivityTrackingScreen({super.key});

  @override
  State<ActivityTrackingScreen> createState() => _ActivityTrackingScreenState();
}

class _ActivityTrackingScreenState extends State<ActivityTrackingScreen> {

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final user = FirebaseAuth.instance.currentUser;

  // Health data variables
  int _stepsTaken = 0;
  double _sleepHours = 0.0;
  double _caloriesBurned = 0.0;
  int _waterIntake = 0;
  double _totalCaloriesConsumed = 0.0;

  // Target values
  final int _targetSteps = 10000;
  final double _targetSleep = 8.0;
  final double _targetCaloriesBurned = 500.0;
  final int _targetWater = 8;
  final double _targetCaloriesConsumed = 2000.0;

  @override
  void initState() {
    super.initState();
    _fetchHealthData();
    _fetchRecipes();
  }

  Future<void> _fetchHealthData() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      final docRef = _firestore.collection('healthkittarget').doc(user.uid);
      final doc = await docRef.get();

      if (doc.exists) {
        final data = doc.data();
        final DateTime now = DateTime.now();
        final Timestamp? updatedAtTimestamp = data?['updatedAt'];
        final DateTime? updatedAt = updatedAtTimestamp?.toDate();

        // If updatedAt is not today, reset waterIntake
        final bool isSameDay = updatedAt != null &&
            updatedAt.year == now.year &&
            updatedAt.month == now.month &&
            updatedAt.day == now.day;

        if (!isSameDay) {
          await docRef.update({
            'waterIntake': 0,
            'updatedAt': Timestamp.fromDate(now),
          });

          data!['waterIntake'] = 0; // To reflect immediately
        }

        setState(() {
          _stepsTaken = data?['stepsTaken'] ?? 0;
          _sleepHours = data?['sleepHours'] ?? 0.0;
          _caloriesBurned = data?['totalCaloriesBurned'] ?? 0.0;
          _waterIntake = data?['waterIntake'] ?? 0;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to fetch data: $e')),
      );
    }
  }


  Future<void> _fetchRecipes() async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('userrecipes')
          .doc(user!.uid)
          .collection('recipes')
          .get();

      setState(() {
        _totalCaloriesConsumed = _calculateTotalCalories(snapshot.docs);
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error fetching recipes: $e')),
      );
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

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<FireAuthProvider>(context);
    final isSmallScreen = MediaQuery.of(context).size.width < 350;

    return Scaffold(
      body: SingleChildScrollView(
        padding: EdgeInsets.all(12),
        child: Column(
          children: [
            // Steps Card
            _buildCompactCard(
              context: context,
              title: 'Steps',
              value: _stepsTaken.toDouble(),
              target: _targetSteps.toDouble(),
              unit: 'steps',
              icon: Icons.directions_walk,
              color: Colors.green,
              onTap: () => _navigateToActivityPage(context, WalkingWidget()),
              onAddPressed: () =>
                  _navigateToActivityPage(context, WalkingWidget()),
              isSmall: isSmallScreen,
            ),
            SizedBox(height: 12),

            // Sleep Card
            _buildCompactCard(
              context: context,
              title: 'Sleep',
              value: _sleepHours,
              target: _targetSleep,
              unit: 'hours',
              icon: Icons.bedtime,
              color: Colors.purple,
              onTap: () => _navigateToActivityPage(context, SleepWidget()),
              onAddPressed: () =>
                  _navigateToActivityPage(context, SleepWidget()),
              isSmall: isSmallScreen,
            ),
            SizedBox(height: 12),

            // Calories Burned Card
            _buildCompactCard(
              context: context,
              title: 'Add Workout',
              value: _caloriesBurned,
              target: _targetCaloriesBurned,
              unit: 'kcal',
              icon: Icons.local_fire_department,
              color: Colors.orange,
              onTap: () {
                  _navigateToActivityPage(
                  context,
                  CalorieBurnWidget(
                    userWeight: userProvider.users[0].weight,
                    onCaloriesCalculated: (double calories) {},
                  ),
                );
                // context.router.push(CalorieBurnRoute(userWeight: userProvider.users[0].weight, onCaloriesCalculated: (d) {}));
              },
              onAddPressed: () {
                  _navigateToActivityPage(
                  context,
                  CalorieBurnWidget(
                    userWeight: 50.0,
                    onCaloriesCalculated: (double calories) {},
                  ),
                );
                // context.router.push(CalorieBurnRoute(userWeight: 50, onCaloriesCalculated: (d) {}));
              },
              isSmall: isSmallScreen,
            ),
            SizedBox(height: 12),

            // Calories Consumed Card
            _buildCompactCard(
              context: context,
              title: 'Add Food Consumed',
              value: _totalCaloriesConsumed,
              target: _targetCaloriesConsumed,
              unit: 'kcal',
              icon: Icons.local_fire_department,
              color: Colors.red,
              onTap: () {},
              onAddPressed: () {
                // Navigator.push(context, MaterialPageRoute(builder: (context) {
                //   return RecipeListScreen();
                // }));
                Navigator.push(context, MaterialPageRoute(builder: (context) {
                  return MealLoggingScreen();
                }));
              },
              isSmall: isSmallScreen,
            ),
            SizedBox(height: 12),

            // Water Intake Card
            _buildCompactCard(
              context: context,
              title: 'Water',
              value: _waterIntake.toDouble(),
              target: _targetWater.toDouble(),
              unit: 'glasses',
              icon: Icons.water_drop,
              color: Colors.blue,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => WaterIntakeWidget(
                      onGlassesChanged: (int) {},
                    ),
                  ),
                ).then((_) {
                  _fetchHealthData();
                });
              },
              onAddPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => WaterIntakeWidget(
                      onGlassesChanged: (int) {},
                    ),
                  ),
                ).then((_) {
                  _fetchHealthData();
                });
              },
              isSmall: isSmallScreen,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompactCard({
    required BuildContext context,
    required String title,
    required double value,
    required double target,
    required String unit,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
    required VoidCallback onAddPressed,
    required bool isSmall,
  }) {
    final progress = target > 0 ? (value / target).clamp(0.0, 1.0) : 0.0;
    final progressPercentage = (progress * 100).toStringAsFixed(0);

    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 4,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Row(
            children: [
              Icon(icon, color: color, size: isSmall ? 20 : 24),
              SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: isSmall ? 14 : 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    AnimatedTextKit(
                      animatedTexts: [
                        TypewriterAnimatedText(
                          '${value.toStringAsFixed(value.truncateToDouble() == value ? 0 : 1)}/${target.toStringAsFixed(0)} $unit',
                          textStyle: TextStyle(
                            fontSize: isSmall ? 12 : 14,
                          ),
                          speed: const Duration(milliseconds: 100),
                        ),
                      ],
                      pause: const Duration(milliseconds: 10),
                      displayFullTextOnTap: true,
                      stopPauseOnTap: false,
                    ),
                    // Text(
                    //   '${value.toStringAsFixed(value.truncateToDouble() == value ? 0 : 1)}/${target.toStringAsFixed(0)} $unit',
                    //   style: TextStyle(
                    //     fontSize: isSmall ? 12.sp : 14.sp,
                    //   ),
                    // ),
                  ],
                ),
              ),
              SizedBox(
                width: isSmall ? 50 : 60,
                height: isSmall ? 50 : 60,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: progress,
                      strokeWidth: isSmall ? 6 : 8,
                      backgroundColor: color.withOpacity(0.2),
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                    ),
                    Text(
                      '$progressPercentage%',
                      style: TextStyle(
                        fontSize: isSmall ? 10 : 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8),
              FloatingActionButton(
                mini: true,
                heroTag: null,
                backgroundColor: color,
                onPressed: onAddPressed,
                child: Icon(Icons.add,
                    size: isSmall ? 16 : 20, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToActivityPage(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => page))
        .then((_) => _fetchHealthData());
  }
}
