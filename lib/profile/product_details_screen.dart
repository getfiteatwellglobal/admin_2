import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../utils/colors.dart';
import 'app_constant.dart';

class ProductDetailScreen extends StatelessWidget {
  final Map<String, dynamic> product;
  ProductDetailScreen({required this.product});

  Future<Map<String, dynamic>> createPaymentIntent(double amount) async {
    try {
      int totalAmount = (amount * 100).toInt(); // Amount in cents
      Map<String, dynamic> body = {
        'amount': totalAmount.toString(), // Send as string in request body
        'currency': 'usd', // Update currency as needed
      };

      http.Response response = await http.post(
        Uri.parse('https://api.stripe.com/v1/payment_intents'), // Ensure the URL is correct
        body: body,
        headers: {
          'Authorization': 'Bearer $API_SECRET_KEY', // Replace with your actual API key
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

  void _makePayment(double amount, BuildContext context) async {
    try {
      Map<String, dynamic> paymentIntent = await createPaymentIntent(amount);
      var gpay = const PaymentSheetGooglePay(
        merchantCountryCode: 'US',
        currencyCode: 'USD',
      );
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          merchantDisplayName: 'Prospects',
          allowsDelayedPaymentMethods: true,
          paymentIntentClientSecret: paymentIntent['client_secret'],
          style: ThemeMode.dark,
          googlePay: gpay,
        ),
      );
      displayPaymentSheet(context);
    } catch (e) {
      print(e.toString());
    }
  }

  displayPaymentSheet(BuildContext context) async {
    try {
      await Stripe.instance.presentPaymentSheet();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Payment successful!')));
    } on Exception catch (e) {
      if (e is StripeException) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("${e.error.localizedMessage}")));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("$e")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(product['name'] ?? 'Product Details'),
      ),
      body:
      // SingleChildScrollView(
      //   child:
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product Image
              Container(
                height: 200,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: product['image'] != null
                        ? NetworkImage(product['image'])
                        : AssetImage('assets/placeholder.png') as ImageProvider,
                    fit: BoxFit.cover,
                  ),
                  borderRadius: BorderRadius.circular(8.0),
                ),
              ),
              SizedBox(height: 16.0),
              // Product Name
              Text(
                product['name'] ?? 'No name',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                ),
              ),
              SizedBox(height: 8.0),
              // Product Price
              Text(
                '\$${product['price']?.toString() ?? 'No price'}',
                style: TextStyle(
                  color: Colors.green,
                  fontSize: 20,
                ),
              ),
              SizedBox(height: 16.0),
              // Product Description
              Text(
                product['desc'] ?? 'No description available.',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.justify,
              ),
              Spacer(),
              // Buy Now Button
              Center(
                child: ElevatedButton(
                  onPressed: () {
                    // Call _makePayment with the product price
                    double price = 0;
                    if(product['price'] is String){
                      price = double.parse(product['price'] ?? 0);
                    } else {
                      price = product['price'] ?? 0;
                    }

                    _makePayment(price, context);
                  },
                  child: Text('Buy Now'),
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white, backgroundColor: AppColors.primaryColor,
                    minimumSize: Size(double.infinity, 40), // Full width button
                  ),
                ),
              ),
            ],
          // ),
        ),
      ),
    );
  }
}

       