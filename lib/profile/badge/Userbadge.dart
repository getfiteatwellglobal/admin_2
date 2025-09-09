// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:recipe/providers/class_provider.dart';
// import 'package:recipe/models/classmodel.dart';

// class Badge {
//   final String title;
//   final String classname; // This can be used if necessary
//   final String status; // e.g., "Done", "In Progress"
//   final double completion;

//   Badge(
//     this.classname, {
//     required this.title,
//     required this.status,
//     required this.completion,
//   });
// }

// class BadgeScreen extends StatefulWidget {
//   @override
//   State<BadgeScreen> createState() => _BadgeScreenState();
// }

// class _BadgeScreenState extends State<BadgeScreen> {
//   final List<String> userBadgeList = [
//     'Food',
//     'Fitness',
//     'Meditation',
//     'Sport',
//   ];

//   List<Badge> badges = [];
//   bool _isLoading = true;

//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _fetchBadges();
//     });
//   }

//   void _fetchBadges() async {
//     final classProvider = Provider.of<ClassProvider>(context, listen: false);

//     List<ClassModel> allClasses =
//         []; // List to aggregate classes from all categories

//     // Loop through each category in userBadgeList and fetch classes
//     for (String category in userBadgeList) {
//       print('Fetching classes for category: $category'); // Debug statement
//       await classProvider
//           .fetchClasses(category); // Fetch classes for the current category

//       // Add fetched classes to the allClasses list
//       allClasses.addAll(classProvider.classes);
//     }

//     // Now that we have fetched all classes, filter them for badges
//     setState(() {
//       badges = allClasses
//           .where((classModel) => classModel.classStatus == 'finished')
//           .map((classModel) => Badge(
//                 classModel.category,
//                 title: classModel.className,
//                 status: classModel.level,
//                 completion: 100, // Set to 100 for finished classes
//               ))
//           .toList();
//       _isLoading = false;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     print(badges);
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Badges'),
//         backgroundColor: Colors.blue,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: _isLoading
//             ? Center(child: CircularProgressIndicator())
//             : ListView.builder(
//                 itemCount: badges.length,
//                 itemBuilder: (context, index) {
//                   final badge = badges[index];
//                   return BadgeCard(badge: badge);
//                 },
//               ),
//       ),
//     );
//   }
// }

// class BadgeCard extends StatelessWidget {
//   final Badge badge;

//   const BadgeCard({Key? key, required this.badge}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(10),
//       ),
//       elevation: 4,
//       margin: EdgeInsets.symmetric(vertical: 10),
//       child: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Row(
//           children: [
//             Icon(
//                 badge.status == 'Beginner'
//                     ? Icons.star
//                     : badge.status == 'Intermediate'
//                         ? Icons.star_half
//                         : Icons.emoji_events,
//                 size: 40,
//                 color: Colors.blue),
//             SizedBox(width: 16),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     badge.title,
//                     style: TextStyle(
//                       fontSize: 20,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                   SizedBox(height: 4),
//                   Text(
//                     badge.status,
//                     style: TextStyle(
//                       fontSize: 16,
//                       color: Colors.grey,
//                     ),
//                   ),
//                   SizedBox(height: 4),
//                   LinearProgressIndicator(
//                     value: badge.completion / 100,
//                     backgroundColor: Colors.grey[300],
//                     color: Colors.blue,
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:flutter/material.dart';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class BadgeScreen extends StatefulWidget {
  const BadgeScreen({super.key});

  @override
  _BadgeScreenState createState() => _BadgeScreenState();
}

class _BadgeScreenState extends State<BadgeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _streak = 0;
  int referralCount = 0;
  Set<int> _lockedStreakBadges = {7, 14, 40};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _fetchData();
  }

  Future<void> _fetchData() async {
    try {
      final userId = FirebaseAuth.instance.currentUser!.uid;

      final rewardDoc = await FirebaseFirestore.instance
          .collection('rewards')
          .doc(userId)
          .get();

      if (rewardDoc.exists && rewardDoc.data()!.containsKey('streak')) {
        final streak = rewardDoc['streak'] ?? 0;
        setState(() {
          _streak = streak;
          _lockedStreakBadges = {7, 14, 40};
          if (_streak >= 7) _lockedStreakBadges.remove(7);
          if (_streak >= 14) _lockedStreakBadges.remove(14);
          if (_streak >= 40) _lockedStreakBadges.remove(40);
        });
      }

      final referredSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('referredBy', isEqualTo: userId)
          .get();

      setState(() {
        referralCount = referredSnapshot.docs.length;
        _isLoading = false;
      });
    } catch (e) {
      print('Error fetching data: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Widget _buildBadgeCard({
    required String title,
    required bool isLocked,
  }) {
    return GestureDetector(
      onTap: isLocked
          ? null
          : () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('You unlocked: $title')),
        );
      },
      child: AnimatedContainer(
        duration: Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: EdgeInsets.all(12),
        margin: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        decoration: BoxDecoration(
          color: isLocked ? Colors.grey.shade300 : Colors.green.shade400,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 8,
              offset: Offset(2, 2),
            ),
          ],
        ),
        child: SizedBox(
          width: MediaQuery.of(context).size.width,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isLocked ? Icons.lock : Icons.check_circle,
                color: isLocked ? Colors.grey.shade500 : Colors.white,
                size: 40,
              ),
              SizedBox(height: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isLocked ? Colors.grey.shade600 : Colors.white,
                ),
              ),
              SizedBox(height: 8),
              Text(
                isLocked ? 'Locked' : 'Unlocked',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: isLocked ? Colors.grey.shade500 : Colors.white70,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReferralBadges() {
    final badges = [
      {'min': 0, 'max': 2, 'title': 'Fresh Finder'},
      {'min': 3, 'max': 6, 'title': 'Connector'},
      {'min': 7, 'max': 14, 'title': 'Hub Leader'},
      {'min': 15, 'max': 29, 'title': 'Spark Coach'},
      {'min': 30, 'max': 1000, 'title': 'Power Influencer'},
    ];

    return Column(
      children: [
        Text(
          "Referral Count: $referralCount",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.teal.shade700,
          ),
        ),
        SizedBox(height: 30),
        Text(
          "Referral Badges",
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.teal.shade700,
          ),
        ),
        SizedBox(height: 20),
        ...badges.map((badge) {
          final min = badge['min'] as int;
          final title = badge['title'] as String;
          bool isLocked = referralCount < min;
          return _buildBadgeCard(
            title: title,
            isLocked: isLocked,
          );
        }).toList(),
        _buildBadgeCard(
          title: 'Wellness Partner (Affiliate)',
          isLocked: referralCount < 50, // Optional: mark affiliate badge unlocked manually if needed
        ),
      ],
    );
  }

  Widget _buildStreakBadges() {
    return Column(
      children: [
        Text(
          "Your Streak: $_streak Days",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.teal.shade700,
          ),
        ),
        SizedBox(height: 30),
        Text(
          "Streak Achievements",
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.teal.shade700,
          ),
        ),
        SizedBox(height: 20),
        _buildBadgeCard(title: "7 Day Streak", isLocked: _lockedStreakBadges.contains(7)),
        _buildBadgeCard(title: "14 Day Streak", isLocked: _lockedStreakBadges.contains(14)),
        _buildBadgeCard(title: "40 Day Streak", isLocked: _lockedStreakBadges.contains(40)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: Text("Badges"),
        centerTitle: true,
        backgroundColor: Colors.teal,
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: "Streaks"),
            Tab(text: "Referrals"),
          ],
        ),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : TabBarView(
        controller: _tabController,
        children: [
          SingleChildScrollView(child: _buildStreakBadges()),
          SingleChildScrollView(child: _buildReferralBadges()),
        ],
      ),
    );
  }
}
