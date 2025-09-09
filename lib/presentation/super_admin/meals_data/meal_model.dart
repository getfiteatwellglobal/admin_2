class Meal {
  final String id;
  final String name;
  final String description;
  final double price;
  final String category;
  final String imageUrl;
  final String restaurantId;

  Meal({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.imageUrl,
    required this.restaurantId,
  });

  factory Meal.fromMap(Map<String, dynamic> data, String id) {
    return Meal(
      id: id,
      name: data['name'],
      description: data['description'],
      price: (data['price'] as num).toDouble(),
      category: data['category'],
      imageUrl: data['imageUrl'],
      restaurantId: data['restaurantId'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'category': category,
      'imageUrl': imageUrl,
      'restaurantId': restaurantId,
    };
  }
}

