import 'package:fast_contacts/fast_contacts.dart';
import 'package:flutter/material.dart';
import 'package:gitfit_admin/host/create_event/foodtournament/start_tournament.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../shared/custom_appbar.dart';
import '../../../shared/custom_button.dart';

class ReadyTournament extends StatelessWidget {
  ReadyTournament({super.key, required this.eventID});

  final String eventID;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      extendBody: true,
      appBar: customAppBar(context, "", []),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/food2.jpg',
            fit: BoxFit.cover,
          ),
          Positioned(
            child: Container(
              color: const Color.fromARGB(196, 0, 0, 0),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + kToolbarHeight),
            child: Center(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.zero,
                    width: 200,
                    height: 200,
                    child: Image.asset("assets/getfit2.png"),
                  ),
                  const Text(
                    'Get ready for your food fight!',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const Center(
                    child: Padding(
                      padding:
                          EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                      child: Text(
                        "Do you have the featured ingredient? Are the chefs stations ready? Judges ready? Ingredients pre-washed?",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  CustomButton(
                    onPressed: () {
                      //invites contact
                      getContactFriends();
                    },
                    size: const Size(320, 50),
                    textColor: Colors.green,
                    backgroundColor: Colors.white,
                    text: 'Invite and schedule for later',
                  ),
                  const SizedBox(height: 10),
                  CustomButton(
                    onPressed: () {
                      Navigator.push(context,
                          MaterialPageRoute(builder: (context) {
                        return StartTournament(
                          eventID: eventID,
                        );
                      }));
                    },
                    size: const Size(320, 50),
                    text: "Yes! Let's do this now!",
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Contact> _contaxts = [];
  Future<void> getContactFriends() async {
    PermissionStatus permissionStatus = await Permission.contacts.request();
    if (permissionStatus.isGranted) {
      print("Permiasaion Granted");
      final contacts = await FastContacts.getAllContacts();
      _contaxts = contacts.toList();
    } else {
      print("Permission Denied");
    }
  }
}
//what to do 

//running the project on simulator
//This system is very sloww. should be better
//lets discuss 
//Today just want make the build better for the cooking competition
// We want it  the competition to be synced. Dynamic
//W e donot have checks in the password fields 
//Jcck 
//Do we have otiopnal date and time ? 
//Jack now tell me how you want to make it more dyamic  . Recipe Real Data. Everything is static. Its not func
//OKay so we need to brings the Recipies from the Api?  are pre-defiend recipies. We will have 5 -10 predefined and 
//we will have recipe users create or customize

//OKK
