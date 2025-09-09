import 'dart:io';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'Add_New_Group_Screen.dart';
import 'View_Group_Details_Screen.dart';

class GroupHomeScreen extends StatefulWidget {
  const GroupHomeScreen({super.key});

  @override
  State<GroupHomeScreen> createState() => _GroupHomeScreenState();
}

class _GroupHomeScreenState extends State<GroupHomeScreen> {
  List<Map<String, dynamic>> schoolGroups = [];
  List<Map<String, dynamic>> interestGroups = [];
  List<Map<String, dynamic>> companyGroups = [];
  List<Map<String, dynamic>> myGroups = [];
  Set<String> joinedGroupIds = {};

  @override
  void initState() {
    super.initState();
    fetchGroups();
  }

  Future<void> fetchGroups() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final joinedSnapshot = await FirebaseFirestore.instance
        .collectionGroup('joinedUsers')
        .where('userId', isEqualTo: user.uid)
        .get();

    final userJoinedGroupIds =
        joinedSnapshot.docs.map((doc) => doc['groupId'] as String).toSet();
    joinedGroupIds = userJoinedGroupIds;

    final snapshot =
        await FirebaseFirestore.instance.collection('groups').get();
    final allGroups = snapshot.docs.map((doc) {
      final data = doc.data();
      return {
        ...data,
        'id': doc.id,
      };
    }).toList();

    setState(() {
      myGroups = allGroups
          .where((group) => userJoinedGroupIds.contains(group['id']))
          .toList();
      schoolGroups =
          allGroups.where((group) => group['category'] == 'School').toList();
      interestGroups =
          allGroups.where((group) => group['category'] == 'Interest').toList();
      companyGroups =
          allGroups.where((group) => group['category'] == 'Company').toList();
    });
  }

  Future<void> joinGroup(Map<String, dynamic> group) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final groupId = group['id'];
      final userId = user.uid;
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(userId).get();
      final userName = userDoc.data()?['firstName'] + ' ' + userDoc.data()?['lastName'] ?? 'Unknown';

      try {
        await FirebaseFirestore.instance
            .collection('groups')
            .doc(groupId)
            .collection('joinedUsers')
            .doc(userId)
            .set({
          'userName': userName,
          'email': user.email,
          'joinedAt': Timestamp.now(),
          'userId': userId,
          'groupId': groupId,
        });

        await fetchGroups();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('You joined the group!')),
        );
      } catch (e) {
        print("Error joining group: $e");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to join group')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('WELLNESS HUB'),
        backgroundColor: Colors.white,
        centerTitle: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(top: 8.0, right: 8.0),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: Colors.grey),
              ),
              child: Center(
                child: IconButton(
                  icon: Icon(
                    Icons.add,
                    size: 30,
                  ),
                  onPressed: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => AddNewGroupScreen()));
                  },
                ),
              ),
            ),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: schoolGroups.isEmpty &&
                interestGroups.isEmpty &&
                companyGroups.isEmpty
            ? Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (myGroups.isNotEmpty) ...[
                      Text('MY GROUPS',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 22)),
                      CarouselSlider(
                        options: CarouselOptions(
                            height: 200,
                            viewportFraction: 0.5,
                            enlargeCenterPage: false,
                            enableInfiniteScroll: false,
                            autoPlay: true,
                            // initialPage: 0,
                            padEnds: true,
                            disableCenter: true),
                        items: myGroups.map((group) {
                          return GroupCard(
                            group: group,
                            onJoin: null,
                            isJoined: true,
                          );
                        }).toList(),
                      ),
                      SizedBox(height: 16),
                    ],
                    if (schoolGroups.isNotEmpty) ...[
                      Text('SCHOOLS',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 22)),
                      CarouselSlider(
                        options: CarouselOptions(
                            height: 200,
                            viewportFraction: 0.5,
                            enlargeCenterPage: false,
                            enableInfiniteScroll: false,
                            autoPlay: true,
                            // initialPage: 0,
                            padEnds: true,
                            disableCenter: true),
                        items: schoolGroups.map((group) {
                          return GroupCard(
                            group: group,
                            onJoin: () => joinGroup(group),
                            isJoined: joinedGroupIds.contains(group['id']),
                          );
                        }).toList(),
                      ),
                      SizedBox(height: 16),
                    ],
                    if (interestGroups.isNotEmpty) ...[
                      Text('INTERESTS',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 22)),
                      CarouselSlider(
                        options: CarouselOptions(
                            height: 200,
                            viewportFraction: 0.5,
                            enlargeCenterPage: false,
                            enableInfiniteScroll: false,
                            autoPlay: true,
                            // initialPage: 0,
                            padEnds: true,
                            disableCenter: true),
                        items: interestGroups.map((group) {
                          return GroupCard(
                            group: group,
                            onJoin: () => joinGroup(group),
                            isJoined: joinedGroupIds.contains(group['id']),
                          );
                        }).toList(),
                      ),
                      SizedBox(height: 16),
                    ],
                    if (companyGroups.isNotEmpty) ...[
                      Text('COMPANY',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 22)),
                      CarouselSlider(
                        options: CarouselOptions(
                            height: 200,
                            viewportFraction: 0.5,
                            enlargeCenterPage: false,
                            enableInfiniteScroll: false,
                            autoPlay: true,
                            // initialPage: 0,
                            padEnds: true,
                            disableCenter: true),
                        items: companyGroups.map((group) {
                          return GroupCard(
                            group: group,
                            onJoin: () => joinGroup(group),
                            isJoined: joinedGroupIds.contains(group['id']),
                          );
                        }).toList(),
                      ),
                      SizedBox(height: 16),
                    ],
                    // if (schoolGroups.isNotEmpty) ...[
                    //   Text('SCHOOLS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
                    //   ...schoolGroups.map((group) => GroupCard(
                    //     group: group,
                    //     onJoin: () => joinGroup(group),
                    //     isJoined: joinedGroupIds.contains(group['id']),
                    //   )),
                    //   SizedBox(height: 16),
                    // ],
                    // if (interestGroups.isNotEmpty) ...[
                    //   Text('INTERESTS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
                    //   ...interestGroups.map((group) => GroupCard(
                    //     group: group,
                    //     onJoin: () => joinGroup(group),
                    //     isJoined: joinedGroupIds.contains(group['id']),
                    //   )),
                    //   SizedBox(height: 16),
                    // ],
                    // if (companyGroups.isNotEmpty) ...[
                    //   Text('COMPANY', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
                    //   ...companyGroups.map((group) => GroupCard(
                    //     group: group,
                    //     onJoin: () => joinGroup(group),
                    //     isJoined: joinedGroupIds.contains(group['id']),
                    //   )),
                    //   SizedBox(height: 16),
                    // ],
                    // Text('LEADERBOARD', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
                    // Row(
                    //   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    //   children: [
                    //     Column(
                    //       children: [
                    //         Text('10 POLLS COMPLETED', style: TextStyle(fontWeight: FontWeight.bold)),
                    //       ],
                    //     ),
                    //     Column(
                    //       children: [
                    //         Text('6 EVENTS ATTENDED', style: TextStyle(fontWeight: FontWeight.bold)),
                    //       ],
                    //     ),
                    //   ],
                    // )
                  ],
                ),
              ),
      ),
    );
  }
}

class GroupCard extends StatelessWidget {
  final Map<String, dynamic> group;
  final VoidCallback? onJoin;
  final bool isJoined;

  const GroupCard({
    required this.group,
    this.onJoin,
    required this.isJoined,
  });

  @override
  Widget build(BuildContext context) {
    String imageUrl = group['groupImage'] ?? '';
    bool hasImage = imageUrl.isNotEmpty;

    return GestureDetector(
      onTap: () {
        if (isJoined) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ViewGroupDetailsScreen(
                groupId: group['id'],
                groupName: group['groupName'],
                groupImage: group['groupImage'],
              ),
            ),
          );
        }
      },
      child: Container(
        height: 150,
        width: 200,
        margin: EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          image: hasImage
              ? DecorationImage(
                  image: NetworkImage(imageUrl),
                  fit: BoxFit.contain,
                  onError: (error, stackTrace) {},
                )
              : null,
          color: hasImage ? null : Colors.grey[300],
        ),
        child: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: LinearGradient(
                  colors: [Colors.black.withOpacity(0.6), Colors.transparent],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    group['groupName'] ?? '',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    group['description'] ?? '',
                    style: TextStyle(color: Colors.white70),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  if (onJoin != null)
                    ElevatedButton(
                      onPressed: isJoined
                          ? () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ViewGroupDetailsScreen(
                                    groupId: group['id'],
                                    groupName: group['groupName'],
                                    groupImage: group['groupImage'],
                                  ),
                                ),
                              );
                            }
                          : onJoin,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                      ),
                      child: Text(isJoined ? 'Enter' : 'Join'),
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

/*class GroupCard extends StatelessWidget {
  final Map<String, dynamic> group;
  final VoidCallback? onJoin;
  final bool isJoined;

  const GroupCard({required this.group, required this.onJoin, required this.isJoined});

  @override
  Widget build(BuildContext context) {
    Widget imageWidget;

    if (group['groupImage'] == null || group['groupImage'] == "") {
      imageWidget = Icon(Icons.group);
    } else if (group['groupImage'].toString().startsWith('http')) {
      // It's a web URL
      imageWidget = Image.network(
        group['groupImage'],
        width: 40,
        height: 40,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Icon(Icons.broken_image),
      );
    } else if (group['groupImage'].toString().startsWith('/')) {
      // It's a local file path
      imageWidget = Image.file(
        File(group['groupImage']),
        width: 40,
        height: 40,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Icon(Icons.broken_image),
      );
    } else {
      imageWidget = Icon(Icons.group);
    }

    return GestureDetector(
      onTap: (){
        if(isJoined) {
          Navigator.push(context, MaterialPageRoute(builder: (context) => ViewGroupDetailsScreen(groupId : group['id'], groupName: group['groupName'], groupImage: group['groupImage'],)));
        }
      },
      child: Card(
        child: ListTile(
          leading: imageWidget,
          title: Text(group['groupName'] ?? '',overflow: TextOverflow.ellipsis,),
          subtitle: Text(group['description'] ?? '',overflow: TextOverflow.ellipsis,),
          trailing: InkWell(
            onTap: isJoined ? null : onJoin,
            child: Text( onJoin == null ? "" : isJoined ? 'Already Joined' : 'Join',style: TextStyle(fontSize: 14),),
          ),
        ),
      ),
    );
  }
}*/
