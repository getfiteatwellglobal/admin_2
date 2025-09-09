import 'package:add_2_calendar/add_2_calendar.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'View_All_Member_Screens.dart';
import 'group_events/group_events_screen.dart';

class ViewGroupDetailsScreen extends StatefulWidget {
  final String groupId;
  final String groupName;
  final String groupImage;

  const ViewGroupDetailsScreen(
      {super.key,
      required this.groupId,
      required this.groupName,
      required this.groupImage});

  @override
  State<ViewGroupDetailsScreen> createState() => _ViewGroupDetailsScreenState();
}

class _ViewGroupDetailsScreenState extends State<ViewGroupDetailsScreen> {
  String selectedValue = '6 AM';

  List<Map<String, dynamic>> pollList = [];
  bool isLoadingPolls = true;
  bool isLoadingEvents = true;

  @override
  void initState() {
    super.initState();
    fetchGroupPolls(widget.groupId);
    fetchEvents();
  }

  Future<void> fetchGroupPolls(String groupId) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('daily_polls')
        .where('groupId', isEqualTo: groupId)
        .orderBy('timestamp', descending: true)
        .get();

    final List<Map<String, dynamic>> loadedPolls = [];

    for (final doc in snapshot.docs) {
      final data = doc.data();
      final options = (data['options'] as List).cast<String>();
      final votes = (data['votes'] as List).cast<int>();
      final totalVotes = data['totalVotes'] ?? 0;
      final pollId = doc.id;

      final pollResultSnapshot = await doc.reference
          .collection('polls_result')
          .doc(FirebaseAuth.instance.currentUser!.uid)
          .get();

      String? selectedOption = pollResultSnapshot.exists
          ? pollResultSnapshot.data()!['selectedOption']
          : null;

      List<Map<String, dynamic>> pollOptions = [];

      for (int i = 0; i < options.length; i++) {
        final percentage = totalVotes > 0 ? (votes[i] / totalVotes) * 100 : 0.0;
        pollOptions.add({
          'text': options[i],
          'percentage': percentage,
          'isSelected': selectedOption == options[i],
        });
      }

      loadedPolls.add({
        'pollId': pollId,
        'question': data['question'],
        'totalVotes': "$totalVotes responses",
        'options': pollOptions,
      });
    }

    setState(() {
      pollList = loadedPolls;
      isLoadingPolls = false;
    });
  }

  Future<void> voteOnPoll({
    required String pollId,
    required String selectedOption,
    required String userId,
  }) async {
    final pollRef = FirebaseFirestore.instance.collection('daily_polls').doc(pollId);
    final pollResultRef = pollRef.collection('polls_result').doc(userId);

    final resultSnap = await pollResultRef.get();

    if (!resultSnap.exists) {
      await pollResultRef.set({
        'userId': userId,
        'pollId': pollId,
        'selectedOption': selectedOption,
        'timestamp': FieldValue.serverTimestamp(),
      });

      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final snapshot = await transaction.get(pollRef);
        final data = snapshot.data()!;
        final options = (data['options'] as List).cast<String>();
        final votes = (data['votes'] as List).cast<int>();
        final totalVotes = (data['totalVotes'] ?? 0) as int;

        final index = options.indexOf(selectedOption);
        if (index >= 0) {
          votes[index] += 1;
          transaction.update(pollRef, {
            'votes': votes,
            'totalVotes': totalVotes + 1,
          });
        }
      });

      await fetchGroupPolls(widget.groupId); // refresh UI
    }
  }

  List<Map<String, dynamic>> events = [];

  Future<void> fetchEvents() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('groupsEvents')
          .where('groupId', isEqualTo: widget.groupId)
          .orderBy('timestamp', descending: true)
          .get();

      final fetchedEvents = snapshot.docs.map((doc) => doc.data()).toList();

      setState(() {
        events = fetchedEvents;
        isLoadingEvents = false;
      });
    } catch (e) {
      print('Error fetching events: $e');
    }
  }

  Future<void> _joinEvent(Map<String, dynamic> event, String eventDocId) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    final userId = currentUser.uid;
    final groupId = widget.groupId;
    final userDoc = await FirebaseFirestore.instance.collection('users').doc(userId).get();
    final userName = userDoc.data()?['firstName'] + ' ' + userDoc.data()?['lastName'] ?? 'Unknown';
    final eventName = event['eventName'] ?? '';
    final date = event['date'] ?? '';
    final startTime = event['startTime'] ?? '';
    final endTime = event['endTime'] ?? '';
    final venue = event['venue'] ?? '';
    final description = event['description'] ?? '';

    // Fix: Date with AM/PM
    final format = DateFormat("yyyy-MM-dd hh:mm a");
    final startDateTime = format.parse('$date $startTime');
    final endDateTime = format.parse('$date $endTime');

    final joinedUserRef = FirebaseFirestore.instance
        .collection('groupsEvents')
        .doc(eventDocId)
        .collection('joinedUsers')
        .doc(userId);

    final docExists = (await joinedUserRef.get()).exists;
    if (!docExists) {
      await joinedUserRef.set({
        'userId': userId,
        'userName': userName,
        'groupId': widget.groupId,
        'joinedAt': FieldValue.serverTimestamp(),
      });

      final calendarEvent = Event(
        title: eventName,
        description: description,
        location: venue,
        startDate: startDateTime,
        endDate: endDateTime,
        allDay: false,
      );

      await Add2Calendar.addEvent2Cal(calendarEvent);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Event joined & added to calendar!')),
      );

      setState(() {}); // refresh UI
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: Size(MediaQuery.of(context).size.width, 45),
          child: Column(
            children: [
              Divider(thickness: 2,),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Text("Members: 24"),
                    Text("Events: 3"),
                    Text("Leaders: 2"),
                  ],
                ),
              ),
            ],
          ),
        ),
        title: Row(
          children: [
            widget.groupImage.isNotEmpty
                ? CircleAvatar(
                    child: Image.network(widget.groupImage),
                  )
                : CircleAvatar(
                    child: Icon(Icons.group),
                  ),
            SizedBox(
              width: 20,
            ),
            Expanded(child: Text(widget.groupName,overflow: TextOverflow.ellipsis,)),
          ],
        ),
        backgroundColor: Colors.white,
        actions: [IconButton(onPressed: () {}, icon: Icon(Icons.share))],
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              isLoadingPolls
                  ? Center(child: CircularProgressIndicator())
                  : pollList.isEmpty
                  ? Center(child: Text("No polls available"))
                  : CarouselSlider(
                options: CarouselOptions(
                  height: 340,
                  enlargeCenterPage: false,
                  enableInfiniteScroll: false,
                  autoPlay: true,
                  viewportFraction: 0.9,
                  initialPage: 0,
                  padEnds: false,
                ),
                items: pollList.map((poll) {
                  return Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Card(
                      color: Colors.white,
                      elevation: 6,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              poll['question'],
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            const SizedBox(height: 12),
                            ...poll['options'].map<Widget>((option) {
                              double percent = option['percentage'] ?? 0.0;
                              bool selected = option['isSelected'] ?? false;

                              return GestureDetector(
                                onTap: () async {
                                  if (!selected) {
                                    await voteOnPoll(
                                      pollId: poll['pollId'],
                                      selectedOption: option['text'],
                                      userId: FirebaseAuth.instance.currentUser!.uid,
                                    );
                                  }
                                },
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 10),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade300,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Stack(
                                    children: [
                                      FractionallySizedBox(
                                        widthFactor: percent / 100,
                                        child: Container(
                                          height: 40,
                                          decoration: BoxDecoration(
                                            color: selected ? Colors.black : Colors.grey.shade600,
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                        ),
                                      ),
                                      Container(
                                        height: 40,
                                        padding: const EdgeInsets.symmetric(horizontal: 16),
                                        alignment: Alignment.centerLeft,
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              option['text'],
                                              style: TextStyle(
                                                color: selected ? Colors.white : Colors.black,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                            Text(
                                              "${percent.toInt()}%",
                                              style: TextStyle(
                                                color: selected ? Colors.white : Colors.black,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            )
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                            const SizedBox(height: 6),
                            Text(
                              poll['totalVotes'],
                              style: const TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              SizedBox(
                height: 20,
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Upcoming Events",
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 18),
                  isLoadingEvents
                      ? CircularProgressIndicator()
                      : events.isEmpty
                      ? Text("No events available")
                      : CarouselSlider(
                    options: CarouselOptions(
                      height: 220,
                      enlargeCenterPage: false,
                      enableInfiniteScroll: false,
                      autoPlay: true,
                      viewportFraction: 0.2,
                      padEnds: false,
                    ),
                    items: events.map((event) {
                      return FutureBuilder<QuerySnapshot>(
                        future: FirebaseFirestore.instance
                            .collection('groupsEvents')
                            .where('groupId', isEqualTo: widget.groupId)
                            .where('eventName', isEqualTo: event['eventName'])
                            .limit(1)
                            .get(),
                        builder: (context, snapshot) {
                          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                            return const CircularProgressIndicator();
                          }

                          final eventDoc = snapshot.data!.docs.first;
                          final eventDocId = eventDoc.id;

                          return FutureBuilder<DocumentSnapshot>(
                            future: FirebaseFirestore.instance
                                .collection('groupsEvents')
                                .doc(eventDocId)
                                .collection('joinedUsers')
                                .doc(FirebaseAuth.instance.currentUser!.uid)
                                .get(),
                            builder: (context, userSnapshot) {
                              final alreadyJoined =
                                  userSnapshot.hasData && userSnapshot.data!.exists;

                              return SizedBox(
                                width: 180,
                                child: Card(
                                  color: Colors.white,
                                  elevation: 6,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(12.0),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          event['eventName'] ?? 'No Title',
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${event['date'] ?? ''}, \n${event['startTime'] ?? ''} - ${event['endTime'] ?? ''}',
                                          style: const TextStyle(fontSize: 14),
                                        ),
                                        Text(
                                          event['venue'] ?? '',
                                          style: const TextStyle(fontSize: 14),
                                        ),
                                        Text(
                                          '₹${(event['price'] ?? 0.0).toString()}',
                                          style: const TextStyle(fontWeight: FontWeight.w500),
                                        ),
                                        const SizedBox(height: 4),
                                        StreamBuilder<QuerySnapshot>(
                                          stream: FirebaseFirestore.instance
                                              .collection('groupsEvents')
                                              .where('groupId', isEqualTo: widget.groupId)
                                              .where('eventName', isEqualTo: event['eventName'])
                                              .limit(1)
                                              .snapshots()
                                              .asyncMap((query) async {
                                            if (query.docs.isNotEmpty) {
                                              final eventDocId = query.docs.first.id;
                                              return await FirebaseFirestore.instance
                                                  .collection('groupsEvents')
                                                  .doc(eventDocId)
                                                  .collection('joinedUsers')
                                                  .get();
                                            }
                                            return Future.value(null);
                                          }),
                                          builder: (context, snapshot) {
                                            if (!snapshot.hasData || snapshot.data == null) {
                                              return const SizedBox();
                                            }
                                            final total = snapshot.data!.docs.length;
                                            return Text('Joined: $total');
                                          },
                                        ),
                                        const SizedBox(height: 6,),
                                        ElevatedButton(
                                          onPressed: alreadyJoined
                                              ? null
                                              : () => _joinEvent(event, eventDocId),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                            alreadyJoined ? Colors.grey : Colors.black,
                                            foregroundColor: Colors.white,
                                            minimumSize: const Size.fromHeight(35),
                                          ),
                                          child: Text(alreadyJoined ? 'Joined' : 'RSVP'),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      );
                    }).toList(),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        // Navigate to event list
                      },
                      child: Text('View All Events'),
                    ),
                  ),
                ],
              ),
        
              SizedBox(
                height: 20,
              ),
              Text(
                "Group Members",
                style: TextStyle(
                    color: Colors.black,
                    fontSize: 18,
                    fontWeight: FontWeight.bold),
              ),
              Text("Maya"),
              Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                      onPressed: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => ViewAllMemberScreens(
                                    groupId: widget.groupId,
                                    groupName: widget.groupName,
                                    groupImage: widget.groupImage)));
                      },
                      child: Text('See All Members')))
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
          onPressed: (){
            Navigator.push(context, MaterialPageRoute(builder: (context) => GroupEventsScreen(groupId: widget.groupId)));
          },
        child: Container(
          height: 50,
          width: 50,
          decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(5)
          ),
          child: Center(child: Icon(Icons.add,color: Colors.white,),),
        ),
      )
    );
  }
}
