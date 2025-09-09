import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ViewRecipesScreen extends StatefulWidget {
  const ViewRecipesScreen({super.key});

  @override
  State<ViewRecipesScreen> createState() => _ViewRecipesScreenState();
}

class _ViewRecipesScreenState extends State<ViewRecipesScreen> {
  late User _currentUser;
  late Stream<QuerySnapshot<Map<String, dynamic>>> _userRecipesStream;

  @override
  void initState() {
    super.initState();
    _currentUser = FirebaseAuth.instance.currentUser!;
    _userRecipesStream = FirebaseFirestore.instance
        .collection('userRecipes')
        .where('userId', isEqualTo: _currentUser.uid)
        // .orderBy('createdAt', descending: true)
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('My Recipes')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _userRecipesStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return Center(child: CircularProgressIndicator());

          if (snapshot.hasError)
            return Center(child: Text('Error: ${snapshot.error}'));

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty)
            return Center(child: Text('No recipes found.'));

          final recipeDocs = snapshot.data!.docs;

          return ListView.builder(
            itemCount: recipeDocs.length,
            itemBuilder: (context, index) {
              final recipe = recipeDocs[index].data();

              final recipeName = recipe['recipeName'] ?? 'Unnamed Recipe';
              final description = recipe['description'] ?? '';
              final cuisine = recipe['cuisine'] ?? '';
              final prepTime = recipe['prepTime'] ?? '';
              final dietaryPreferences = List<String>.from(recipe['dietaryPreferences'] ?? []);
              final healthGoals = List<String>.from(recipe['healthGoals'] ?? []);
              final ingredients = List<Map<String, dynamic>>.from(recipe['ingredients'] ?? []);

              return Card(
                margin: EdgeInsets.all(10),
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(recipeName, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      SizedBox(height: 4),
                      Text(description, style: TextStyle(color: Colors.grey[700])),
                      SizedBox(height: 8),
                      Text("Cuisine: $cuisine"),
                      if (prepTime.isNotEmpty) Text("Prep Time: $prepTime"),
                      SizedBox(height: 8),
                      if (dietaryPreferences.isNotEmpty)
                        Text("Dietary Preferences: ${dietaryPreferences.join(', ')}"),
                      if (healthGoals.isNotEmpty)
                        Text("Health Goals: ${healthGoals.join(', ')}"),
                      SizedBox(height: 8),
                      Text("Ingredients:", style: TextStyle(fontWeight: FontWeight.w600)),
                      ...ingredients.map((ingredient) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4.0),
                          child: Text(
                            "${ingredient['name']} - "
                                "Qty: ${ingredient['quantity']}, "
                                "Carbs: ${ingredient['carbs']}, "
                                "Fat: ${ingredient['fat']}, "
                                "Protein: ${ingredient['protein']}",
                            style: TextStyle(color: Colors.black87),
                          ),
                        );
                      }).toList(),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}