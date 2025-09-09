// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:intl/intl.dart';
// import 'package:recipe/host/create_event/createsportevent.dart';
// import 'package:recipe/host/event_detail/event_detail_view.dart';

// class ViewEventHost extends StatefulWidget {
//   final bool isUser;
//   const ViewEventHost({super.key, required this.isUser});

//   @override
//   State<ViewEventHost> createState() => _ViewEventHostState();
// }

// class _ViewEventHostState extends State<ViewEventHost> {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         leading: InkWell(
//           onTap: () {
//             Navigator.of(context).pop();
//           },
//           child: const Icon(
//             Icons.arrow_back_ios,
//             color: Color(0xFF76B927),
//           ),
//         ),
//         title: const Text(
//           'Sport Events',
//           style: TextStyle(color: Color(0xFF76B927)),
//         ),
//         // Green app bar
//       ),
//       body: EventList(
//         isUser: widget.isUser,
//       ),
//       floatingActionButton: widget.isUser
//           ? null
//           : FloatingActionButton(
//               onPressed: () {
//                 Navigator.of(context)
//                     .push(MaterialPageRoute(builder: (context) {
//                   return CreateSportEvent();
//                 }));
//               },
//               tooltip: 'Add Event',
//               backgroundColor: Colors.green,
//               child: const Icon(
//                 Icons.add,
//                 color: Colors.white,
//               ), // Green floating action button
//             ),
//     );
//   }
// }

// class EventList extends StatelessWidget {
//   final bool isUser;
//   const EventList({super.key, required this.isUser});

//   @override
//   Widget build(BuildContext context) {
//     return StreamBuilder<QuerySnapshot>(
//       stream:
//           FirebaseFirestore.instance.collection('basketballevents').snapshots(),
//       builder: (context, snapshot) {
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return const Center(child: CircularProgressIndicator());
//         }
//         if (snapshot.hasError) {
//           return Center(child: Text('Error: ${snapshot.error}'));
//         }
//         if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//           return const Center(child: Text('No events available.'));
//         }
//         return ListView(
//           padding: const EdgeInsets.all(8),
//           children: snapshot.data!.docs.map((doc) {
//             // Assuming your event model has appropriate fields
//             final venue = doc['venue'];
//             final listOfParticipants = doc['listOfParticipants'];
//             final price = doc['price'] ?? ''; // Event price
//             final currentParticipants = doc['currentNumberOfParticipants'] ??
//                 ''; // Current participants
//             final totalParticipants =
//                 doc['totalNumberOfParticipants'] ?? ''; // Total participants

//             final day = doc['day'] ?? ''; // Event day
//             final date = doc['date'] ?? ''; // Event date
//             final startTimeHour = doc['startTime']['hour']; // Start time hour
//             final startTimeMinute =
//                 doc['startTime']['minute']; // Start time minutes
//             final endTimeHour = doc['endTime']['hour']; // End time hour
//             final endTimeMinute = doc['endTime']['minute']; // End time minutes

//             final startTime =
//                 TimeOfDay(hour: startTimeHour, minute: startTimeMinute);
//             final endTime = TimeOfDay(hour: endTimeHour, minute: endTimeMinute);

//             return GestureDetector(
//               onTap: () async {},
//               child: Container(
//                 padding:
//                     const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
//                 margin: const EdgeInsets.symmetric(vertical: 8),
//                 decoration: BoxDecoration(
//                     // color: Colors.lightGreen[50],
//                     borderRadius: BorderRadius.circular(10),
//                     border: Border.all(color: Colors.grey.withOpacity(0.5))),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         const Text(
//                           'Test tournament',
//                           style: TextStyle(
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                         const SizedBox(height: 4),
//                         Row(
//                           children: [
//                             const Icon(
//                               Icons.calendar_today,
//                               size: 16,
//                               color: Colors.grey,
//                             ),
//                             const SizedBox(width: 4),
//                             Text(
//                               '$date',
//                               style: TextStyle(
//                                 color: Colors.grey[700],
//                               ),
//                             ),
//                           ],
//                         ),
//                         const SizedBox(height: 4),
//                         Row(
//                           children: [
//                             const Icon(
//                               Icons.location_on,
//                               size: 16,
//                               color: Colors.grey,
//                             ),
//                             const SizedBox(width: 4),
//                             Text(
//                               venue,
//                               style: TextStyle(
//                                 color: Colors.grey[700],
//                               ),
//                             ),
//                           ],
//                         ),
//                       ],
//                     ),
//                     ElevatedButton(
//                       onPressed: () async {
//                         // Add your join event logic here
//                         DocumentSnapshot userSnapshot = await FirebaseFirestore
//                             .instance
//                             .collection('users')
//                             .doc(FirebaseAuth.instance.currentUser!.uid)
//                             .get();
//                         List joinedEvents = [];
//                         try {
//                           joinedEvents = userSnapshot['joinedEvents'] ?? [];
//                         } catch (e) {
//                           joinedEvents = [];
//                         }
//                         Navigator.of(context).push(MaterialPageRoute(
//                           builder: (context) {
//                             return EventDetailScreen(
//                               eventId: doc.id,
//                               price: price,
//                               totalNumberOfParticipants: totalParticipants,
//                               currentNumberOfParticipants:
//                                   listOfParticipants.length,
//                               day: day,
//                               date: date,
//                               startTimeHour: startTimeHour,
//                               startTimeMinute: startTimeMinute,
//                               endTimeHour: endTimeHour,
//                               endTimeMinute: endTimeMinute,
//                               venue: venue,
//                               isUser: isUser,
//                               listOfParticipants: listOfParticipants,
//                               alreadyRegistered:
//                                   joinedEvents.contains(doc.id) ? true : false,
//                             );
//                           },
//                         ));
//                       },
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: const Color(0xff64b231),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(25),
//                         ),
//                       ),
//                       child: const Text(
//                         'Join',
//                         style: TextStyle(color: Colors.white),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             );
//           }).toList(),
//         );
//       },
//     );
//   }

//   String _formatTimeOfDay(TimeOfDay timeOfDay) {
//     final now = DateTime.now();
//     final dateTime = DateTime(
//         now.year, now.month, now.day, timeOfDay.hour, timeOfDay.minute);
//     return DateFormat.jm().format(dateTime);
//   }
// }

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

import '../../judge/sport/createsportevent.dart';
import '../../utils/colors.dart';

class ViewEventHost extends StatefulWidget {
  final bool isUser;
  const ViewEventHost({super.key, required this.isUser});

  @override
  State<ViewEventHost> createState() => _ViewEventHostState();
}

class _ViewEventHostState extends State<ViewEventHost> {
  final List<String> _sports = [
    'Basketball',
    'Football',
    'Tennis',
    'Volleyball',
    'Cricket',
    'Badminton',
    'Swimming',
    'Running',
    'Cycling',
  ];

  // Filter criteria
  String? _selectedDate;
  String? _selectedVenue;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _sports.length,
      child: Scaffold(
        appBar: AppBar(
          leading: InkWell(
            onTap: () {
              Navigator.of(context).pop();
            },
            child: const Icon(
              Icons.arrow_back_ios,
              color: AppColors.primaryColor,
            ),
          ),
          title: const Text(
            'Sport Events',
            style: TextStyle(
              color: AppColors.primaryColor,
            ),
          ),
          bottom: TabBar(
            isScrollable: true,
            tabs: _sports.map((sport) => Tab(text: sport)).toList(),
          ),
          actions: [],
        ),
        body: TabBarView(
          children: _sports.map((sport) {
            return EventList(
              isUser: widget.isUser,
              sport: sport,
              selectedDate: _selectedDate,
              selectedVenue: _selectedVenue,
            );
          }).toList(),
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
                tooltip: 'Add Event',
                backgroundColor: Colors.green,
                child: const Icon(
                  Icons.add,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }

  void _showFilterDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Filter Events'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Date',
                  hintText: 'Enter date (e.g., 2023-10-15)',
                ),
                onChanged: (value) {
                  setState(() {
                    _selectedDate = value;
                  });
                },
              ),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Venue',
                  hintText: 'Enter venue',
                ),
                onChanged: (value) {
                  setState(() {
                    _selectedVenue = value;
                  });
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Apply'),
            ),
          ],
        );
      },
    );
  }
}

class EventList extends StatelessWidget {
  final bool isUser;
  final String sport;
  final String? selectedDate;
  final String? selectedVenue;

  const EventList({
    super.key,
    required this.isUser,
    required this.sport,
    this.selectedDate,
    this.selectedVenue,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('${sport.toLowerCase()}events')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text('No events available.'));
        }

        // Apply filters
        final filteredDocs = snapshot.data!.docs.where((doc) {
          final date = doc['date'] ?? '';
          final venue = doc['venue'] ?? '';

          bool matchesDate = selectedDate == null || date == selectedDate;
          bool matchesVenue = selectedVenue == null || venue == selectedVenue;

          return matchesDate && matchesVenue;
        }).toList();

        if (filteredDocs.isEmpty) {
          return const Center(
              child: Text('No events match the filter criteria.'));
        }

        return ListView(
          padding: const EdgeInsets.all(8),
          children: filteredDocs.map((doc) {
            final venue = doc['venue'];
            final listOfParticipants = doc['listOfParticipants'];
            final price = doc['price'] ?? '';
            final currentParticipants =
                doc['currentNumberOfParticipants'] ?? '';
            final totalParticipants = doc['totalNumberOfParticipants'] ?? '';
            final day = doc['day'] ?? '';
            final date = doc['date'] ?? '';
            final startTimeHour = doc['startTime'];
            final endTime = doc['endTime'];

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
                          "${doc['sportType']}",
                          style: TextStyle(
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
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.grey,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      child: const Text(
                        'Join',
                        style: TextStyle(color: AppColors.primaryText),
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
}
