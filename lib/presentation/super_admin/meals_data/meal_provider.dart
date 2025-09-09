import 'dart:html';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'meal_model.dart';

class MealProvider with ChangeNotifier {
  final List<Meal> _meals = [];
  final _firestore = FirebaseFirestore.instance;
  final _storage = FirebaseStorage.instance;

  List<Meal> get meals => _meals;

  Future<void> fetchMeals(String restaurantId) async {
    final snapshot = await _firestore
        .collection('restaurants')
        .doc(restaurantId)
        .collection('meals')
        .get();

    _meals.clear();
    for (var doc in snapshot.docs) {
      _meals.add(Meal.fromMap(doc.data(), doc.id));
    }
    notifyListeners();
  }

  Future<String> uploadImage(File imageFile) async {
    final id = const Uuid().v4();
    final storageRef = _storage.ref().child('meal_images/$id');

    final uploadTask = storageRef.putBlob(imageFile);
    final snapshot = await uploadTask;
    return await snapshot.ref.getDownloadURL();
  }

  Future<void> addMeal(Meal meal) async {
    final docRef = _firestore
        .collection('restaurants')
        .doc(meal.restaurantId)
        .collection('meals')
        .doc(meal.id);

    await docRef.set(meal.toMap());
    _meals.add(meal);
    notifyListeners();
  }

  Future<List<Meal>> fetchMealByRestaurants(String restaurantId) async {
    try{
      final snapshot = await FirebaseFirestore.instance.collection('restaurants').doc(restaurantId).collection('meals').get();
      _meals.clear();
      for(var doc in snapshot.docs){
        try{
          _meals.add(Meal.fromMap(doc.data(), doc.id));
        } catch(e){
          print('Error parsing meal: ${doc.id} => ${doc.data()}');
          print(e.toString());
        }
      }

      notifyListeners();
      return _meals;
    }catch(e){
      print('Error fetching meal $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> fetchRestaurants() async{
    try{
      final snapshot = await FirebaseFirestore.instance.collection('excel_data').where('category', isEqualTo: 'Restaurants').get();
      return snapshot.docs.map((doc){
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch(e){
      debugPrint('Error fetching restaurants $e');
      return [];
    }
  }

  Future<void> scheduleMeal({
    required String userId,
    required String mealId,
    required String restaurantId,
    required DateTime dateTime,
    required bool syncWithCalendar,
  }) async{
    try{
      final scheduleData = {
        'userId': userId,
        'mealId': mealId,
        'restaurantId': restaurantId,
        'date': Timestamp.fromDate(dateTime),
        'time': Timestamp.fromDate(dateTime),
        'syncWithCalendar': syncWithCalendar,
        'createdAt': Timestamp.now(),
        'status': 'pending',
      };

      await _firestore.collection('scheduledMeals').add(scheduleData);
      notifyListeners();
    } catch(e){
      print('Error scheduling meal $e');
      rethrow;
    }
  }
}
