import 'package:flutter/material.dart';

class ItemListScreen extends StatefulWidget {
  const ItemListScreen({super.key});

  @override
  State<ItemListScreen> createState() => _ItemListScreenState();
}

class _ItemListScreenState extends State<ItemListScreen> {
  List<bool> _isSelected = [false, false, false, false, false, false];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping'),
        backgroundColor: Colors.black,
      ),
      body: Container(
        color: Colors.black.withOpacity(.9),
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Fruits and Vegetables',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
              _buildVegetableItem('assets/vegetable1.png', 'Avocado', 0),
              _buildVegetableItem('assets/vegetable2.png', 'Broccoli', 1),
              _buildVegetableItem('assets/vegetable1.png', 'Carrots', 2),
              _buildVegetableItem('assets/vegetable2.png', 'Celery', 3),
              _buildVegetableItem('assets/vegetable1.png', 'Cucumber', 4),
              _buildVegetableItem('assets/vegetable2.png', 'Lettuce', 5),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVegetableItem(
      String imagePath, String vegetableName, int index) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white, // Background color of the circle
          ),
          padding: EdgeInsets.all(8.0), // Padding inside the circle container
          child: CircleAvatar(
            backgroundColor: Colors.transparent,
            backgroundImage: AssetImage(imagePath), // Your image asset
            radius: 30, // Radius of the circular image
          ),
        ),
        title: Text(
          vegetableName,
          style: const TextStyle(fontSize: 18, color: Colors.white),
        ),
        trailing: Checkbox(
          value: _isSelected[index],
          onChanged: (bool? newValue) {
            setState(() {
              _isSelected[index] = newValue!;
            });
          },
          activeColor: Colors.black,
          checkColor: Colors.white,
        ),
      ),
    );
  }
}
