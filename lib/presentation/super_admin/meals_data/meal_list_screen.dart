import 'package:flutter/material.dart';
import 'package:gitfit_admin/presentation/super_admin/meals_data/add_new_meals.dart';
import 'package:gitfit_admin/presentation/super_admin/meals_data/meal_provider.dart';
import 'package:provider/provider.dart';

class MealListScreen extends StatefulWidget {
  final String restaurantId;
  const MealListScreen({super.key, required this.restaurantId});

  @override
  State<MealListScreen> createState() => _MealListScreenState();
}

class _MealListScreenState extends State<MealListScreen> {
  bool isLoading = true;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _fetchMeals();
  }

  Future<void> _fetchMeals() async {
    final mealProvider = Provider.of<MealProvider>(context, listen: false);
    await mealProvider.fetchMeals(widget.restaurantId);
    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final meals = Provider.of<MealProvider>(context).meals;
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Meals'),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : meals.isEmpty
              ? const Center(
                  child: Text('No meals found'),
                )
              : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: meals.length,
                itemBuilder: (context, index) {
                  final meal = meals[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 3,
                    child: ListTile(
                      leading: Image.network(
                        meal.imageUrl,
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                      ),
                      title: Text(meal.name,
                          style:
                          const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(meal.category,
                              style: const TextStyle(color: Colors.grey)),
                          Text('\$${meal.price.toStringAsFixed(2)}'),
                          const SizedBox(height: 4),
                          Text(
                            meal.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (_) => Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: AddNewMeals(restaurantId: widget.restaurantId),
            ),
          );
        },
        foregroundColor: Colors.white,
        backgroundColor: Colors.black,
        elevation: 2,
        tooltip: 'Add New Meal',
        child: const Icon(Icons.add),
      ),
    );
  }
}
