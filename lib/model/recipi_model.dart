import 'package:cloud_firestore/cloud_firestore.dart';

class Recipe {
   String? id;
   String? recipeName;
   String? description;
   String? imageUrl;
   List<String>? ingredients;
   List<String>? steps;
   int? duration;
   String? category;

  Recipe({
     this.id,
     this.recipeName,
     this.description,
     this.imageUrl,
     this.ingredients,
     this.steps,
     this.duration,
    this.category,
  });

  factory Recipe.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map;
    return Recipe(
      id: doc.id,
      recipeName: data['recipeName'] ?? '',
      description: data['description'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      ingredients: List<String>.from(data['ingredients'] ?? []),
      steps: List<String>.from(data['steps'] ?? []),
      duration: data['duration'] ?? 0,
      category: data['category'] ?? '',
    );
  }

    Map<String, dynamic> toJson() {
    return {
      'recipeName': recipeName ?? "",
      'description': description  ?? "",
      'ingredients': ingredients,
      'steps': steps ,
      'imageUrl': imageUrl ?? "",
      'duration': duration ?? 0,
      'category': category ?? '',
    };
  }
}







// class Recipe {
//   final String recipeName;
//   final String? description;
//   final List<String> ingredients;
//   final List<String> steps;
//   final String? imageUrl;
//   final int? duration; // in minutes

//   Recipe({
//     required this.recipeName,
//      this.description,
//     required this.ingredients,
//     required this.steps,
//      this.imageUrl,
//      this.duration,
//   });

//   // You can add methods to convert the Recipe to/from JSON if needed.
//   factory Recipe.fromJson(Map<String, dynamic> json) {
//     return Recipe(
//       recipeName: json['recipeName'],
//       description: json['description'] ?? "",
//       ingredients: List<String>.from(json['ingredients']),
//       steps: List<String>.from(json['steps']),
//       imageUrl: json['imageUrl'] ?? "",
//       duration: json['duration'] ?? 0,
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'recipeName': recipeName ,
//       'description': description  ?? "",
//       'ingredients': ingredients,
//       'steps': steps ,
//       'imageUrl': imageUrl ?? "",
//       'duration': duration ?? 0,
//     };
//   }
// }
// //please open the firebase , im comming back in 10 mint 
// //we dont have recipie collection in firebase