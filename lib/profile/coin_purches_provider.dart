
// import 'dart:convert';

// import 'package:flutter/material.dart';
// import 'package:flutter_stripe/flutter_stripe.dart';
// import 'package:http/http.dart' as http;


// class CoinPurchesProvider extends ChangeNotifier {
//   String API_SECRET_KEY = "sk_test_4eC39HqLyjWDarjtT1zdp7dc";

//     Map<String, dynamic>? paymentIntent;
//   final List<Map<String, dynamic>> _coinPackages = [
//     {'amount': 1, 'coins': 10, 'image': 'assets/coins.jpeg'},
//     {'amount': 10, 'coins': 102, 'image': 'assets/coins.jpeg'},
//     {'amount': 20, 'coins': 206, 'image': 'assets/coins.jpeg'},
//     {'amount': 50, 'coins': 525, 'image': 'assets/coins.jpeg'},
//   ];
  
//   void _makePayment(int amountm, BuildContext context, amount) async {
//     try {
//       paymentIntent = await createPaymentIntent(amount);
//       var gpay = const PaymentSheetGooglePay(
//         merchantCountryCode: 'US',
//         currencyCode: 'USD',
//       );
//       await Stripe.instance.initPaymentSheet(
//         paymentSheetParameters: SetupPaymentSheetParameters(
//           merchantDisplayName: 'Prospects',
//           allowsDelayedPaymentMethods: true,
//           paymentIntentClientSecret: paymentIntent!['client_secret'],
//           style: ThemeMode.dark,
//           googlePay: gpay,
//         ),
//       );
//       displayPaymentSheet(context);
//     } catch (e) {
//       print(e.toString());
//     }
//   }

//    displayPaymentSheet(context) async {
//     try {
//       await Stripe.instance.presentPaymentSheet();
//       ScaffoldMessenger.of(context)
//           .showSnackBar(SnackBar(content: Text('Payment successful!')));
//     } on Exception catch (e) {
//       if (e is StripeException) {
//         ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(content: Text("${e.error.localizedMessage}")));
//       } else {
//         ScaffoldMessenger.of(context)
//             .showSnackBar(SnackBar(content: Text("$e")));
//       }
//     }
//   }

//   Future<Map<String, dynamic>> createPaymentIntent(int amount) async {
//     try {
//       int totalAmount = amount * 100; // Amount in cents
//       Map<String, dynamic> body = {
//         'amount': totalAmount.toString(), // Remove quotes to send as integer
//         'currency': 'usd', // Update currency as needed
//       };

//       http.Response response = await http.post(
//         Uri.parse(
//             'https://api.stripe.com/v1/payment_intents'), // Ensure the URL is correct
//         body: body,
//         headers: {
//           'Authorization': 'Bearer $API_SECRET_KEY',
//           'Content-Type':
//               'application/x-www-form-urlencoded', // Ensure the content type is correct
//         },
//       );

//       if (response.statusCode == 200) {
//         var data = jsonDecode(response.body);
//         return data;
//       } else {
//         throw Exception(
//             'Failed to create payment intent: ${response.statusCode}');
//       }
//     } catch (e) {
//       throw Exception(e.toString());
//     }
//   }
// }