import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'my_pantry_screen.dart';

class AddPantryScreen extends StatefulWidget {
  @override
  _AddPantryScreenState createState() => _AddPantryScreenState();
}

class _AddPantryScreenState extends State<AddPantryScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _caloriesController = TextEditingController();
  final TextEditingController _proteinController = TextEditingController();
  final TextEditingController _fatController = TextEditingController();
  final TextEditingController _carbsController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();

  String? _selectedCategory;
  final List<String> _categories = [
    'Fruits',
    'Food',
    'Vegetables',
    'Nut Butters',
    'Jams & Jellies',
    'Nuts & Seeds',
    'Dark Chocolate Chips',
    'Pasta',
    'Tomato Paste',
    'Sugar',
    'Spices',
    'Oils',
    'Vegan Butters',
    'Vegan Salad Dressings',
    'Vegan Mayo'
  ];

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      try {
        final user = FirebaseAuth.instance.currentUser;
        await FirebaseFirestore.instance.collection('my_pantry').add({
          'userId': user?.uid,
          'category': _selectedCategory,
          'name': _nameController.text,
          'calories': _caloriesController.text.isNotEmpty
              ? double.tryParse(_caloriesController.text)
              : null,
          'protein': _proteinController.text.isNotEmpty
              ? double.tryParse(_proteinController.text)
              : null,
          'fat': _fatController.text.isNotEmpty
              ? double.tryParse(_fatController.text)
              : null,
          'carbs': _carbsController.text.isNotEmpty
              ? double.tryParse(_carbsController.text)
              : null,
          'quantity': int.tryParse(_quantityController.text) ?? 0,
          'createdAt': FieldValue.serverTimestamp(),
          'isDeleted': false
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Pantry item added!')),
        );
        _formKey.currentState!.reset();
        setState(() {
          _selectedCategory = null;
        });
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => MyPantryScreen()));
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add Pantry Item'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: InputDecoration(
                    labelText: 'Category',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5)
                  )
                ),
                items: _categories
                    .map(
                        (cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                    .toList(),
                onChanged: (value) => setState(() => _selectedCategory = value),
                validator: (value) =>
                    value == null ? 'Please select a category' : null,
              ),
              SizedBox(height: 20),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(labelText: 'Name',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5)
                    )),
                validator: (value) => value!.isEmpty ? 'Enter a name' : null,
              ),
              SizedBox(height: 20),
              TextFormField(
                controller: _caloriesController,
                decoration: InputDecoration(labelText: 'Calories (optional)',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5)
                    )),
                keyboardType: TextInputType.number,
              ),
              SizedBox(height: 20),
              TextFormField(
                controller: _proteinController,
                decoration: InputDecoration(labelText: 'Protein (optional)',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5)
                    )),
                keyboardType: TextInputType.number,
              ),
              SizedBox(height: 20),
              TextFormField(
                controller: _fatController,
                decoration: InputDecoration(labelText: 'Fat (optional)',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5)
                    )),
                keyboardType: TextInputType.number,
              ),
              SizedBox(height: 20),
              TextFormField(
                controller: _carbsController,
                decoration: InputDecoration(labelText: 'Carbs (optional)',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5)
                    )),
                keyboardType: TextInputType.number,
              ),
              SizedBox(height: 20),
              TextFormField(
                controller: _quantityController,
                decoration: InputDecoration(labelText: 'Serving',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5)
                    )),
                keyboardType: TextInputType.number,
                validator: (value) =>
                    value!.isEmpty || int.tryParse(value) == null
                        ? 'Enter a valid quantity'
                        : null,
              ),
              SizedBox(height: 20),
              SizedBox(
                height: 45,
                child: ElevatedButton(
                  onPressed: _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5)
                    )
                  ),
                  child: Text('Add Item',style: TextStyle(fontSize: 16),),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
