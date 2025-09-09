import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:gitfit_admin/presentation/super_admin/auth/auth_screen.dart';
import 'package:gitfit_admin/profile/total_referrals_screens.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../utils/colors.dart';
import '../book_appointment/coachs_list.dart';
import '../book_appointment/doctors_list.dart';
import '../daily_polls/create_daily_polls.dart';
import '../daily_polls/get_dailt_polls.dart';
import '../groups/Group_Home_Screen.dart';
import '../providers/authprovider.dart';
import 'badge/Userbadge.dart';
import 'create_availability_screen.dart';
import 'healthscore/healthscore.dart';
import 'leadboard/Leadboard.dart';
import 'my_clients_screen.dart';
import 'my_patients_screen.dart';

class Badge extends StatefulWidget {
  final String label;
  final Color backgroundColor;
  final Color textColor;

  const Badge({
    Key? key,
    required this.label,
    this.backgroundColor = Colors.blue,
    this.textColor = Colors.white,
  }) : super(key: key);

  @override
  State<Badge> createState() => _BadgeState();
}

class _BadgeState extends State<Badge> {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: widget.backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        widget.label,
        style: TextStyle(
          color: widget.textColor,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String? firstName;
  String? lastName;
  String? email;
  String? employestatus;
  String? role;
  bool isLoading = true;
  String referralCode = '';
  String photoUrl = '';

  String? totalCoins;

  Map<String, int> categoryCoins = {}; // Stores category-wise coin totals

  Map<String, dynamic> userResponses = {}; // Stores the full response data
  final FirebaseAnalytics analytics = FirebaseAnalytics.instance;

  @override
  void initState() {
    super.initState();
    fetchData();
  }

// the screens -> provider  -> repository

  Future<void> fetchData() async {
    try {
      String auth = FirebaseAuth.instance.currentUser!.uid;

      // Fetch user details
      DocumentSnapshot snapshot =
          await _firestore.collection("users").doc(auth).get();

      // Safely get fields with null checks and default values
      firstName = snapshot.get("firstName")?.toString() ?? '';
      lastName = snapshot.get("lastName")?.toString() ?? '';
      email = snapshot.get("email")?.toString() ?? '';
      employestatus = snapshot.get("employmentStatus")?.toString() ??
          'Not specified'; // Default value
      role = snapshot.get("role")?.toString() ?? '';
      photoUrl = snapshot.data().toString().contains('photoUrl')
          ? snapshot.get("photoUrl").toString()
          : '';

      referralCode = snapshot.get('referralCode')?.toString() ?? "";
      // Fetch questionnaire responses
      DocumentSnapshot responseSnapshot =
          await _firestore.collection("userResponses").doc(auth).get();

      if (responseSnapshot.exists) {
        Map<String, dynamic> data =
            responseSnapshot.data() as Map<String, dynamic>;

        totalCoins = data["totalCoins"]?.toString() ?? '0';

        data.forEach((key, value) {
          if (value is List) {
            int sumCoins = value.fold<int>(0, (sum, item) {
              var coins = item["coins"];
              return sum + (coins is int ? coins : 0);
            });
            categoryCoins[key] = sumCoins;
          }
        });

        userResponses = data;
      }
    } catch (e) {
      print('Error fetching data: $e');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  String getHealthGrade(int totalCoins) {
    if (totalCoins >= 50) {
      return "A+";
    } else if (totalCoins >= 40) {
      return "A";
    } else if (totalCoins >= 30) {
      return "B";
    } else if (totalCoins >= 20) {
      return "C";
    } else if (totalCoins >= 10) {
      return "D";
    } else {
      return "F";
    }
  }

  void shareReferral(BuildContext context, String referralCode) async {
    String shareLink = 'https://app.getfiteatwell.com/?code=$referralCode';
    Share.share(shareLink);
  }

  Future<void> uploadProfileImage(
      ImageSource source, Function(String) onUploaded) async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: source);

      if (pickedFile == null) return;

      File imageFile = File(pickedFile.path);

      final uid = FirebaseAuth.instance.currentUser!.uid;
      final fileName = 'profile_images/$uid.jpg';

      // Upload to Firebase Storage
      final snapshot =
          await FirebaseStorage.instance.ref(fileName).putFile(imageFile);

      final downloadUrl = await snapshot.ref.getDownloadURL();

      // Update Firestore
      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'photoUrl': downloadUrl,
      });

      // Callback or state update
      onUploaded(downloadUrl);
    } catch (e) {
      print("Image upload failed: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      appBar: AppBar(
        backgroundColor: AppColors.whiteColor,
        title: Text('Profile'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(
                builder: (context) {
                  return DailyPollScreen();
                },
              ));
            },
            icon: Icon(Icons.poll_outlined),
          ),
          IconButton(
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(
                builder: (context) {
                  return CreatePollScreen();
                },
              ));
            },
            icon: Icon(Icons.poll),
          )
        ],
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    // User Avatar and Details in a Row
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () async {
                            // Ask the user to choose camera or gallery
                            showModalBottomSheet(
                              context: context,
                              builder: (context) => SafeArea(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    ListTile(
                                      leading: Icon(Icons.camera_alt),
                                      title: Text('Take Photo'),
                                      onTap: () async {
                                        Navigator.pop(context);
                                        await uploadProfileImage(
                                            ImageSource.camera, (url) {
                                          setState(() {
                                            photoUrl = url;
                                          });
                                        });
                                      },
                                    ),
                                    ListTile(
                                      leading: Icon(Icons.photo_library),
                                      title: Text('Choose from Gallery'),
                                      onTap: () async {
                                        Navigator.pop(context);
                                        await uploadProfileImage(
                                            ImageSource.gallery, (url) {
                                          setState(() {
                                            photoUrl = url;
                                          });
                                        });
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                          child: CircleAvatar(
                            radius: 35,
                            backgroundColor: AppColors.textPrimary,
                            backgroundImage:
                                (photoUrl != null && photoUrl.isNotEmpty)
                                    ? NetworkImage(photoUrl)
                                    : null,
                            child: (photoUrl == null || photoUrl.isEmpty)
                                ? Text(
                                    firstName != null && firstName!.isNotEmpty
                                        ? firstName![0].toUpperCase()
                                        : '?',
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  )
                                : null,
                          ),
                        ),
                        SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "$firstName $lastName",
                                style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textPrimary),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Visibility(
                                visible: referralCode.isNotEmpty,
                                child: Text(
                                  referralCode,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Text('Role: $role',
                                  style: TextStyle(fontSize: 14)),
                              // Text(
                              //   email.toString(),
                              //   style:
                              //       TextStyle(fontSize: 12, color: Colors.grey),
                              // ),
                            ],
                          ),
                        ),
                        // SizedBox(width: 20),
                        Visibility(
                          visible: referralCode.isNotEmpty,
                          child: CircleAvatar(
                            radius: 20,
                            child: GestureDetector(
                                onTap: () {
                                  shareReferral(context, referralCode);
                                },
                                child: Icon(Icons.share, size: 20)),
                          ),
                        )
                      ],
                    ),

                    Divider(height: 20),

                    // Settings Card
                    // Card(
                    //   elevation: 4,
                    //   shape: RoundedRectangleBorder(
                    //     borderRadius: BorderRadius.circular(10),
                    //   ),
                    //   child: ListTile(
                    //     leading:
                    //         Icon(Icons.settings, color: AppColors.textPrimary),
                    //     title: Text('Settings'),
                    //     subtitle: Text('Manage your account settings'),
                    //     trailing: Icon(Icons.arrow_forward_ios),
                    //     onTap: () {
                    //       // Navigate to settings screen
                    //     },
                    //   ),
                    // ),
                    //

                    // Badge Section
                    ProfileItem(
                      caption: 'Health score',
                      leading: Icons.health_and_safety,
                      trailing: Icons.arrow_forward_ios,
                      onTap: () {
                        analytics
                            .logEvent(
                                name: "He"
                                    "lth score")
                            .then((_) {
                          debugPrint('Event successfully logged');
                        }).catchError((error) {
                          debugPrint('Error logging event: $error');
                        });
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => Healthscore()));
                        // Navigate to badges screen
                      },
                    ),
                    Visibility(
                      visible: role == "Practitioner",
                      child: ProfileItem(
                        leading: Icons.health_and_safety,
                        caption: 'Create Schedule',
                        trailing: Icons.arrow_forward_ios,
                        onTap: () {
                          analytics.logEvent(name: "Create Schedule").then((_) {
                            debugPrint('Event successfully logged');
                          }).catchError((error) {
                            debugPrint('Error logging event: $error');
                          });
                          // Navigator.push(context,
                          //     MaterialPageRoute(builder: (context) {
                          //   return ScheduleAppointments();
                          // }));
                          // Navigate to badges screen
                        },
                      ),
                    ),
                    Visibility(
                      visible:
                      role == "User" || role == "admin" || role == 'user',
                      child: ProfileItem(
                        leading: Icons.book_outlined,
                        caption: 'Book Appointment',
                        trailing: Icons.arrow_forward_ios,
                        onTap: () {
                          analytics
                              .logEvent(name: "Book Appointment")
                              .then((_) {
                            debugPrint('Event successfully logged');
                          }).catchError((error) {
                            debugPrint('Error logging event: $error');
                          });
                          Navigator.push(context,
                              MaterialPageRoute(builder: (context) {
                                return DoctorsList(
                                  firstname: firstName!,
                                  lastName: lastName!,
                                );
                              }));
                          // Navigate to badges screen
                        },
                      ),
                    ),
                    Visibility(
                      visible: role == "Coach",
                      child: ProfileItem(
                        leading: Icons.health_and_safety,
                        caption: 'Create My Schudule',
                        trailing: Icons.arrow_forward_ios,
                        onTap: () {
                          analytics
                              .logEvent(name: "Create Coach Schedule")
                              .then((_) {
                            debugPrint('Event successfully logged');
                          }).catchError((error) {
                            debugPrint('Error logging event: $error');
                          });
                          // Navigator.push(context,
                          //     MaterialPageRoute(builder: (context) {
                          //   return ScheduleCoachAppointments();
                          // }));
                          // Navigate to badges screen
                        },
                      ),
                    ),
                    Visibility(
                      // visible: role == "Coach",
                      visible:
                          role == "User" || role == "admin" || role == 'user',
                      child: ProfileItem(
                        leading: Icons.bookmark_add,
                        caption: 'Appoint Coach',
                        trailing: Icons.arrow_forward_ios,
                        onTap: () {
                          analytics.logEvent(name: "Appoint Coach").then((_) {
                            debugPrint('Event successfully logged');
                          }).catchError((error) {
                            debugPrint('Error logging event: $error');
                          });
                          Navigator.push(context,
                              MaterialPageRoute(builder: (context) {
                            return CoachList();
                          }));
                          // Navigate to badges screen
                        },
                      ),
                    ),
                    ProfileItem(
                      leading: Icons.badge,
                      caption: 'Badges',
                      trailing: Icons.arrow_forward_ios,
                      onTap: () {
                        analytics.logEvent(name: "Badges").then((_) {
                          debugPrint('Event successfully logged');
                        }).catchError((error) {
                          debugPrint('Error logging event: $error');
                        });
                        Navigator.push(context,
                            MaterialPageRoute(builder: (context) {
                          return BadgeScreen();
                        }));
                        // Navigate to badges screen
                      },
                    ),
                    ProfileItem(
                      leading: Icons.leaderboard,
                      caption: 'Leaderboard',
                      trailing: Icons.arrow_forward_ios,
                      onTap: () {
                        analytics.logEvent(name: "Leaderboard").then((_) {
                          debugPrint('Event successfully logged');
                        }).catchError((error) {
                          debugPrint('Error logging event: $error');
                        });
                        Navigator.push(context,
                            MaterialPageRoute(builder: (context) {
                          return LeaderboardScreen();
                        }));
                        // Navigate to badges screen
                      },
                    ),
                    ProfileItem(
                      leading: Icons.group,
                      caption: 'Groups',
                      trailing: Icons.arrow_forward_ios,
                      onTap: () {
                        analytics.logEvent(name: "Groups").then((_) {
                          debugPrint('Event successfully logged');
                        }).catchError((error) {
                          debugPrint('Error logging event: $error');
                        });
                        Navigator.push(context,
                            MaterialPageRoute(builder: (context) {
                          return GroupHomeScreen();
                        }));
                        // Navigate to badges screen
                      },
                    ),
                    ProfileItem(
                      leading: Icons.event_available,
                      caption: 'Set Availability',
                      trailing: Icons.arrow_forward_ios,
                      onTap: () {
                        Navigator.push(context,
                            MaterialPageRoute(builder: (context) {
                          return CreateAvailabilityScreen();
                        }));
                        // Navigate to badges screen
                      },
                    ),
                    Visibility(
                      visible: role == 'Coach',
                      child: ProfileItem(
                        leading: Icons.perm_contact_cal_sharp,
                        caption: 'My Clients',
                        trailing: Icons.arrow_forward_ios,
                        onTap: () {
                          Navigator.push(context,
                              MaterialPageRoute(builder: (context) {
                            return MyClientsScreen(referralCode: referralCode);
                          }));
                          // Navigate to badges screen
                        },
                      ),
                    ),
                    Visibility(
                      visible: role == 'Practitioner',
                      child: ProfileItem(
                        leading: Icons.perm_contact_cal_sharp,
                        caption: 'My Patients',
                        trailing: Icons.arrow_forward_ios,
                        onTap: () {
                          Navigator.push(context,
                              MaterialPageRoute(builder: (context) {
                            return MyPatientsScreen();
                          }));
                          // Navigate to badges screen
                        },
                      ),
                    ),
                    Visibility(
                      visible: referralCode.isNotEmpty,
                      child: ProfileItem(
                        leading: Icons.card_giftcard,
                        caption: 'Total Referrals',
                        trailing: Icons.arrow_forward_ios,
                        onTap: () {
                          Navigator.push(context,
                              MaterialPageRoute(builder: (context) {
                                return TotalReferralsScreens();
                              }));
                          // Navigate to badges screen
                        },
                      ),
                    ),
                    // Container(
                    //   padding: EdgeInsets.all(16.0),
                    //   decoration: BoxDecoration(
                    //     color: AppColors.containerBg.withOpacity(.2),
                    //     border: Border.all(color: AppColors.containerBg),
                    //     borderRadius: BorderRadius.circular(10),
                    //   ),
                    //   child: Row(
                    //     children: [
                    //       Column(
                    //         crossAxisAlignment: CrossAxisAlignment.start,
                    //         children: [
                    //           Text(
                    //             'Profession',
                    //             style: TextStyle(
                    //               color: AppColors.textPrimary,
                    //               fontSize: 12,
                    //             ),
                    //           ),
                    //           SizedBox(
                    //             height: 10,
                    //           ),
                    //           Text(
                    //             "${employestatus}",
                    //             style: TextStyle(
                    //                 fontSize: 20,
                    //                 fontWeight: FontWeight.w500,
                    //                 color: AppColors.textPrimary),
                    //           ),
                    //         ],
                    //       ),
                    //     ],
                    //   ),
                    // ),

                    // Logout Button
                    Consumer<FireAuthProvider>(builder: (context, auth, child) {
                      return ProfileItem(
                          caption: 'Log out',
                          leading: Icons.logout,
                          trailing: Icons.arrow_forward_ios,
                          onTap: () {
                            auth.logout().then((result) {
                              if (result) {
                                Navigator.pushAndRemoveUntil(context,
                                    MaterialPageRoute(builder: (context) {
                                  return SuperAdminAuthScreen();
                                }), (route) {
                                  return false;
                                });
                              }
                            });
                          });
                    }),
                    // SizedBox(
                    //   width: double.infinity,
                    //   height: 40,
                    //   child: Consumer<FireAuthProvider>(
                    //     builder: (context, auth, child) {
                    //       return ElevatedButton.icon(
                    //         onPressed: () {
                    //           auth.logout().then((result) {
                    //             if (result) {
                    //               Navigator.pushAndRemoveUntil(context,
                    //                   MaterialPageRoute(builder: (context) {
                    //                 return Login();
                    //               }), (route) {
                    //                 return false;
                    //               });
                    //             }
                    //           });
                    //         },
                    //         icon: Icon(
                    //           Icons.logout,
                    //           color: Colors.white,
                    //           size: 16,
                    //         ),
                    //         label: Text('Logout'),
                    //         style: ElevatedButton.styleFrom(
                    //           shape: RoundedRectangleBorder(
                    //               borderRadius: BorderRadius.circular(8)),
                    //           backgroundColor: AppColors.textPrimary,
                    //           foregroundColor: Colors.white,
                    //           textStyle:
                    //               TextStyle(fontSize: 14, color: Colors.white),
                    //         ),
                    //       );
                    //     },
                    //   ),
                    // ),
                  ],
                ),
              ),
            ),
    );
  }
}

class ProfileItem extends StatelessWidget {
  final String caption;
  final VoidCallback onTap;
  final IconData leading;
  final IconData trailing;
  const ProfileItem(
      {required this.caption,
      required this.leading,
      required this.trailing,
      required this.onTap,
      super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      child: ListTile(
          leading: Icon(leading, size: 22, color: Colors.black87),
          title: Text(
            caption,
            style: TextStyle(
              color: Colors.black87,
              fontSize: 14,
              // fontWeight: FontWeight.bold,
            ),
          ),
          trailing: Icon(trailing, size: 14),
          onTap: onTap),
    );
  }
}
