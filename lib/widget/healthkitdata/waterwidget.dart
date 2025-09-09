import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gitfit_admin/widget/healthkitdata/water_log_screen.dart';

class WaterIntakeWidget extends StatefulWidget {
  final Function(int)
      onGlassesChanged; // Callback to pass glasses count to parent

  const WaterIntakeWidget({Key? key, required this.onGlassesChanged})
      : super(key: key);

  @override
  _WaterIntakeWidgetState createState() => _WaterIntakeWidgetState();
}

class _WaterIntakeWidgetState extends State<WaterIntakeWidget> {
  int currentGlasses = 0; // Default glasses consumed
  final int totalGlasses = 10; // Daily goal
  bool _isLoading = true; // To show loading state

  @override
  void initState() {
    super.initState();
    _fetchWaterIntakeData(); // Fetch water intake data when the widget initializes
  }

  // Fetch water intake data from Firestore
  Future<void> _fetchWaterIntakeData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() {
        _isLoading = false;
      });
      return;
    }

    try {
      final doc = await FirebaseFirestore.instance
          .collection('healthkittarget')
          .doc(user.uid)
          .get();

      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        setState(() {
          currentGlasses = data['waterIntake']?.toInt() ?? 0;
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print("Error fetching water intake data: $e");
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Update water intake data in Firestore
  Future<void> _updateWaterIntakeInFirestore(int glasses) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      await FirebaseFirestore.instance
          .collection('healthkittarget')
          .doc(user.uid)
          .set(
        {
          'waterIntake': glasses, // Update only the water intake field
        },
        SetOptions(merge: true), // Merge with existing data
      );
      print("Water intake updated successfully!");
    } catch (e) {
      print("Error updating water intake: $e");
    }
  }

  void _incrementGlasses() {
    setState(() {
      if (currentGlasses < totalGlasses) {
        currentGlasses++;
      }
    });
    widget.onGlassesChanged(currentGlasses); // Notify parent of glasses change
    _updateWaterIntakeInFirestore(currentGlasses); // Update Firestore

    // Show SnackBar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added 1 glass of water! Total: $currentGlasses'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _decrementGlasses() {
    setState(() {
      if (currentGlasses > 0) {
        currentGlasses--;
      }
    });
    widget.onGlassesChanged(currentGlasses); // Notify parent of glasses change
    _updateWaterIntakeInFirestore(currentGlasses); // Update Firestore

    // Show SnackBar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Removed 1 glass of water! Total: $currentGlasses'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Water Goal',
          style: TextStyle(color: Colors.black, fontSize: 20),
        ),
        actions: [
          ElevatedButton(
            onPressed: (){
              Navigator.push(context, MaterialPageRoute(builder: (context) => WaterLogScreen()));
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white
            ),
            child: Text('Water Log'),
          )
        ],
      ),
      body: Center(
        child: Card(
          elevation: 4,
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '$currentGlasses of $totalGlasses Glasses',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                LinearProgressIndicator(
                  value: currentGlasses / totalGlasses,
                  minHeight: 6,
                  backgroundColor: Colors.grey[300],
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
                ),
                const SizedBox(height: 20),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.blueAccent,
                      ),
                    ),
                    Container(
                      width: 80,
                      height: 80,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                      ),
                      child: const Icon(
                        Icons.local_drink,
                        color: Colors.blue,
                        size: 40,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: _decrementGlasses,
                      icon: const Icon(Icons.remove_circle,
                          size: 36, color: Colors.blue),
                    ),
                    const SizedBox(width: 40),
                    IconButton(
                      onPressed: _incrementGlasses,
                      icon: const Icon(Icons.add_circle,
                          size: 36, color: Colors.blue),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  "1 Glass (8oz)",
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
