import 'package:flutter/material.dart';
import 'package:gitfit_admin/host/view_events/view_events_view.dart';
import 'package:gitfit_admin/host/view_events/viewfitnessevent.dart';

import '../asset.dart';
import 'create_event/foodtournament/createfoodtournament.dart';

class TournamentTypeScreen extends StatefulWidget {
  const TournamentTypeScreen({super.key});

  @override
  State<TournamentTypeScreen> createState() => _TournamentTypeScreenState();
}

class _TournamentTypeScreenState extends State<TournamentTypeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        foregroundColor: const Color(0xFF76B927),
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
                  onTap: () {
                    // Navigation logic removed
                    Navigator.of(context).push(MaterialPageRoute(
                      builder: (context) {
                        return const ViewEventHost(isUser: false);
                      },
                    ));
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
                  onTap: () {
                    // Navigation logic removed
                    Navigator.of(context).push(MaterialPageRoute(
                      builder: (context) {
                        return const HostScreen(
                          initialSelection: [],
                        );
                      },
                    ));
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
                  onTap: () {
                    // Navigation logic removed
                    Navigator.of(context).push(MaterialPageRoute(
                      builder: (context) {
                        return const ViewFitnessEventHost(
                          isUser: false,
                        );
                      },
                    ));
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
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
