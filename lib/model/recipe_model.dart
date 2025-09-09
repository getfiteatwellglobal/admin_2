class RecipeModel {
  final String id;
  final String recipeName;
  final String imageUrl;
  final int duration;
  final String description; 
  final List<String> ingredients;
  final List<String> steps;
  final String? category;
  final int? servings;
  final int? calories;
  final String? notes;

  RecipeModel({
    required this.id,
    required this.recipeName,
    required this.imageUrl,
    required this.duration,
    required this.description,
    required this.ingredients,
    required this.steps,
    this.category,
    this.servings,
    this.calories,
    this.notes,
  });

  factory RecipeModel.fromFirestore(String id, Map<String, dynamic> data) {
    return RecipeModel(
      id: id,
      recipeName: data['recipeName'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      duration: data['duration'] ?? 0,
      description: data['description'] ?? '',
      ingredients: List<String>.from(data['ingredients'] ?? []),
      steps: List<String>.from(data['steps'] ?? []),
      category: data['category'],
      servings: data['servings'],
      calories: data['calories'],
      notes: data['notes'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'recipeName': recipeName,
      'imageUrl': imageUrl,
      'duration': duration,
      'description': description,
      'ingredients': ingredients,
      'steps': steps,
      'category': category,
      'servings': servings,
      'calories': calories,
      'notes': notes,
    };
  }
}
