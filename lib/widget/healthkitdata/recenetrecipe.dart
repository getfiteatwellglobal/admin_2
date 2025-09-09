// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:intl/intl.dart'; // Add this import for date formatting
// import 'package:recipe/utils/colors.dart'; // Assuming you have a colors file

// class RecentRecipesPage extends StatefulWidget {
//   @override
//   _RecentRecipesPageState createState() => _RecentRecipesPageState();
// }

// class _RecentRecipesPageState extends State<RecentRecipesPage> {
//   final user = FirebaseAuth.instance.currentUser;
//   List<DocumentSnapshot> recentRecipes = [];

//   @override
//   void initState() {
//     super.initState()
//     _fetchRecentRecipes();
//   }

//   Future<void> _fetchRecentRecipes() async {
//     try {
//       QuerySnapshot snapshot = await FirebaseFirestore.instance
//           .collection('userrecipes')
//           .doc(user!.uid)
//           .collection('recipes')
//           .orderBy('createdAt', descending: true) // Order by creation time
//           .limit(10) // Limit to the most recent 10 recipes
//           .get();

//       setState(() {
//         recentRecipes = snapshot.docs;
//       });
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Error fetching recent recipes: $e')),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Recent Recipes',
//             style: TextStyle(fontSize: 24, color: Colors.white)),
//         centerTitle: true,
//         backgroundColor: AppColors.primary,
//       ),
//       body: recentRecipes.isEmpty
//           ? const Center(child: CircularProgressIndicator())
//           : ListView.builder(
//               padding: const EdgeInsets.all(16.0),
//               itemCount: recentRecipes.length,
//               itemBuilder: (context, index) {
//                 var recipe =
//                     recentRecipes[index].data() as Map<String, dynamic>;
//                 return _buildRecipeCard(recipe);
//               },
//             ),
//     );
//   }

//   Widget _buildRecipeCard(Map<String, dynamic> recipe) {
//     Timestamp? createdAt = recipe['createdAt']; // Use 'createdAt' field
//     String formattedTime = createdAt != null
//         ? DateFormat('yyyy-MM-dd – kk:mm').format(createdAt.toDate())
//         : 'No date available'; // Fallback if createdAt is null

//     return Card(
//       elevation: 4,
//       margin: const EdgeInsets.symmetric(vertical: 8),
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: InkWell(
//         onTap: () {
//           // Handle recipe detail view
//         },
//         borderRadius: BorderRadius.circular(12),
//         child: Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 recipe['name'] ?? 'Unnamed Recipe',
//                 style: const TextStyle(
//                   fontSize: 20,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               const SizedBox(height: 8),
//               Text(
//                 recipe['description'] ?? 'No description available',
//                 style: TextStyle(color: Colors.grey[600]),
//               ),
//               const SizedBox(height: 12),
//               Text(
//                 'Created on: $formattedTime',
//                 style: TextStyle(color: Colors.grey[800]),
//               ),
//               const SizedBox(height: 12),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   _buildNutrientInfo(Icons.local_fire_department, 'Calories',
//                       recipe['calories_per_serving']),
//                   _buildNutrientInfo(Icons.fitness_center, 'Protein',
//                       recipe['macronutrients']['protein']),
//                   _buildNutrientInfo(Icons.energy_savings_leaf, 'Carbs',
//                       recipe['macronutrients']['carbs']),
//                   _buildNutrientInfo(
//                       Icons.opacity, 'Fats', recipe['macronutrients']['fats']),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildNutrientInfo(IconData icon, String label, dynamic value) {
//     return Column(
//       children: [
//         Icon(icon, size: 28, color: AppColors.primary),
//         const SizedBox(height: 4),
//         Text(
//           value?.toString() ?? '0', // Ensure the value is displayed safely
//           style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//         ),
//         Text(label, style: TextStyle(color: Colors.grey[600])),
//       ],
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

import '../../utils/colors.dart';

class RecentRecipesPage extends StatefulWidget {
  @override
  _RecentRecipesPageState createState() => _RecentRecipesPageState();
}

class _RecentRecipesPageState extends State<RecentRecipesPage> {
  final user = FirebaseAuth.instance.currentUser;
  List<DocumentSnapshot> recentRecipes = [];

  @override
  void initState() {
    super.initState();
    _fetchRecentRecipes();
  }

  Future<void> _fetchRecentRecipes() async {
    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('userrecipes')
          .doc(user!.uid)
          .collection('recipes')
          .orderBy('createdAt', descending: true) // Order by creation time
          .limit(10) // Limit to the most recent 10 recipes
          .get();

      setState(() {
        recentRecipes = snapshot.docs;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error fetching recent recipes: $e')),
      );
    }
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
    return Scaffold(
      appBar: AppBar(
        title: Text('My Recipes',
            style: TextStyle(fontSize: 24, color: AppColors.primaryColor)),
        centerTitle: true,
        // backgroundColor: AppColors.primary,
      ),
      body: recentRecipes.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: recentRecipes.length,
              itemBuilder: (context, index) {
                var recipe =
                    recentRecipes[index].data() as Map<String, dynamic>;
                return _buildRecipeCard(recipe);
              },
            ),
    );
  }

  Widget _buildRecipeCard(Map<String, dynamic> recipe) {
    double recipeCalories = _calculateRecipeCalories(recipe['ingredients']);
    Timestamp? createdAt = recipe['createdAt'];
    String formattedTime = createdAt != null
        ? DateFormat('yyyy-MM-dd – kk:mm').format(createdAt.toDate())
        : 'No date available';

    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () {
          _showSyncConfirmationDialog(recipe, recipeCalories);
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                recipe['recipeName'] ?? 'Unnamed Recipe',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                recipe['description'] ?? 'No description available',
                style: TextStyle(color: Colors.grey[600]),
              ),
              const SizedBox(height: 12),
              Text(
                'Created on: $formattedTime',
                style: TextStyle(color: Colors.grey[800]),
              ),
              const SizedBox(height: 12),
              _buildNutrientInfo(Icons.local_fire_department, 'Calories',
                  recipeCalories.toStringAsFixed(2)),
            ],
          ),
        ),
      ),
    );
  }

  void _showSyncConfirmationDialog(
      Map<String, dynamic> recipe, double calories) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Sync Meal to HealthKit?"),
          content:
              const Text("Do you want to sync this meal's data to HealthKit?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("No"),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _syncMealToHealthKit(recipe, calories);
              },
              child: const Text("Yes"),
            ),
          ],
        );
      },
    );
  }

  Future<void> _syncMealToHealthKit(
      Map<String, dynamic> recipe, double calories) async {
    if (user == null) return;

    try {
      await FirebaseFirestore.instance
          .collection('healthkit')
          .doc(user!.uid)
          .collection('meals')
          .add({
        'recipeName': recipe['name'] ?? 'Unnamed Recipe',
        'caloriesConsumed': calories,
        'createdAt': FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${recipe['name']} synced to HealthKit!')),
      );
    } catch (e) {
      debugPrint("Error syncing meal data: $e");
    }
  }

  Widget _buildNutrientInfo(IconData icon, String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Icon(icon, size: 28, color: AppColors.primaryColor),
        Text(
          value.toString(),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        Text(label, style: TextStyle(color: Colors.grey[600])),
      ],
    );
  }
}
