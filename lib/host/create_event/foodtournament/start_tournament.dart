import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../shared/custom_appbar.dart';
import '../../../shared/custom_button.dart';

class StartTournament extends StatelessWidget {
  const StartTournament({super.key, required this.eventID});

  final String eventID;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: customAppBar(context, "", []),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/food3.jpg',
            fit: BoxFit.cover,
          ),
          Positioned(
            child: Container(
              color: const Color.fromARGB(196, 0, 0, 0),
            ),
          ),
          Center(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: EdgeInsets.zero,
                        width: 150,
                        height: 150,
                        child: Image.asset("assets/getfit2.png"),
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    SizedBox(
                      width: 100,
                      height: 100,
                      child: SvgPicture.asset(
                        "assets/svgs/chef.svg",
                        // ignore: deprecated_member_use
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 50),
                      child: CustomButton(
                        onPressed: () {
                          // Navigator.push(context,
                          //     MaterialPageRoute(builder: (context) {
                          //   return TournamentSettings(
                          //     eventID: eventID,
                          //   );
                          // }));
                        },
                        size: const Size(320, 50),
                        text: "Start Tournament",
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
