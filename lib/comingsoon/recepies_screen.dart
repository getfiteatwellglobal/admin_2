import 'package:flutter/material.dart';
import 'package:gitfit_admin/comingsoon/view_recipes_screen.dart';

import '../utils/colors.dart';
import 'create_new_recipe_screen.dart';
import 'my_pantry_screen.dart';

class RecepiesScreen extends StatefulWidget {
  const RecepiesScreen({super.key});

  @override
  State<RecepiesScreen> createState() => _RecepiesScreenState();
}

class _RecepiesScreenState extends State<RecepiesScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: AppColors.primaryColor,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        // backgroundColor: AppColors.primary,
        title: Text("Recipes Logging",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color:  AppColors.primaryColor,)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Create Recipe Button
            _buildCustomButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CreateNewRecipeScreen(),
                  ),
                );
                // Action for creating a recipe
              },
              text: 'Create Recipe',
              icon: Icons.create,
            ),
            SizedBox(height: 16),
            // Log Meal Button
            _buildCustomButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ViewRecipesScreen(),
                  ),
                );
                // Action for logging a meal
              },
              text: 'My Recipes',
              icon: Icons.restaurant,
            ),
            SizedBox(height: 16),
            // View Nutrition Stats Button
            // _buildCustomButton(
            //   onPressed: () {
            //     // Action for viewing nutrition stats
            //   },
            //   text: 'View Nutrition Stats',
            //   icon: Icons.bar_chart,
            // ),
            // SizedBox(height: 16),
            // Recent Recipes Button
            // _buildCustomButton(
            //   onPressed: () {
            //     // Action for viewing recent recipes
            //     // Navigator.push(
            //     //   context,
            //     //   MaterialPageRoute(
            //     //     builder: (context) => RecentRecipesPage(),
            //     //   ),
            //     // );
            //   },
            //   text: 'Recent Recipes',
            //   icon: Icons.history,
            // ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomButton(
      {required VoidCallback onPressed,
        required String text,
        required IconData icon}) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        padding: EdgeInsets.symmetric(vertical: 20, horizontal: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: AppColors.primaryColor),
        ),
        elevation: 2,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppColors.primaryColor),
          SizedBox(width: 10),
          Text(text, style: TextStyle(fontSize: 18, color: AppColors.primaryColor)),
        ],
      ),
    );
  }
}
