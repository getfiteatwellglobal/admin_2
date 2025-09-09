import 'package:flutter/material.dart';
import 'package:gitfit_admin/widget/healthkitdata/logged_meal_screen.dart';
import 'package:gitfit_admin/widget/healthkitdata/recenetrecipe.dart';

import '../../utils/colors.dart';
import 'createrecipe.dart';
import 'meallog.dart';

class MealLoggingScreen extends StatefulWidget {
  const MealLoggingScreen({
    super.key,
  });

  @override
  _MealLoggingScreenState createState() => _MealLoggingScreenState();
}

class _MealLoggingScreenState extends State<MealLoggingScreen> {
  bool syncToHealthKit = false;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 1, // Only 2 tabs now
      child: Scaffold(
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
          title: Text("Meal Logging",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color:  AppColors.primaryColor,)),
          centerTitle: true,
        ),
        body: _buildManualEntryTab(),
      ),
    );
  }

  // My Recipes Tab Content
  Widget _buildMyRecipesTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Tabs
          DefaultTabController(
            length: 3,
            child: Column(
              children: [
                // TabBar(
                //   indicatorColor: AppColors.primary,
                //   labelColor: AppColors.primary,
                //   unselectedLabelColor: Colors.grey,
                //   tabs: [
                //     Tab(text: 'My Recipes'),
                //     Tab(text: 'Dining Out'),
                //     Tab(text: 'Manual Entry'),
                //   ],
                // ),
                Container(
                  height: 200, // Adjust height as needed
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: Colors.grey[300]!)),
                  ),
                  child: TabBarView(
                    children: [
                      Center(
                          child: Text('My Recipes Content',
                              style: TextStyle(fontSize: 18))),
                      Center(
                          child: Text('Dining Out Content',
                              style: TextStyle(fontSize: 18))),
                      Center(
                          child: Text('Manual Entry Content',
                              style: TextStyle(fontSize: 18))),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 24),
          // Search & Select Recipe
          TextField(
            decoration: InputDecoration(
              labelText: 'Search & Select Recipe',
              labelStyle: TextStyle(color: Colors.grey[700]),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              prefixIcon: Icon(Icons.search, color: Colors.grey[700]),
            ),
          ),
          SizedBox(height: 24),
          // Manual Nutrient Entry
          TextField(
            decoration: InputDecoration(
              labelText: 'Manual Nutrient Entry',
              labelStyle: TextStyle(color: Colors.grey[700]),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              prefixIcon: Icon(Icons.edit, color: Colors.grey[700]),
            ),
          ),
          SizedBox(height: 24),
          // Sync to HealthKit Toggle
          Container(
            padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Sync to HealthKit',
                    style: TextStyle(fontSize: 16, color: Colors.grey[800])),
                Switch(
                  value: syncToHealthKit,
                  onChanged: (value) {
                    setState(() {
                      syncToHealthKit = value;
                    });
                  },
                  activeColor: AppColors.primaryColor,
                ),
              ],
            ),
          ),
          SizedBox(height: 24),
          // Save & Log Button
          ElevatedButton(
            onPressed: () {
              // Save and log action
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryColor,
              padding: EdgeInsets.symmetric(vertical: 16, horizontal: 32),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text('Save & Log',
                style: TextStyle(fontSize: 18, color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // Manual Entry Tab Content
  Widget _buildManualEntryTab() {
    return SingleChildScrollView(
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
                  builder: (context) => CreateRecipe(),
                ),
              );
              // Action for creating a recipe
            },
            text: 'Create Meal',
            icon: Icons.create,
          ),
          SizedBox(height: 16),
          // Log Meal Button
          _buildCustomButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MealLogPage(),
                ),
              );
              // Action for logging a meal
            },
            text: 'Meal Planner',
            icon: Icons.restaurant,
          ),
          SizedBox(height: 16),
          _buildCustomButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => LoggedMealScreen(),
                ),
              );
              // Action for logging a meal
            },
            text: 'Meal Log',
            icon: Icons.local_fire_department_rounded,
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
          _buildCustomButton(
            onPressed: () {
              // Action for viewing recent recipes
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => RecentRecipesPage(),
                ),
              );
            },
            text: 'Recent Recipes',
            icon: Icons.history,
          ),
          const SizedBox(height: 16,),
          // _buildCustomButton(
          //   onPressed: () {
          //     Navigator.push(
          //       context,
          //       MaterialPageRoute(
          //         builder: (context) => MealPlannerScreen(),
          //       ),
          //     );
          //     // Action for creating a recipe
          //   },
          //   text: 'Meal Planner',
          //   icon: Icons.restaurant_menu,
          // ),
        ],
      ),
    );
  }

  // Custom Button Widget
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
