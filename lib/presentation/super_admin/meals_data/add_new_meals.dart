import 'dart:html';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:universal_html/html.dart';
import 'package:uuid/uuid.dart';
import 'meal_model.dart';
import 'meal_provider.dart';

class AddNewMeals extends StatefulWidget {
  final String restaurantId;
  const AddNewMeals({super.key, required this.restaurantId});

  @override
  State<AddNewMeals> createState() => _AddNewMealsState();
}

class _AddNewMealsState extends State<AddNewMeals> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _priceController = TextEditingController();
  String? _selectedCategory;
  File? _selectedImage;

  final _categories = [
    'Juices', 'NY Liberty - Got The Juice', 'Smoothies', 'Smoothie Bowls',
    'Salads', 'Wraps', 'Wellness Shots', 'Tasty Treats', 'other',
  ];

  void _pickImage() {
    final input = FileUploadInputElement()..accept = 'image/*';
    input.click();
    input.onChange.listen((_) {
      if (input.files!.isNotEmpty) {
        setState(() {
          _selectedImage = input.files!.first;
        });
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _selectedCategory == null || _selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields and select an image')),
      );
      return;
    }

    final id = const Uuid().v4();
    final mealProvider = Provider.of<MealProvider>(context, listen: false);
    final imageUrl = await mealProvider.uploadImage(_selectedImage!);

    final meal = Meal(
      id: id,
      name: _nameController.text.trim(),
      description: _descController.text.trim(),
      price: double.parse(_priceController.text.trim()),
      category: _selectedCategory!,
      imageUrl: imageUrl,
      restaurantId: widget.restaurantId,
    );

    await mealProvider.addMeal(meal);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Meal added successfully!')),
    );

    Navigator.pop(context); // Navigate back after success
  }

  @override
  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 600),
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Add New Meal', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Meal Name',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) => value!.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _descController,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) => value!.isEmpty ? 'Required' : null,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _priceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Price',
                      prefixIcon: Icon(Icons.attach_money),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) => value!.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _selectedCategory,
                    items: _categories.map((category) {
                      return DropdownMenuItem(value: category, child: Text(category));
                    }).toList(),
                    onChanged: (val) => setState(() => _selectedCategory = val),
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) => value == null ? 'Select a category' : null,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _pickImage,
                    icon: const Icon(Icons.image),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white
                    ),
                    label: const Text('Choose Image'),
                  ),
                  if (_selectedImage != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Selected: ${_selectedImage!.name}',
                      style: const TextStyle(color: Colors.green),
                    ),
                  ],
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 45,
                    child: ElevatedButton.icon(
                      onPressed: _submit,
                      icon: const Icon(Icons.check),
                      label: const Text('Add Meal'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white
                        ,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
