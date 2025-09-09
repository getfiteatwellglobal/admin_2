import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../questioner/questioner_screen.dart';
import '../../utils/colors.dart';
import '../update_profile/health_challenges_update.dart';
import '../update_profile/lifestyle_update.dart';
import '../update_profile/medical_history_update.dart';
import '../update_profile/personal_info_update.dart';
import '../update_profile/readiness_support_update.dart';

class Healthscore extends StatefulWidget {
  const Healthscore({super.key});

  @override
  State<Healthscore> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<Healthscore> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String? firstName;
  String? lastName;
  String? email;
  String? employestatus;
  bool isLoading = true;

  String? totalCoins;

  Map<String, int> categoryCoins = {}; // Stores category-wise coin totals

  Map<String, dynamic> userResponses = {}; // Stores the full response data

  @override
  void initState() {
    super.initState();
    fetchData();
    // Provider.of<WeeklyReportProvider>(context, listen: false)
    //     .loadMetrics(FirebaseAuth.instance.currentUser!.uid);
  }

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
      // employestatus = snapshot.get("employmentStatus")?.toString() ??
      //     'Not specified'; // Default value

      // Fetch questionnaire responses
      DocumentSnapshot responseSnapshot =
          await _firestore.collection("usercoins").doc(auth).get();

      if (responseSnapshot.exists) {
        Map<String, dynamic> data =
            responseSnapshot.data() as Map<String, dynamic>;

        totalCoins = data["coins"]?.toString() ?? '0';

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

  @override
  Widget build(BuildContext context) {
    // final reportProvider = Provider.of<WeeklyReportProvider>(context);
    // final metrics = reportProvider.metrics;


    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      appBar: AppBar(
        backgroundColor: AppColors.whiteColor,
        title: Text('Health score'),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(16.0),
                            decoration: BoxDecoration(
                              color: AppColors.containerBg.withOpacity(.2),
                              border: Border.all(color: AppColors.containerBg),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Total Coins',
                                      style: TextStyle(
                                        color: AppColors.textPrimary,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      "$totalCoins",
                                      style: TextStyle(
                                        color: AppColors.textPrimary,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                                // Image.asset(
                                //   'assets/coins.jpeg', // Add your profession image asset here

                                //   width: 40,

                                //   height: 40,
                                // ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              Navigator.push(context,
                                  MaterialPageRoute(builder: (context) {
                                return QuestionerScreen();
                              }));
                            },
                            child: Container(
                              padding: const EdgeInsets.all(16.0),
                              decoration: BoxDecoration(
                                color: AppColors.containerBg.withOpacity(.2),
                                border:
                                    Border.all(color: AppColors.containerBg),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Grade',
                                        style: TextStyle(
                                          color: AppColors.textPrimary,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14,
                                        ),
                                      ),
                                      Text(
                                        getHealthGrade(
                                            int.tryParse(totalCoins ?? "0") ??
                                                0),
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  // Image.asset(
                                  //   'assets/coins.jpeg', // Add your profession image asset here

                                  //   width: 40,

                                  //   height: 40,
                                  // ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    // const SizedBox(height: 20),
                    // Text(
                    //   "Your Weekly Health Summary",
                    //   style: TextStyle(
                    //     fontSize: 20,
                    //     fontWeight: FontWeight.bold,
                    //   ),
                    // ),
                    // const SizedBox(height: 15),
                    // Container(
                    //   padding: EdgeInsets.all(16),
                    //   decoration: BoxDecoration(
                    //     border: Border.all(color: Colors.black),
                    //     borderRadius: BorderRadius.circular(10)
                    //   ),
                    //   child: Column(
                    //     crossAxisAlignment: CrossAxisAlignment.start,
                    //     children: [
                    //       Text(
                    //         "HEALTH SCORE",
                    //         style: TextStyle(
                    //           fontSize: 14,
                    //           fontWeight: FontWeight.bold,
                    //           color: Colors.black
                    //         ),
                    //       ),
                    //       SizedBox(height: 8),
                    //       Row(
                    //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    //         children: [
                    //           Text(
                    //             "72",
                    //             style: TextStyle(
                    //               fontSize: 36,
                    //               fontWeight: FontWeight.bold,
                    //               color: Colors.black
                    //             ),
                    //           ),
                    //           Row(
                    //             children: [
                    //               Icon(Icons.arrow_upward, color: Colors.black, size: 20),
                    //               SizedBox(width: 4),
                    //               Text(
                    //                 "5 this week",
                    //                 style: TextStyle(
                    //                   color: Colors.black,
                    //                   fontWeight: FontWeight.bold,
                    //                   fontSize: 16,
                    //                 ),
                    //               ),
                    //             ],
                    //           ),
                    //         ],
                    //       ),
                    //     ],
                    //   ),
                    // ),
                    // SizedBox(height: 20),
                    //
                    // Text(
                    //   "Weekly Progress",
                    //   style: TextStyle(
                    //     fontSize: 18,
                    //     fontWeight: FontWeight.bold,
                    //   ),
                    // ),
                    // SizedBox(height: 12),
                    //
                    // metrics.isEmpty
                    //     ? Center(child: Text('No data found'),)
                    //     : SizedBox(
                    //   child: SingleChildScrollView(
                    //     scrollDirection: Axis.horizontal,
                    //     child: DataTable(
                    //         columnSpacing: 20,
                    //         columns: const [
                    //           DataColumn(label: Text("Category", style: TextStyle(fontWeight: FontWeight.bold))),
                    //           DataColumn(label: Text("This Week", style: TextStyle(fontWeight: FontWeight.bold))),
                    //           DataColumn(label: Text("Change", style: TextStyle(fontWeight: FontWeight.bold))),
                    //           DataColumn(label: Text("Progress", style: TextStyle(fontWeight: FontWeight.bold))),
                    //         ],
                    //         rows: metrics.entries.map((entry){
                    //           final category = entry.key;
                    //           final metric = entry.value;
                    //
                    //           // Extract change icon and text
                    //           String changeIcon = '';
                    //           String changeText = metric.change;
                    //           if (changeText.length >= 2 &&
                    //               RegExp(r'[\u2190-\u21FF\u2600-\u26FF\u2700-\u27BF\u2B50-\u2BFF\u1F300-\u1F6FF\u1F900-\u1F9FF]')
                    //                   .hasMatch(changeText[0])) {
                    //             changeIcon = changeText.substring(0, 2);
                    //             changeText = changeText.substring(2).trim();
                    //           }
                    //
                    //           // Extract progress icon and text
                    //           String progressIcon = '';
                    //           String progressText = metric.progress;
                    //           if (progressText.length >= 2 &&
                    //               RegExp(r'[\u2190-\u21FF\u2600-\u26FF\u2700-\u27BF\u2B50-\u2BFF\u1F300-\u1F6FF\u1F900-\u1F9FF]')
                    //                   .hasMatch(progressText[0])) {
                    //             progressIcon = progressText.substring(0, 2);
                    //             progressText = progressText.substring(2).trim();
                    //           }
                    //           return DataRow(cells: [
                    //             DataCell(Text(category)),
                    //             DataCell(Text(metric.value)),
                    //             DataCell(Row(
                    //               children: [
                    //                 Text(changeIcon),
                    //                 if (changeIcon.isNotEmpty) const SizedBox(width: 4),
                    //                 Flexible(child: Text(changeText)),
                    //               ],
                    //             )),
                    //             DataCell(Row(
                    //               children: [
                    //                 Text(progressIcon),
                    //                 if (progressIcon.isNotEmpty) const SizedBox(width: 4),
                    //                 Flexible(child: Text(progressText)),
                    //               ],
                    //             )),
                    //           ]);
                    //         }).toList(),
                    //     ),
                    //   ),
                    // ),
                    //
                    // SizedBox(height: 24),
                    //
                    // // Weekly Highlights
                    // Text(
                    //   "🏆 Weekly Highlights",
                    //   style: TextStyle(
                    //     fontSize: 18,
                    //     fontWeight: FontWeight.bold,
                    //   ),
                    // ),
                    // SizedBox(height: 10),

                    // Summary Cards
                    // Text(
                    //   "SUMMARY",
                    //   style: TextStyle(
                    //     fontSize: 18,
                    //     fontWeight: FontWeight.bold,
                    //   ),
                    // ),
                    // SizedBox(height: 12),
                    // GridView.count(
                    //   crossAxisCount: 2,
                    //   mainAxisSpacing: 12,
                    //   crossAxisSpacing: 12,
                    //   childAspectRatio: 1.5,
                    //   shrinkWrap: true,
                    //   physics: NeverScrollableScrollPhysics(),
                    //   children: [
                    //     _buildSummaryCard("Fitness", "↑ Add 1 strength session", true),
                    //     _buildSummaryCard("Nutrition", "↑ Try 1 new recipe this week", true),
                    //     _buildSummaryCard("Mental Health", "↑ Breathe 5 min daily", true),
                    //     _buildSummaryCard("Pantry", "× No update this week", false),
                    //   ],
                    // ),
                    // SizedBox(height: 20),
                    //
                    // // Your Plan
                    // Text(
                    //   "YOUR PLAN",
                    //   style: TextStyle(
                    //     fontSize: 18,
                    //     fontWeight: FontWeight.bold,
                    //   ),
                    // ),
                    // SizedBox(height: 12),
                    // Column(
                    //   children: [
                    //     _buildPlanItem("Log 5 meals"),
                    //     _buildPlanItem("Do 1 new HiIT or Strength"),
                    //     _buildPlanItem("Upload 1 Pantry Photo"),
                    //     _buildPlanItem("Attend 1 Live Class"),
                    //   ],
                    // ),

                    GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 10,
                              crossAxisSpacing: 10,
                              childAspectRatio: 1.4),
                      itemCount: categoryCoins.length,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemBuilder: (context, index) {
                        String category = categoryCoins.keys.elementAt(index);

                        int totalCategoryCoins = categoryCoins[category] ?? 0;

                        return GestureDetector(
                          onTap: () async {
                            bool result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) {
                                  return category ==
                                          "Personal & Insurance Information"
                                      ? const PersonalInfoUpdate()
                                      : category ==
                                              "Medical History & Current Health"
                                          ? const MedicalHistoryUpdate()
                                          : category ==
                                                  "Lifestyle & Health Goals"
                                              ? const LifeStyleUpdate()
                                              : category ==
                                                      "Health Challenges & Emotional Well-being"
                                                  ? const HealthChallengesUpdate()
                                                  : const ReadinessSupportUpdate();
                                },
                              ),
                            );

                            fetchData();
                          },
                          child: Container(
                            padding: const EdgeInsets.all(16.0),
                            decoration: BoxDecoration(
                              color: AppColors.containerBg.withOpacity(.2),
                              border: Border.all(color: AppColors.containerBg),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  category,
                                  maxLines: 2,
                                  style: TextStyle(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Total Coins',
                                      style: TextStyle(
                                        color: AppColors.textPrimary,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 12,
                                      ),
                                    ),
                                    Text(
                                      "$totalCategoryCoins",
                                      style: TextStyle(
                                        color: AppColors.textPrimary,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildSummaryCard(String title, String subtitle, bool isPositive) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 14,
              color: isPositive ? Colors.green : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanItem(String text) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 20,
            height: 20,
            margin: EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}
