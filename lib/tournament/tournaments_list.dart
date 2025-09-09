import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../asset.dart';
import '../host/class_view_events/class_view_events_view.dart';
import '../host/create_event/foodtournament/Ffoodtornamentscreen.dart';
import '../host/fitnessscreen/Fitnesstournament.dart';
import '../judge/fitness/user/Userfitness.dart';
import '../judge/foodtornament/judgepage/judgescreen.dart';
import '../judge/foodtornament/user/UserFoodTournamentScree.dart';
import '../utils/colors.dart';

class TournamentsListScreen extends StatefulWidget {
  const TournamentsListScreen({super.key});

  @override
  State<TournamentsListScreen> createState() => _TournamentsListScreenState();
}

class _TournamentsListScreenState extends State<TournamentsListScreen> {
  Future<bool> _isUserHost() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      if (doc.exists) {
        final data = doc.data();
        if (data != null && data['role'] == 'host' || data?['role'] == 'Host' || data?['role'] == 'admin') {
          return true;
        }
      }
    }
    return false;
  }

  Future<bool> _isUserJudge() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      if (doc.exists) {
        final data = doc.data();
        if (data != null && data['role'] == 'Judge') {
          return true;
        }
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        foregroundColor: AppColors.primaryColor,
        centerTitle: true,
        title: const Text(
          "Tournaments",
        ),
      ),
      body: SingleChildScrollView(
        child: Center(
          child: SizedBox(
            height: MediaQuery.of(context).size.height,
            width: MediaQuery.of(context).size.width * 0.95,
            child: ListView(
              children: [
                GestureDetector(
                  onTap: () async {
                    if (await _isUserHost()) {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => EventsListScreen()));
                    } else {
                      if (await _isUserHost()) {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => EventsListScreen()));
                      } else {
                        Navigator.push(
                            context,
                            // MaterialPageRoute(
                            //     builder: (context) =>
                            //         UserFoodTournamentScreen()));

                            MaterialPageRoute(
                                builder: (context) => ClassViewEventHost(
                                  isUser: false,
                                )));
                      }
                    }
                  },
                  child: Container(
                    height: 200,
                    width: MediaQuery.of(context).size.width * 0.9,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      image: const DecorationImage(
                        image: AssetImage(AssetConstants.sport),
                        fit: BoxFit.cover,
                      ),
                    ),
                    child: Stack(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            color: Colors.black.withOpacity(0.5),
                          ),
                        ),
                        const Center(
                          child: Icon(
                            Icons.sports_basketball,
                            color: Colors.white,
                            size: 50,
                          ),
                        ),
                        const Positioned(
                          bottom: 25,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: Text(
                              'Sport Tournament',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(
                  height: 20,
                ),
                GestureDetector(
                  onTap: () async {
                    if (await _isUserHost()) {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => EventsListScreen()));
                    } else if(await _isUserJudge()){
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => JudgeHomePage()));
                    } else {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                  UserFoodTournamentScreen()));
                    }
                  },
                  child: Container(
                    height: 200,
                    width: MediaQuery.of(context).size.width * 0.9,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      image: const DecorationImage(
                        image: AssetImage('assets/food.jpg'),
                        fit: BoxFit.cover,
                      ),
                    ),
                    child: Stack(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            color: Colors.black.withOpacity(0.5),
                          ),
                        ),
                        const Center(
                          child: Icon(
                            Icons.food_bank_outlined,
                            color: Colors.white,
                            size: 50,
                          ),
                        ),
                        const Positioned(
                          bottom: 25,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: Text(
                              'Food Tournament',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(
                  height: 20,
                ),
                GestureDetector(
                  onTap: () async {
                    if (await _isUserHost()) {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const FitnessEventList(
                                isUser: true,
                              )));
                    } else {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => Userfitnesslist(
                                isUser: false,
                              )));
                    }
                  },
                  child: Container(
                    height: 200,
                    width: MediaQuery.of(context).size.width * 0.9,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      image: const DecorationImage(
                        image: AssetImage(AssetConstants.fitnesimage),
                        fit: BoxFit.cover,
                      ),
                    ),
                    child: Stack(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            color: Colors.black.withOpacity(0.5),
                          ),
                        ),
                        const Center(
                          child: Icon(
                            Icons.food_bank_outlined,
                            color: Colors.white,
                            size: 50,
                          ),
                        ),
                        const Positioned(
                          bottom: 25,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: Text(
                              'Fitness Tournament',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
