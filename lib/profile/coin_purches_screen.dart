import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../../utils/app_constant.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/colors.dart';

class CoinPurchaseScreen extends StatefulWidget {
  @override
  _CoinPurchaseScreenState createState() => _CoinPurchaseScreenState();
}

class _CoinPurchaseScreenState extends State<CoinPurchaseScreen> {
  Map<String, dynamic>? paymentIntent;
  final List<Map<String, dynamic>> _coinPackages = [
    {'amount': 1, 'coins': 10, 'image': 'assets/coins.jpeg'},
    {'amount': 10, 'coins': 102, 'image': 'assets/coins.jpeg'},
    {'amount': 20, 'coins': 206, 'image': 'assets/coins.jpeg'},
    {'amount': 50, 'coins': 525, 'image': 'assets/coins.jpeg'},
  ];

  @override
  void initState() {
    super.initState();
  }

  Future<Map<String, dynamic>> createPaymentIntent(int amount) async {
    print(amount);
    try {
      int totalAmount = amount * 100; // Amount in cents
      Map<String, dynamic> body = {
        'amount': totalAmount.toString(),
        'currency': 'usd',
      };

      http.Response response = await http.post(
        Uri.parse('https://api.stripe.com/v1/payment_intents'),
        body: body,
        headers: {
          'Authorization': 'Bearer $API_SECRET_KEY',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
      );

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        return data;
      } else {
        throw Exception('Failed to create payment intent: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  void _makePayment(int amount) async {
    print(amount);
    try {
      paymentIntent = await createPaymentIntent(amount);
      var gpay = const PaymentSheetGooglePay(
        merchantCountryCode: 'US',
        currencyCode: 'USD',
      );
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          merchantDisplayName: 'Prospects',
          allowsDelayedPaymentMethods: true,
          paymentIntentClientSecret: paymentIntent!['client_secret'],
          style: ThemeMode.dark,
          googlePay: gpay,
        ),
      );
      displayPaymentSheet(amount);
    } catch (e) {
      print(e.toString());
    }
  }

  displayPaymentSheet(int amount) async {
    print(amount);
    try {
      await Stripe.instance.presentPaymentSheet();
      await _updateUserCoins(amount);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Payment successful!')));
      // Navigator.pushReplacement(
      //   context,
      //   MaterialPageRoute(builder: (context) => HomeScreen()), // Navigate to HomeScreen
      // );
    } on Exception catch (e) {
      if (e is StripeException) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("${e.error.localizedMessage}")));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("$e")));
      }
    }
  }

  Future<void> _updateUserCoins(int amount) async {
    try {
      // Get the current user's ID
      String userId = FirebaseAuth.instance.currentUser!.uid;

      // Fetch current coins from Firestore
      DocumentSnapshot userDoc = await FirebaseFirestore.instance.collection('users').doc(userId).get();
      if (!userDoc.exists) return;

      int currentCoins = userDoc.get('total_coins') ?? 0;
      int newCoins = currentCoins + _getCoinsForAmount(amount);

      // Update Firestore
      await FirebaseFirestore.instance.collection('users').doc(userId).update({
        'total_coins': newCoins,
      });
    } catch (e) {
      print("Failed to update user coins: $e");
    }
  }

  int _getCoinsForAmount(int amount) {
    // Map coin amounts to packages
    for (var package in _coinPackages) {
      if (package['amount'] == amount) {
        return package['coins'];
      }
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Text('Coin Purchase'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Expanded(
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 3 / 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemCount: _coinPackages.length,
                itemBuilder: (context, index) {
                  final package = _coinPackages[index];
                  return Stack(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          image: DecorationImage(
                            image: AssetImage(package['image']),
                            fit: BoxFit.cover,
                          ),
                          borderRadius: BorderRadius.circular(8.0),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.5),
                              spreadRadius: 1,
                              blurRadius: 5,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8.0),
                          color: Colors.black.withOpacity(0.6),
                        ),
                      ),
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                Text(
                                  '\$${package['amount']}',
                                  style: TextStyle(fontSize: 24, color: Colors.white),
                                ),
                                Text(
                                  '(${package['coins']} coins)',
                                  style: TextStyle(fontSize: 18, color: Colors.white),
                                ),
                              ],
                            ),
                            SizedBox(height: 10),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryColor,
                                foregroundColor: Colors.white,
                              ),
                              child: Text('Buy Now'),
                              onPressed: () {
                                int price = (package['amount'] ?? 0).toInt();
                                _makePayment(price);
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

