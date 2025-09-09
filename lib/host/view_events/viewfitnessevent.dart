import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

import '../create_event/createfitnessevent.dart';

class ViewFitnessEventHost extends StatefulWidget {
  final bool isUser;
  const ViewFitnessEventHost({super.key, required this.isUser});

  @override
  State<ViewFitnessEventHost> createState() => _ViewFitnessEventHostState();
}

class _ViewFitnessEventHostState extends State<ViewFitnessEventHost> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: InkWell(
          onTap: () {
            Navigator.of(context).pop();
          },
          child: const Icon(
            Icons.arrow_back_ios,
            color: Color(0xFF76B927),
          ),
        ),
        title: const Text(
          'Fitness Events',
          style: TextStyle(color: Color(0xFF76B927)),
        ),
      ),
      body: FitnessEventList(
        isUser: widget.isUser,
      ),
      floatingActionButton: widget.isUser
          ? null
          : FloatingActionButton(
              onPressed: () {
                Navigator.of(context)
                    .push(MaterialPageRoute(builder: (context) {
                  return CreateFitnessEvent(); // Navigate to CreateFitnessEvent
                }));
              },
              tooltip: 'Add Event',
              backgroundColor: Colors.green,
              child: const Icon(
                Icons.add,
                color: Colors.white,
              ),
            ),
    );
  }
}

class FitnessEventList extends StatelessWidget {
  final bool isUser;
  const FitnessEventList({super.key, required this.isUser});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('fitnessevents')
          .snapshots(), // Update collection name
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text('No fitness events available.'));
        }
        return ListView(
          padding: const EdgeInsets.all(8),
          children: snapshot.data!.docs.map((doc) {
            // Fetch fitness event fields
            final venue = doc['venue'];
            final listOfParticipants = doc['listOfParticipants'];
            final price = doc['price'] ?? '';
            final currentParticipants =
                doc['currentNumberOfParticipants'] ?? '';
            final totalParticipants = doc['totalNumberOfParticipants'] ?? '';
            final day = doc['day'] ?? '';
            final date = doc['date'] ?? '';
            final startTimeHour = doc['startTime'];
            final startTimeMinute = doc['startTime'];
            final endTimeHour = doc['endTime'];
            final activityType = doc['activityType'] ?? '';
            final workoutType = doc['workoutType'] ?? '';
            final intensityLevel = doc['intensityLevel'] ?? '';

            // final startTime =
            //     TimeOfDay(hour: startTimeHour, minute: startTimeMinute);
            // final endTime = TimeOfDay(hour: endTimeHour, minute: endTimeMinute);

            return GestureDetector(
              onTap: () async {},
              child: Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                margin: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.withOpacity(0.5))),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$activityType - $workoutType', // Display activity and workout type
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
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.fitness_center,
                              size: 16,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Intensity: $intensityLevel', // Display intensity level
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
                        // Navigator.of(context).push(MaterialPageRoute(
                        //   builder: (context) {
                        //     return EventDetailScreen(
                        //       eventId: doc.id,
                        //       price: price,
                        //       totalNumberOfParticipants: totalParticipants,
                        //       currentNumberOfParticipants:
                        //           listOfParticipants.length,
                        //       day: day,
                        //       date: date,
                        //       startTimeHour: startTimeHour,
                        //       startTimeMinute: startTimeMinute,
                        //       endTime: endTimeHour,
                        //       venue: venue,
                        //       isUser: isUser,
                        //       listOfParticipants: listOfParticipants,
                        //       alreadyRegistered:
                        //           joinedEvents.contains(doc.id) ? true : false,
                        //     );
                        //   },
                        // ));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xff64b231),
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
