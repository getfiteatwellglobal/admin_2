import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';


class OnBoardingPointsScreen extends StatefulWidget {
  String? userName;
  OnBoardingPointsScreen({this.userName});
  @override
  _OnBoardingPointsScreenState createState() => _OnBoardingPointsScreenState();
}

class _OnBoardingPointsScreenState extends State<OnBoardingPointsScreen> {
  int _currentDay = 0;
  int _rewardPoints = 10;
  int _streak = 0;
  Set<int> _collectedDays = {};
  final userId = FirebaseAuth.instance.currentUser!.uid;
  int _startDay = 1;

  @override
  void initState() {
    super.initState();
    _loadRewardData();
    print(userId);
  }

  Future<void> _loadRewardData() async {
    DocumentSnapshot doc = await FirebaseFirestore.instance
        .collection('rewards')
        .doc(userId)
        .get();

    if (doc.exists) {
      Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

      int savedPoints = data['rewardPoints'] ?? 10;
      int streakCounter = data['streak'] ?? 0;
      List<int> collected = List<int>.from(data['collectedDays'] ?? []);
      Timestamp? lastCollectedTime = data['lastCollectedTime'];

      DateTime now = DateTime.now();
      bool missedADay = false;

      // 🔍 Check if a day was missed (only if user had collected before)
      if (lastCollectedTime != null) {
        DateTime lastTime = lastCollectedTime.toDate();
        Duration diff = now.difference(lastTime);

        if (diff.inDays > 1) {
          missedADay = true;
        }
      }

      if (collected.isNotEmpty) {
        // 🔄 Reset if user completed all 7 days
        if (collected.length >= 7 && collected.last % 7 == 0) {
          _startDay = collected.last + 1;
        } else {
          _startDay = ((collected.last) ~/ 7) * 7 + 1;
        }
      }

      if (missedADay) {
        collected.clear();
        savedPoints = 10;
        streakCounter = 0;

        await FirebaseFirestore.instance
            .collection('rewards')
            .doc(userId)
            .update({
          'collectedDays': [],
          'rewardPoints': savedPoints,
          'streak': streakCounter,
          'lastCollectedTime': Timestamp.fromDate(now),
        });

        setState(() {
          _collectedDays = {};
          _currentDay = 1;
          _rewardPoints = savedPoints;
          _streak = streakCounter;
          _startDay = 1;
        });
      } else {
        int lastCollectedDay =
            collected.isEmpty ? 0 : collected.reduce((a, b) => a > b ? a : b);

        bool unlockNextDay = false;

        if (lastCollectedTime == null) {
          // 🆕 First-time user — unlock Day 1
          unlockNextDay = true;
        } else {
          DateTime lastTime = lastCollectedTime.toDate();
          if (now.year != lastTime.year ||
              now.month != lastTime.month ||
              now.day != lastTime.day) {
            unlockNextDay = true;
          }
        }

        await FirebaseFirestore.instance
            .collection('rewards')
            .doc(userId)
            .update({
          'lastCollectedTime': Timestamp.fromDate(now),
        });

        setState(() {
          _collectedDays = collected.toSet();
          int nextDay = unlockNextDay ? lastCollectedDay + 1 : lastCollectedDay;

          // _currentDay = unlockNextDay ? lastCollectedDay + 1 : lastCollectedDay;
          int range = ((nextDay - 1) ~/ 7) * 7 + 1;

          setState(() {
            _collectedDays = collected.toSet();
            _currentDay = nextDay == 0 ? 1 : nextDay;
            _rewardPoints = savedPoints;
            _streak = streakCounter;
            _startDay = range;
          });
        });
      }
    } else {
      await FirebaseFirestore.instance.collection('rewards').doc(userId).set({
        'userName': widget.userName,
        'rewardPoints': 10,
        'collectedDays': [],
        'lastCollectedTime': null,
        'streak': 0,
      });

      setState(() {
        _currentDay = 1;
        _rewardPoints = 10;
        _collectedDays = {};
        _streak = 0;
        _startDay = 1;
      });
    }
  }

  Future<void> _collectReward(int day) async {
    if (_collectedDays.contains(day)) return;

    DateTime now = DateTime.now();

    setState(() {
      _collectedDays.add(day);
      _rewardPoints += 10;
    });
    _streak = _streak + 1;

    // 🔁 Recalculate streak first so it's up-to-date
    // _recalculateStreak();

    // 📝 Save all values including the updated streak
    await FirebaseFirestore.instance.collection('rewards').doc(userId).update({
      'collectedDays': _collectedDays.toList(),
      'rewardPoints': _rewardPoints,
      'lastCollectedTime': Timestamp.fromDate(now),
      'streak': _streak,
    });

    // final provider = Provider.of<WeeklyReportProvider>(context, listen: false);
    // provider.updateMetricAuto('Daily Streak', '$_streak');
    // await provider.saveMetrics(userId);
  }

  Widget _buildDayCard(int day) {
    bool isCollected = _collectedDays.contains(day);
    bool isLocked = day > _currentDay;

    return GestureDetector(
      onTap: isLocked ? null : () => _collectReward(day),
      child: AnimatedContainer(
        duration: Duration(milliseconds: 300),
        padding: EdgeInsets.all(12),
        margin: EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: isCollected
              ? Colors.green
              : (isLocked ? Colors.grey.shade300 : Colors.white),
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 4,
              offset: Offset(2, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isCollected
                  ? Icons.check_circle
                  : (isLocked ? Icons.lock : Icons.card_giftcard),
              color: isCollected
                  ? Colors.white
                  : (isLocked ? Colors.grey : Colors.teal),
              size: 30,
            ),
            SizedBox(height: 6),
            Text(
              "Day $day",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isCollected
                    ? Colors.white
                    : (isLocked ? Colors.grey.shade600 : Colors.black),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDayGrid() {
    List<Widget> rows = [];

    for (int i = 0; i < 7; i += 4) {
      List<Widget> row = [];
      for (int j = 0; j < (i == 0 ? 4 : 3); j++) {
        int day = _startDay + i + j;
        row.add(_buildDayCard(day));
      }
      rows.add(Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: row,
      ));
    }

    return Column(children: rows);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade200,
      appBar: AppBar(
        title: Text("7-Day Reward Challenge"),
        centerTitle: true,
        elevation: 0,
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "Check in for Daily Rewards!",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          Text(
            "Click on Day to turn green and collect your reward",
            style: TextStyle(fontSize: 14),
          ),
          SizedBox(height: 20),
          _buildDayGrid(),
          // Row(
          //   mainAxisAlignment: MainAxisAlignment.center,
          //   children: List.generate(4, (index) => _buildDayCard(index + 1)),
          // ),
          // Row(
          //   mainAxisAlignment: MainAxisAlignment.center,
          //   children: List.generate(3, (index) => _buildDayCard(index + 5)),
          // ),
          SizedBox(height: 30),
          Card(
            elevation: 4,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            color: Colors.grey,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
              child: Column(
                children: [
                  Text(
                    "Your Total Points",
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: Colors.white),
                  ),
                  SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.monetization_on,
                          color: Colors.amber, size: 30),
                      SizedBox(width: 8),
                      Text(
                        "$_rewardPoints",
                        style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
