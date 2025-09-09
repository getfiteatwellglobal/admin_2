import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
// import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:http/http.dart' as http;

class ClassEventDetailScreen extends StatefulWidget {
  final String eventId;

  final bool isUser;

  final bool alreadyRegistered;

  final double price;
  final int totalNumberOfParticipants;
  final int currentNumberOfParticipants;
  final String day;
  final String date;
  final int startTimeHour;
  final int startTimeMinute;
  final int endTimeHour;
  final int endTimeMinute;
  final String venue;
  final List listOfParticipants;

  ClassEventDetailScreen({
    required this.price,
    required this.totalNumberOfParticipants,
    required this.currentNumberOfParticipants,
    required this.day,
    required this.date,
    required this.startTimeHour,
    required this.startTimeMinute,
    required this.endTimeHour,
    required this.endTimeMinute,
    required this.venue,
    required this.isUser,
    required this.eventId,
    required this.listOfParticipants,
    required this.alreadyRegistered,
  });

  @override
  State<ClassEventDetailScreen> createState() => _ClassEventDetailScreenState();
}

int friendsCounter = 0;

class _ClassEventDetailScreenState extends State<ClassEventDetailScreen> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    print("Part: ${widget.listOfParticipants}");
  }

  Map<String, dynamic>? paymentIntent;
  var listOfParticipants = [];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Tournament Details',
          // style: TextStyle(color: Colors.white),
        ),
        centerTitle: true ,
        // backgroundColor: Colors.green[700], // Darker shade of green for app bar
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Container(
            //   height: 200,
            //   width: MediaQuery.of(context).size.width,
            //   decoration: BoxDecoration(
            //     color:
            //         Colors.green[200], // Lighter shade of green for background
            //     borderRadius: BorderRadius.circular(10.0),
            //   ),
            //   child: ClipRRect(
            //     borderRadius: BorderRadius.circular(20),
            //     child: Image.network(
            //       "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTkZdhI8YPRsZWFMuv98jTF2ruH6B1_NETUBw&s",
            //       fit: BoxFit.cover,
            //     ),
            //   ),
            // ),
            // const SizedBox(height: 20.0),
            if (widget.isUser && !widget.alreadyRegistered)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    children: [
                      Row(
                        children: [
                          Text(
                            'Booking for friends too?',
                            style: TextStyle(
                                fontSize: 16.0,
                                fontWeight: FontWeight.bold,
                                color: Colors.black), // Text color set to green
                          ),
                          SizedBox(width: 10.0),
                          Row(
                            children: [
                              IconButton(
                                icon: Icon(Icons.remove),
                                onPressed: () {
                                  setState(() {
                                    if (friendsCounter > 0) {
                                      friendsCounter--;
                                    }
                                  });
                                },

                                color: Colors.black, // Icon color set to green
                              ),
                              Text(
                                friendsCounter.toString(),
                                style: TextStyle(
                                    fontSize: 16.0,
                                    color: Colors.black), // Text color set to green
                              ),
                              IconButton(
                                icon: Icon(Icons.add),
                                onPressed: () {
                                  setState(() {
                                    friendsCounter++;
                                  });
                                },
                                color: Colors.black, // Icon color set to green
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            if (widget.isUser && !widget.alreadyRegistered)
              Text(
                'Price: \$${widget.price * (friendsCounter + 1)}',
                style: TextStyle(
                    fontSize: 16.0,
                    color: Colors.black), // Text color set to green
              ),
            const SizedBox(
              height: 20,
            ),
            Text(
              'Price: \$${widget.price.toStringAsFixed(2)}',
              style: TextStyle(
                  fontSize: 18.0,
                  fontWeight: FontWeight.bold,
                  color: Colors.black), // Darker shade of green for text
            ),
            const SizedBox(height: 10.0),
            Text(
              'Total Number of Participants: ${widget.totalNumberOfParticipants}',
              style: TextStyle(
                  fontSize: 16.0,
                  color: Colors.black), // Darker shade of green for text
            ),
            const SizedBox(height: 10.0),
            Text(
              'Current Number of Participants: ${widget.currentNumberOfParticipants}',
              style: TextStyle(
                  fontSize: 16.0,
                  color: Colors.black), // Darker shade of green for text
            ),
            const SizedBox(height: 10.0),
            Text(
              'Day: ${widget.day}',
              style: TextStyle(
                  fontSize: 16.0,
                  color: Colors.black), // Darker shade of green for text
            ),
            const SizedBox(height: 10.0),
            Text(
              'Date: ${widget.date}',
              style: TextStyle(
                  fontSize: 16.0,
                  color: Colors.black), // Darker shade of green for text
            ),
            const SizedBox(height: 10.0),
            Text(
              'Time: ${widget.startTimeHour}:${widget.startTimeMinute} - ${widget.endTimeHour}:${widget.endTimeMinute}',
              style: TextStyle(
                  fontSize: 16.0,
                  color: Colors.black), // Darker shade of green for text
            ),
            const SizedBox(height: 10.0),
            Text(
              'Venue: ${widget.venue}',
              style: TextStyle(
                  fontSize: 16.0,
                  color: Colors.black), // Darker shade of green for text
            ),
            const SizedBox(height: 20.0),
            Text(
              'Participants:',
              style: TextStyle(
                  fontSize: 18.0,
                  fontWeight: FontWeight.bold,
                  color: Colors.black), // Darker shade of green for text
            ),
            const SizedBox(height: 10.0),
            ListView.builder(
              shrinkWrap: true,
              itemCount: widget.listOfParticipants.length,
              itemBuilder: (context, index) {
                var participant = widget.listOfParticipants[index]['name'];
                return ListTile(
                  title: Text(
                      participant
                          .toString()
                          .substring(0, participant.length - 1),
                      style: TextStyle(
                          color: Colors.black)), // Darker shade of green for text
                  // Darker shade of green for text
                );
              },
            ),
            const SizedBox(height: 20.0),
            Text(
              'Fair Play Rules:',
              style: TextStyle(
                  fontSize: 18.0,
                  fontWeight: FontWeight.bold,
                  color: Colors.black), // Darker shade of green for text
            ),
            const SizedBox(height: 10.0),
            Container(
              // Lighter shade of green for card background
              // elevation: 3, // Add shadow to the card
              // shape: RoundedRectangleBorder(
              //   borderRadius: BorderRadius.circular(10.0),
              // ),
              child: const Padding(
                padding: EdgeInsets.all(15.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '1. Respect for Opponents: Treat opponents with respect, regardless of the outcome of the game.',
                      style: TextStyle(
                          fontSize: 16.0,
                          color:
                              Colors.black), // Darker shade of green for text
                    ),
                    SizedBox(height: 10.0),
                    Text(
                      '2. Integrity: Play honestly and fairly, following the rules of the game at all times.',
                      style: TextStyle(
                          fontSize: 16.0,
                          color:
                              Colors.black), // Darker shade of green for text
                    ),
                    SizedBox(height: 10.0),
                    Text(
                      '3. Sportsmanship: Display good sportsmanship, including shaking hands with opponents after the game.',
                      style: TextStyle(
                          fontSize: 16.0,
                          color:
                              Colors.black), // Darker shade of green for text
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(
              height: 70,
            ),
          ],
        ),
      ),
      floatingActionButton: (widget.isUser && !widget.alreadyRegistered)
          ? FloatingActionButton(
              isExtended: true,
              onPressed: () {
                // Add your logic here for when the button is pressed
                makePayment(context);
              },
              backgroundColor:
                  Colors.black, // Darker shade of green for button
              child: const Text(
                'Join',
                style: TextStyle(color: Colors.white),
              ),
            )
          : null,
    );
  }

  Future<void> makePayment(BuildContext context) async {
    try {
      // Create payment intent data
      paymentIntent = await createPaymentIntent(
          '${(widget.price * (friendsCounter + 1) * 100).toInt()}', 'USD');
      // initialise the payment sheet setup
      // await Stripe.instance.initPaymentSheet(
      //   paymentSheetParameters: SetupPaymentSheetParameters(
      //     // Client secret key from payment data
      //     paymentIntentClientSecret: paymentIntent!['client_secret'],
      //     googlePay: const PaymentSheetGooglePay(
      //         // Currency and country code is accourding to India
      //         testEnv: true,
      //         currencyCode: "INR",
      //         merchantCountryCode: "IN"),
      //     // Merchant Name
      //     merchantDisplayName: 'Flutterwings',
      //     // return URl if you want to add
      //     // returnURL: 'flutterstripe://redirect',
      //   ),
      // );
      // Display payment sheet
      displayPaymentSheet();
    } catch (e) {
      print("exception $e");

      // if (e is StripeConfigException) {
      //   print("Stripe exception ${e.message}");
      // } else {
      //   print("exception $e");
      // }
    }
  }

  displayPaymentSheet() async {
    // try {
    //   // "Display payment sheet";
    //   // await Stripe.instance.presentPaymentSheet();
    //   // Show when payment is done
    //   // Displaying snackbar for it
    //   updateParticipantsList(widget.eventId);
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     const SnackBar(content: Text("Paid successfully")),
    //   );
    //   Navigator.of(context).pop();
    //   paymentIntent = null;
    // } on StripeException catch (e) {
    //   // If any error comes during payment
    //   // so payment will be cancelled
    //   print('Error: $e');

    //   ScaffoldMessenger.of(context).showSnackBar(
    //     const SnackBar(content: Text(" Payment Cancelled")),
    //   );
    // } catch (e) {
    //   print("Error in displaying");
    //   print('$e');
    // }
  }

  createPaymentIntent(String amount, String currency) async {
    try {
      Map<String, dynamic> body = {
        'amount': ((int.parse(amount) ~/ 100) * 100).toString(),
        'currency': currency,
        'payment_method_types[]': 'card',
      };
      var secretKey = "sk_test_Aj88eMqJMiIzbOq8XGHFQIB9";
      var response = await http.post(
        Uri.parse('https://api.stripe.com/v1/payment_intents'),
        headers: {
          'Authorization': 'Bearer $secretKey',
          'Content-Type': 'application/x-www-form-urlencoded'
        },
        body: body,
      );
      print('Payment Intent Body: ${response.body.toString()}');
      return jsonDecode(response.body.toString());
    } catch (err) {
      print('Error charging user: ${err.toString()}');
    }
  }

  Future<void> updateParticipantsList(
    String eventId,
  ) async {
    try {
      // Get the current user
      User? currentUser = FirebaseAuth.instance.currentUser;

      // Fetch the user's first name
      DocumentSnapshot userSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser!.uid)
          .get();
      String userName = userSnapshot['firstName'];
      await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser!.uid)
          .update({
        'joinedEvents': FieldValue.arrayUnion([widget.eventId])
      });
      // Prepare the list of participants
      List<Map<String, String>> updatedList = [];

      // Add the user's name to the list
      updatedList.add({'name': "$userName "});

      // Add friends' names to the list
      for (int i = 0; i < friendsCounter; i++) {
        updatedList.add({'name': 'Friend of $userName$i'});
      }
      print("Your updated list is $updatedList  and $friendsCounter");
      // Convert the list of participants to a format suitable for Firestore
      List<Map<String, dynamic>> participantsData = updatedList
          .map((participant) => {'name': participant['name']})
          .toList();

      // Update the participants list in Firestore
      await FirebaseFirestore.instance
          .collection('basketballevents')
          .doc(eventId)
          .update({
        'listOfParticipants': FieldValue.arrayUnion(updatedList),
      });

      print('List of participants updated successfully');
    } catch (error) {
      print('Error updating list of participants: $error');
    }
  }
}
