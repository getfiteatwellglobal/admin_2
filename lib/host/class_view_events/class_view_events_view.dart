import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

import '../../judge/sport/createsportevent.dart';
import '../class_event_detail/class_event_detail_view.dart';

class ClassViewEventHost extends StatefulWidget {
  final bool isUser;
  const ClassViewEventHost({Key? key, required this.isUser});

  @override
  State<ClassViewEventHost> createState() => _ClassViewEventHostState();
}

class _ClassViewEventHostState extends State<ClassViewEventHost> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: InkWell(
          onTap: () {
            Navigator.of(context).pop();
          },
          child: Icon(
            Icons.arrow_back_ios,
            // color: Color(0xFF76B927),
          ),
        ),
        title: const Text(
          'Tournaments',
          // style: TextStyle(color: Color(0xFF76B927)),
        ),
        centerTitle: true,
        // Green app bar
      ),
      body: EventList(
        isUser: widget.isUser,
      ),
      floatingActionButton: widget.isUser
          ? null
          : FloatingActionButton(
              onPressed: () {
                Navigator.of(context)
                    .push(MaterialPageRoute(builder: (context) {
                  return CreateSportEvent(
                    initialSelection: [],
                  );
                }));
              },
              tooltip: 'Add Class',
              backgroundColor: Colors.black,
              child: const Icon(
                Icons.add,
                color: Colors.white,
              ), // Green floating action button
            ),
    );
  }
}

class EventList extends StatelessWidget {
  final bool isUser;
  const EventList({super.key, required this.isUser});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream:
          FirebaseFirestore.instance.collection('basketballevents').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text('No class available.'));
        }
        return ListView(
          padding: const EdgeInsets.all(8),
          children: snapshot.data!.docs.map((doc) {
            // Assuming your event model has appropriate fields
            final venue = doc['venue'];
            final sportyType = doc['sportType'];
            final listOfParticipants = doc['listOfParticipants'];
            final price = doc['price'] ?? ''; // Event price
            final currentParticipants = doc['currentNumberOfParticipants'] ??
                ''; // Current participants
            final totalParticipants =
                doc['totalNumberOfParticipants'] ?? ''; // Total participants

            final day = doc['day'] ?? ''; // Event day
            final date = doc['date'] ?? ''; // Event date
            // final startTimeHour = doc['startTime']['hour'].toString(); // Start time hour
            // final startTimeMinute =
            //     doc['startTime']['minute']; // Start time minutes
            // final endTimeHour = doc['endTime']['hour']; // End time hour
            // final endTimeMinute = doc['endTime']['minute']; // End time minutes

            final startTime =
                TimeOfDay(hour: 10, minute: 5);
            final endTime = TimeOfDay(hour: 2, minute: 10);

            return GestureDetector(
              onTap: () async {},
              child: Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                margin: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                    // color: Colors.lightGreen[50],
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.withOpacity(0.5))),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          sportyType,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.calendar_today,
                              size: 16,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '$date',
                              style: TextStyle(
                                color: Colors.grey[700],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on,
                              size: 16,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              venue,
                              style: TextStyle(
                                color: Colors.grey[700],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    ElevatedButton(
                      onPressed: () async {
                        // Add your join event logic here
                        DocumentSnapshot userSnapshot = await FirebaseFirestore
                            .instance
                            .collection('users')
                            .doc(FirebaseAuth.instance.currentUser!.uid)
                            .get();
                        List joinedEvents = [];
                        try {
                          joinedEvents = userSnapshot['joinedEvents'] ?? [];
                        } catch (e) {
                          joinedEvents = [];
                        }
                        Navigator.of(context).push(MaterialPageRoute(
                          builder: (context) {
                            return ClassEventDetailScreen(
                              eventId: doc.id,
                              price: price,
                              totalNumberOfParticipants: totalParticipants,
                              currentNumberOfParticipants:
                                  listOfParticipants.length,
                              day: day,
                              date: date,
                              startTimeHour: 10,
                              startTimeMinute: 5,
                              endTimeHour: 2,
                              endTimeMinute: 10,
                              venue: venue,
                              isUser: isUser,
                              listOfParticipants: listOfParticipants,
                              alreadyRegistered:
                                  joinedEvents.contains(doc.id) ? true : false,
                            );
                          },
                        ));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      child: const Text(
                        'Join',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  String _formatTimeOfDay(TimeOfDay timeOfDay) {
    final now = DateTime.now();
    final dateTime = DateTime(
        now.year, now.month, now.day, timeOfDay.hour, timeOfDay.minute);
    return DateFormat.jm().format(dateTime);
  }
}
