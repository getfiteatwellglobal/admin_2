// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:recipe/common/utils/app_colors.dart';
// import 'package:recipe/models/foodtornament_model.dart';
// // import 'package:recipe/utils/colors.dart';
// import 'package:recipe/widgets/foodtornament/user/ContestChallengescreen.dart';
// import 'package:recipe/widgets/foodtornament/voter/voterscreen.dart';

// class UserFoodTournamentScreen extends StatefulWidget {
//   const UserFoodTournamentScreen({super.key});

//   @override
//   State<UserFoodTournamentScreen> createState() =>
//       _UserFoodTournamentScreenState();
// }

// class _UserFoodTournamentScreenState extends State<UserFoodTournamentScreen> {
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
//   String? firstName;
//   String? userId;
//   bool isLoading = false;

//   @override
//   void initState() {
//     super.initState();
//     fetchData();
//   }

//   Future<void> fetchData() async {
//     try {
//       userId = FirebaseAuth.instance.currentUser!.uid;
//       DocumentSnapshot snapshot =
//           await _firestore.collection("users").doc(userId).get();
//       firstName = snapshot.get("firstName")?.toString() ?? '';
//     } catch (e) {
//       print('Error fetching data: $e');
//     } finally {
//       setState(() {
//         isLoading = false;
//       });
//     }
//   }

//   bool _isUserContestant(EventModel event) {
//     return event.contestants
//         .any((contestant) => contestant['name'] == firstName);
//   }

//   Stream<List<EventModel>> getEvents() {
//     return _firestore
//         .collection('events')
//         .orderBy('createdAt', descending: true)
//         .snapshots()
//         .map((snapshot) {
//       return snapshot.docs.map((doc) {
//         return EventModel.fromFirestore(doc);
//       }).toList();
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Food Challenges'),
//         centerTitle: true,
//         elevation: 0,
//         flexibleSpace: Container(
//           decoration: BoxDecoration(color: AppColors.grey),
//         ),
//       ),
//       body: isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : Padding(
//               padding: const EdgeInsets.all(12.0),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Text(
//                     'Ongoing Challenges',
//                     style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
//                   ),
//                   const SizedBox(height: 10),
//                   Expanded(
//                     child: StreamBuilder<List<EventModel>>(
//                       stream: getEvents(),
//                       builder: (context, snapshot) {
//                         if (snapshot.hasError) {
//                           return Center(
//                               child: Text('Error: ${snapshot.error}'));
//                         }
//                         if (!snapshot.hasData) {
//                           return const Center(
//                               child: CircularProgressIndicator());
//                         }

//                         final events = snapshot.data!;

//                         if (events.isEmpty) {
//                           return Center(
//                             child: Column(
//                               mainAxisAlignment: MainAxisAlignment.center,
//                               children: [
//                                 Icon(Icons.event_available,
//                                     size: 60, color: Colors.grey.shade400),
//                                 const SizedBox(height: 20),
//                                 const Text(
//                                   'No ongoing challenges',
//                                   style: TextStyle(
//                                       fontSize: 18, color: Colors.grey),
//                                 ),
//                                 const SizedBox(height: 10),
//                                 Text(
//                                   'Check back later or create your own!',
//                                   style: TextStyle(
//                                       fontSize: 14,
//                                       color: Colors.grey.shade500),
//                                 ),
//                               ],
//                             ),
//                           );
//                         }

//                         return ListView.builder(
//                           itemCount: events.length,
//                           itemBuilder: (context, index) {
//                             final event = events[index];
//                             final isContestant = _isUserContestant(event);
//                             return _buildEventCard(event, isContestant);
//                           },
//                         );
//                       },
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//     );
//   }

//   Widget _buildEventCard(EventModel event, bool isContestant) {
//     return Card(
//       elevation: 3,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12),
//       ),
//       margin: const EdgeInsets.symmetric(vertical: 8),
//       child: InkWell(
//         borderRadius: BorderRadius.circular(12),
//         onTap: () {
//           if (isContestant) {
//             Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (context) => ContestantChallengeScreen(
//                   eventModel: event,
//                 ),
//               ),
//             );
//           }
//         },
//         child: Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 event.battleName,
//                 style: const TextStyle(
//                   fontSize: 18,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               const SizedBox(height: 8),
//               Row(
//                 children: [
//                   Icon(Icons.person, size: 16, color: Colors.grey.shade600),
//                   const SizedBox(width: 4),
//                   Text(
//                     'Host: ${event.hostName ?? 'Unknown'}',
//                     style: TextStyle(color: Colors.grey.shade600),
//                   ),
//                   const SizedBox(width: 16),
//                   Icon(Icons.phone, size: 16, color: Colors.grey.shade600),
//                   const SizedBox(width: 4),
//                   Text(
//                     event.hostPhone ?? 'No phone',
//                     style: TextStyle(color: Colors.grey.shade600),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 8),
//               Row(
//                 children: [
//                   Icon(Icons.people, size: 16, color: Colors.grey.shade600),
//                   const SizedBox(width: 4),
//                   Text(
//                     '${event.contestants.length} participants',
//                     style: TextStyle(color: Colors.grey.shade600),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 12),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Container(
//                     padding:
//                         const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                     decoration: BoxDecoration(
//                       color: isContestant
//                           ? Colors.blue.shade50
//                           : Colors.grey.shade100,
//                       borderRadius: BorderRadius.circular(20),
//                       border: Border.all(
//                         color:
//                             isContestant ? Colors.blue : Colors.grey.shade300,
//                       ),
//                     ),
//                     child: Text(
//                       isContestant ? 'Participating' : 'Voter',
//                       style: TextStyle(
//                         color: isContestant
//                             ? Colors.blue.shade800
//                             : Colors.grey.shade800,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ),
//                   if (!isContestant)
//                     Row(
//                       children: [
//                         const SizedBox(width: 8),
//                         ElevatedButton(
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: AppColors.grey,
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(20),
//                             ),
//                           ),
//                           onPressed: () {
//                             Navigator.push(
//                               context,
//                               MaterialPageRoute(
//                                 builder: (context) => VotingScreen(
//                                   eventId: event.eventID,
//                                   battleName: '',
//                                   audienceVotesScore: '',
//                                 ),
//                               ),
//                             );
//                           },
//                           child: const Text(
//                             'Vote',
//                             style: TextStyle(color: AppColors.primaryColor),
//                           ),
//                         ),
//                       ],
//                     ),
//                   if (isContestant)
//                     ElevatedButton(
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.green.shade400,
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                       ),
//                       onPressed: () {
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (context) => ContestantChallengeScreen(
//                               eventModel: event,
//                             ),
//                           ),
//                         );
//                       },
//                       child: const Text(
//                         'Start Challenge',
//                         style: TextStyle(color: Colors.white),
//                       ),
//                     )
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../model/foodtornament_model.dart';
import '../../../utils/colors.dart';
import '../voter/voterscreen.dart';
import 'ContestChallengescreen.dart';

class UserFoodTournamentScreen extends StatefulWidget {
  const UserFoodTournamentScreen({super.key});

  @override
  State<UserFoodTournamentScreen> createState() =>
      _UserFoodTournamentScreenState();
}

class _UserFoodTournamentScreenState extends State<UserFoodTournamentScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String? firstName;
  String? userId;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchData() async {
    try {
      userId = FirebaseAuth.instance.currentUser!.uid;
      DocumentSnapshot snapshot =
      await _firestore.collection("users").doc(userId).get();
      firstName = "${snapshot.get("firstName")!} ${snapshot.get("lastName")!}" ?? '';
    } catch (e) {
      print('Error fetching data: $e');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  bool _isUserContestant(EventModel event) {
    return event.externalContestants
        .any((contestant) => contestant['name'] == firstName);
  }

  Stream<List<EventModel>> getEvents() {
    return _firestore
        .collection('events')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return EventModel.fromFirestore(doc);
      }).toList();
    });
  }

  void _showJoinDialog(EventModel event) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Contact Host to Join'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Challenge: ${event.battleName}'),
              const SizedBox(height: 10),
              Text('Host Name: ${event.hostName ?? 'Unknown'}'),
              const SizedBox(height: 10),
              Text('Phone: ${event.hostPhone ?? 'Not provided'}'),
              const SizedBox(height: 20),
              const Text(
                'Please contact the host directly to join this challenge.',
                style: TextStyle(fontSize: 14),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Food Challenges'),
        centerTitle: true,
        elevation: 0,
        foregroundColor: Colors.green,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ongoing Challenges',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: StreamBuilder<List<EventModel>>(
                stream: getEvents(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(
                        child: Text('Error: ${snapshot.error}'));
                  }
                  if (!snapshot.hasData) {
                    return const Center(
                        child: CircularProgressIndicator());
                  }

                  final events = snapshot.data!;

                  if (events.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.event_available,
                              size: 60, color: Colors.grey.shade400),
                          const SizedBox(height: 20),
                          const Text(
                            'No ongoing challenges',
                            style: TextStyle(
                                fontSize: 18, color: Colors.grey),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Check back later or create your own!',
                            style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade500),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: events.length,
                    itemBuilder: (context, index) {
                      final event = events[index];
                      final isContestant = _isUserContestant(event);
                      return _buildEventCard(event, isContestant);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEventCard(EventModel event, bool isContestant) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          if (isContestant) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ContestantChallengeScreen(
                  eventModel: event,
                ),
              ),
            );
          }
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Recipe Image with name overlay
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                  child: event.recipeImageUrl != null &&
                      event.recipeImageUrl!.isNotEmpty
                      ? CachedNetworkImage(
                    imageUrl: event.recipeImageUrl!,
                    width: double.infinity,
                    height: 150,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      height: 150,
                      color: Colors.grey[200],
                      child: const Center(
                          child: CircularProgressIndicator()),
                    ),
                    errorWidget: (context, url, error) => Container(
                      height: 150,
                      color: Colors.grey[200],
                      child: const Icon(Icons.fastfood),
                    ),
                  )
                      : Container(
                    height: 150,
                    color: Colors.grey[200],
                    child: const Center(
                      child: Icon(Icons.fastfood,
                          size: 50, color: Colors.grey),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Colors.black.withOpacity(0.7),
                          Colors.transparent,
                        ],
                      ),
                    ),
                    child: Text(
                      event.recipeName ?? 'Recipe Challenge',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.battleName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.person, size: 16, color: Colors.grey.shade600),
                      const SizedBox(width: 4),
                      Text(
                        'Host: ${event.hostName ?? 'Unknown'}',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                      const SizedBox(width: 16),
                      Icon(Icons.phone, size: 16, color: Colors.grey.shade600),
                      const SizedBox(width: 4),
                      Text(
                        event.hostPhone ?? 'No phone',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.people, size: 16, color: Colors.grey.shade600),
                      const SizedBox(width: 4),
                      Text(
                        '${event.internalContestants.length + event.externalContestants.length} participants',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () {
                          if (!isContestant) {
                            _showJoinDialog(event);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: isContestant
                                ? Colors.blue.shade50
                                : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isContestant
                                  ? Colors.blue
                                  : Colors.grey.shade300,
                            ),
                          ),
                          child: Text(
                            isContestant ? 'Participating' : 'Join',
                            style: TextStyle(
                              color: isContestant
                                  ? Colors.blue.shade800
                                  : Colors.grey.shade800,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      if (!isContestant)
                        Row(
                          children: [
                            const SizedBox(width: 8),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green.shade400,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => VotingScreen(
                                      eventId: event.eventID,
                                      battleName: event.battleName,
                                      audienceVotesScore: '',

                                    ),
                                  ),
                                );
                              },
                              child: const Text(
                                'Vote',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      if (isContestant)
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green.shade400,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ContestantChallengeScreen(
                                  eventModel: event,
                                ),
                              ),
                            );
                          },
                          child: const Text(
                            'Start Challenge',
                            style: TextStyle(color: Colors.white),
                          ),
                        )
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
