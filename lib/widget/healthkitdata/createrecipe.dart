import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';

import '../../utils/colors.dart';

// final List<Map<String, dynamic>> Ingredients = ingredients;

class CreateRecipe extends StatefulWidget {
  const CreateRecipe({
    super.key,
  });

  @override
  State<CreateRecipe> createState() => _CreateRecipeState();
}

class _CreateRecipeState extends State<CreateRecipe> {
  String? selectedCuisine = 'American';
  List<String> dietaryPreferences = [
    'Diabetic-Friendly',
    'Low-Carb',
    'High-Protein'
  ];
  List<String> mealTypes = ['Breakfast', 'Lunch', "Dinner"];
  final user = FirebaseAuth.instance.currentUser;

  // Controllers
  TextEditingController recipeNameController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  TextEditingController prepTimeController = TextEditingController();
  TextEditingController ingredientQuantityController = TextEditingController();
  TextEditingController _typeAheadController = TextEditingController();

  // String? selectedIngredient =
  //     Ingredients.isNotEmpty ? Ingredients.first['name'] : null;
  List<Map<String, dynamic>> ingredients = [];
  double totalProtein = 0, totalCarbs = 0, totalFat = 0;

  List<String> selectedDietaryPreferences = [];
  List<String> selectedHealthGoals = [];

  List<Map<String, dynamic>> Ingredients = [];

  String? selectedIngredient;

  Future<void> fetchPantryIngredients() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;

    if (userId != null) {
      final snapshot = await FirebaseFirestore.instance
          .collection('my_pantry')
          .where('userId', isEqualTo: userId)
          .get();

      final data = snapshot.docs.map((doc) {
        return {
          'name': doc['name'] ?? '',
          'protein': doc['protein'],
          'carbs': doc['carbs'],
          'fat': doc['fat'],
        };
      }).toList();

      setState(() {
        Ingredients = data;
        selectedIngredient = Ingredients.isNotEmpty ? Ingredients.first['name'] : null;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    fetchPantryIngredients();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
            icon: Icon(Icons.arrow_back, color: AppColors.primaryColor),
            onPressed: () => Navigator.pop(context)),
        // backgroundColor: AppColors.primaryColor,
        title: Text('Create a New Recipe',
            style: TextStyle(
                fontSize: 24,
                // fontWeight: FontWeight.bold,
                color: AppColors.primaryColor)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTextField(recipeNameController, 'Recipe Name'),
            const SizedBox(height: 24),
            _buildIngredientInputSection(),
            const SizedBox(height: 24),
            _buildIngredientList(),
            const SizedBox(height: 24),
            _buildCuisineDropdown(),
            const SizedBox(height: 24),
            _buildChipSelection('Dietary Preferences', dietaryPreferences,
                selectedDietaryPreferences),
            const SizedBox(height: 24),
            _buildChipSelection(
                'Meal Types', mealTypes, selectedHealthGoals),
            const SizedBox(height: 24),
            _buildTextField(descriptionController, 'Description'),
            const SizedBox(height: 24),
            Center(
              child: ElevatedButton(
                onPressed: saveRecipeToFirestore,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  padding:
                      const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Save & Log',
                    style: TextStyle(fontSize: 18, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey[700]),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey[300]!)),
      ),
    );
  }

  Widget _buildIngredientInputSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('My Pantry Ingredients',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        // DropdownButtonFormField<String>(
        //   value: selectedIngredient, // Ensure selectedIngredient is a String
        //   onChanged: (String? newValue) {
        //     setState(() {
        //       selectedIngredient = newValue;
        //     });
        //   },
        //   items: Ingredients.map<DropdownMenuItem<String>>((ingredient) {
        //     return DropdownMenuItem<String>(
        //       value: ingredient['name'] as String, // Explicitly cast to String
        //       child: Text(ingredient['name'] as String),
        //     );
        //   }).toList(),
        //   decoration: InputDecoration(
        //     labelText: 'Select Ingredient',
        //     border: OutlineInputBorder(
        //       borderRadius: BorderRadius.circular(10),
        //       borderSide: BorderSide(color: Colors.grey[300]!),
        //     ),
        //   ),
        // ),
        TypeAheadField<String>(
          suggestionsCallback: (pattern) async {
            if (pattern.isEmpty) {
              return Ingredients.map<String>((ingredient) => ingredient['name'] as String).toList();
            }

            // Else, filter the list based on the pattern
            return Ingredients
                .where((ingredient) => ingredient['name']
                .toLowerCase()
                .contains(pattern.toLowerCase()))
                .map<String>((ingredient) => ingredient['name'] as String)
                .toList();
          },
          itemBuilder: (context, String suggestion) {
            return ListTile(title: Text(suggestion));
          },
          onSelected: (String suggestion) {
            setState(() {
              selectedIngredient = suggestion;
              _typeAheadController.text = suggestion;
            });
          },
          controller: _typeAheadController, // your TextEditingController
          builder: (context, textEditingController, focusNode) {
            return TextField(
              controller: textEditingController,
              focusNode: focusNode,
              decoration: InputDecoration(
                labelText: "Select Ingredient",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(5),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                suffixIcon: const Icon(Icons.search),
              ),
            );
          },
        ),

        const SizedBox(height: 8),
        _buildTextField(ingredientQuantityController, ' Enter serving  '),
        const SizedBox(height: 8),
        ElevatedButton(
          onPressed: _addIngredient,
          style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryColor,
              padding:
                  const EdgeInsets.symmetric(vertical: 12, horizontal: 24)),
          child: const Text('Add Ingredient',
              style: TextStyle(fontSize: 16, color: Colors.white)),
        ),
      ],
    );
  }

  Widget _buildIngredientList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Ingredients',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: ingredients.length,
          itemBuilder: (context, index) {
            final ingredient = ingredients[index];
            return ListTile(
              title: Text(ingredient['name']),
              subtitle: Text(
                  ' Serving: ${ingredient['quantity']} - Protein: ${ingredient['protein']}g, Carbs: ${ingredient['carbs']}g, Fat: ${ingredient['fat']}g'),
              trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _removeIngredient(index)),
            );
          },
        ),
      ],
    );
  }

  Widget _buildCuisineDropdown() {
    return DropdownButtonFormField<String>(
      value: selectedCuisine,
      onChanged: (newValue) => setState(() => selectedCuisine = newValue),
      items: ['Chinese', 'Italian','Indian','Caribbean', 'Mediterranean', 'American']
          .map((cuisine) =>
              DropdownMenuItem(value: cuisine, child: Text(cuisine)))
          .toList(),
      decoration: InputDecoration(
        labelText: 'Cuisine',
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey[300]!)),
      ),
    );
  }

  Widget _buildChipSelection(
      String title, List<String> items, List<String> selectedItems) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        Wrap(
          spacing: 8.0,
          children: items.map((item) {
            return ChoiceChip(
              label: Text(item),
              selected: selectedItems.contains(item),
              onSelected: (selected) => setState(() => selected
                  ? selectedItems.add(item)
                  : selectedItems.remove(item)),
            );
          }).toList(),
        ),
      ],
    );
  }

  void _addIngredient() {
    final ingredient =
        Ingredients.firstWhere((ing) => ing['name'] == selectedIngredient);
    final quantity = double.tryParse(ingredientQuantityController.text) ?? 0;
    if (quantity <= 0) return;

    setState(() {
      ingredients.add({...ingredient, 'quantity': quantity});
      ingredientQuantityController.clear();
    });
  }

  void _removeIngredient(int index) =>
      setState(() => ingredients.removeAt(index));

  Future<void> saveRecipeToFirestore() async {
    if (recipeNameController.text.isEmpty ||
        descriptionController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all required fields')),
      );
      return;
    }

    try {
      // Prepare a list of macronutrients for each ingredient
      List<Map<String, dynamic>> ingredientMacros =
          ingredients.map((ingredient) {
        return {
          'name': ingredient['name'],
          'quantity': ingredient['quantity'],
          'protein': ingredient['protein'],
          'carbs': ingredient['carbs'],
          'fat': ingredient['fat'],
        };
      }).toList();

      await FirebaseFirestore.instance
          .collection('userrecipes')
          .doc(user!.uid)
          .collection('recipes')
          .add({
        'recipeName': recipeNameController.text,
        'description': descriptionController.text,
        'prepTime': prepTimeController.text,
        'cuisine': selectedCuisine,
        'dietaryPreferences': selectedDietaryPreferences,
        'healthGoals': selectedHealthGoals,
        'ingredients': ingredientMacros, // Store macronutrients per ingredient
        'createdAt': FieldValue.serverTimestamp(),
      });

      String randomId=DateTime.now().millisecondsSinceEpoch.toString();
     await FirebaseFirestore.instance.collection('user')
.doc(user!.uid).collection("points").doc(randomId).set({
        "foodPoints":10,
       'date':DateTime.now().toString()
      });
      // Show success dialog
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text("Success"),
            content: const Text("Your recipe has been saved successfully!"),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context); // Close dialog
                  Navigator.pop(context); // Go back to previous screen
                },
                child: const Text("OK"),
              ),
            ],
          );
        },
      );
    } catch (e) {
      // Show error message
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text("Error"),
            content: Text("Failed to save recipe: $e"),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("OK"),
              ),
            ],
          );
        },
      );
    }
  }

  // Future<void> saveRecipeToFirestore() async {
  //   if (recipeNameController.text.isEmpty ||
  //       descriptionController.text.isEmpty) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(content: Text('Please fill in all required fields')),
  //     );
  //     return;
  //   }

  //   try {
  //     await FirebaseFirestore.instance
  //         .collection('userrecipes')
  //         .doc(user!.uid)
  //         .collection('recipes')
  //         .add({
  //       'recipeName': recipeNameController.text,
  //       'description': descriptionController.text,
  //       'prepTime': prepTimeController.text,
  //       'cuisine': selectedCuisine,
  //       'dietaryPreferences': selectedDietaryPreferences,
  //       'healthGoals': selectedHealthGoals,
  //       'ingredients': ingredients,
  //       'macronutrients': {
  //         'carbs': totalCarbs.toString(),
  //         'fats': totalFat.toString(),
  //         'protein': totalProtein.toString(),
  //       },
  //       'createdAt': FieldValue.serverTimestamp(),
  //     });

  //     // Show success dialog
  //     showDialog(
  //       context: context,
  //       builder: (context) {
  //         return AlertDialog(
  //           title: const Text("Success"),
  //           content: const Text("Your recipe has been saved successfully!"),
  //           actions: [
  //             TextButton(
  //               onPressed: () {
  //                 Navigator.pop(context); // Close dialog
  //                 Navigator.pop(context); // Go back to previous screen
  //               },
  //               child: const Text("OK"),
  //             ),
  //           ],
  //         );
  //       },
  //     );
  //   } catch (e) {
  //     // Show error message
  //     showDialog(
  //       context: context,
  //       builder: (context) {
  //         return AlertDialog(
  //           title: const Text("Error"),
  //           content: Text("Failed to save recipe: $e"),
  //           actions: [
  //             TextButton(
  //               onPressed: () => Navigator.pop(context),
  //               child: const Text("OK"),
  //             ),
  //           ],
  //         );
  //       },
  //     );
  //   }
  // }
}
