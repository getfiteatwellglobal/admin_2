import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class RestaurantCreateCouponScreen extends StatefulWidget {
  final String restaurantId;
  const RestaurantCreateCouponScreen({super.key, required this.restaurantId});

  @override
  State<RestaurantCreateCouponScreen> createState() =>
      _RestaurantCreateCouponScreenState();
}

class _RestaurantCreateCouponScreenState
    extends State<RestaurantCreateCouponScreen> {
  String? selectedCouponId;
  String? selectedTerms;
  final TextEditingController _offerController = TextEditingController();

  Future<List<QueryDocumentSnapshot>> fetchCoupons() async {
    final snapshot =
        await FirebaseFirestore.instance.collection('coupons').get();
    return snapshot.docs;
  }

  void saveRestaurantCoupon() async {
    if (selectedCouponId == null || _offerController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please select a coupon and enter an offer.')),
      );
      return;
    }

    final couponDoc = await FirebaseFirestore.instance
        .collection('coupons')
        .doc(selectedCouponId)
        .get();

    await FirebaseFirestore.instance.collection('restaurant_coupons').add({
      'couponId': selectedCouponId,
      'couponCode': couponDoc['code'],
      'terms': couponDoc['terms'],
      'offerText': _offerController.text.trim().toString(),
      'createdAt': FieldValue.serverTimestamp(),
      'restaurantId': widget.restaurantId
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Offer saved successfully!')),
    );

    _offerController.clear();
    setState(() {
      selectedCouponId = null;
      selectedTerms = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Restaurant Offer'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: FutureBuilder(
          future: fetchCoupons(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError ||
                !snapshot.hasData ||
                snapshot.data!.isEmpty) {
              return const Center(child: Text("No coupons available"));
            }

            final coupons = snapshot.data!;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Select Coupon',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(
                  height: 8,
                ),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  value: selectedCouponId,
                  hint: const Text('Select a coupon'),
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                  ),
                  items: coupons.map((doc) {
                    return DropdownMenuItem(
                      value: doc.id,
                      child: Text(doc['code']),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedCouponId = value;
                      selectedTerms =
                          coupons.firstWhere((doc) => doc.id == value)['terms'];
                    });
                  },
                ),
                const SizedBox(height: 16),
                if (selectedTerms != null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Terms & Conditions", style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(selectedTerms!),
                    ],
                  ),
                const SizedBox(height: 24),
                const Text("Enter Offer Text", style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                TextField(
                  controller: _offerController,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: "e.g. Get 15% off on next order",
                  ),
                ),
                const SizedBox(height: 24),
                Center(
                  child: SizedBox(
                    height: 45,
                    child: ElevatedButton(
                      onPressed: saveRestaurantCoupon,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5))
                      ),
                      child: const Text("Save Offer"),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
