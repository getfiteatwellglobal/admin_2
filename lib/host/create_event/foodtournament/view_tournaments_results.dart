import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ViewTournamentsResults extends StatefulWidget {
  final String eventId;
  final String userRole;
  const ViewTournamentsResults({
    super.key,
    required this.eventId,
    required this.userRole,
  });

  @override
  State<ViewTournamentsResults> createState() => _ViewTournamentsResultsState();
}

class _ViewTournamentsResultsState extends State<ViewTournamentsResults> with SingleTickerProviderStateMixin{
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2,vsync: this);
  }

  int _calculateTotalScore(Map<String, dynamic> contestant) {
    return (contestant['platingScore'] ?? 0) +
        (contestant['completionTimeScore'] ?? 0) +
        (contestant['ingredientUsageScore'] ?? 0) +
        (contestant['votes'] ?? 0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Competition Results"),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: "Event Info"),
            Tab(text: "Leaderboard"),
          ],
        ),
      ),

      body: TabBarView(
        controller: _tabController,
        children: [
          StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance
                .collection('events')
                .doc(widget.eventId)
                .snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final data = snapshot.data!.data() as Map<String, dynamic>?;
              if (data == null || data['competition'] == null) {
                return const Center(child: Text("No competition data available"));
              }

              final competition = data['competition'] as Map<String, dynamic>;
              final contestants =
              competition.values.cast<Map<String, dynamic>>().toList();

              // sort by score
              contestants.sort((a, b) =>
                  _calculateTotalScore(b).compareTo(_calculateTotalScore(a)));

              final winnerId = data['winnerId'];

              return ListView.builder(
                itemCount: contestants.length,
                itemBuilder: (context, index) {
                  final contestant = contestants[index];
                  final contestantId = contestant['contestant_id'];
                  final totalScore = _calculateTotalScore(contestant);

                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 6,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Big image
                        ClipRRect(
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(16),
                            topRight: Radius.circular(16),
                          ),
                          child: Image.network(
                            contestant['imageUrl'] ?? "",
                            height: 180,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                                  height: 180,
                                  color: Colors.grey[300],
                                  child: const Icon(Icons.image_not_supported, size: 50),
                                ),
                          ),
                        ),

                        // Contestant info
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                contestant['contestantName'] ?? "Unknown",
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),

                              Text("Plating Score: ${contestant['platingScore'] ?? 0}"),
                              Text("Completion Time: ${contestant['completionTimeScore'] ?? 0}"),
                              Text("Ingredient Usage: ${contestant['ingredientUsageScore'] ?? 0}"),
                              Text("Audience Votes: ${contestant['votes'] ?? 0}"),

                              const SizedBox(height: 12),

                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "Total Score: $totalScore",
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: Colors.green,
                                    ),
                                  ),

                                  if (winnerId == contestantId)
                                    const Text(
                                      "🏆 Winner",
                                      style: TextStyle(
                                        color: Colors.orange,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                ],
                              ),

                              const SizedBox(height: 12),

                              // Role based buttons
                              if (widget.userRole == "Judge")
                                ElevatedButton(
                                  onPressed: () {
                                    Navigator.pop(context);
                                  },
                                  child: const Text("Edit Scores"),
                                ),

                              if (widget.userRole == "Host")
                                ElevatedButton(
                                  onPressed: () async {
                                    await FirebaseFirestore.instance
                                        .collection('events')
                                        .doc(widget.eventId)
                                        .update({'winnerId': contestantId});
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.black,
                                    foregroundColor: Colors.white,
                                  ),
                                  child: Text(
                                    winnerId == contestantId
                                        ? "✅ Winner"
                                        : "Set as Winner",
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
          StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance
                .collection('events')
                .doc(widget.eventId)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snapshot.hasData || !snapshot.data!.exists) {
                return const Center(child: Text("No voters yet"));
              }

              final data = snapshot.data!.data() as Map<String, dynamic>?;
              final rawVoters = (data?['voters'] as List<dynamic>?) ?? [];
              if (rawVoters.isEmpty) {
                return const Center(child: Text("No voters yet"));
              }

              final Map<String, Map<String, dynamic>> byUser = {};
              for (final v in rawVoters) {
                final voter = Map<String, dynamic>.from(v as Map);
                final uid = voter['userId'] as String?;
                if (uid == null || uid.isEmpty) continue;

                final sRaw = voter['score'];
                final int score = sRaw is int
                    ? sRaw
                    : (sRaw is String ? int.tryParse(sRaw) ?? 0 : 0);

                final bool isCorrect = voter['isCorrect'] == true;

                final agg = byUser.putIfAbsent(uid, () => {
                  'userId': uid,
                  'score': 0,
                  'correct': 0,
                });

                agg['score'] = (agg['score'] as int) + score;
                if (isCorrect) {
                  agg['correct'] = (agg['correct'] as int) + 1;
                }
              }

              final voters = byUser.values.toList()
                ..sort((a, b) => (b['score'] as int).compareTo(a['score'] as int));

              return ListView.builder(
                itemCount: voters.length,
                itemBuilder: (context, index) {
                  final voter = voters[index];
                  final userId = voter['userId'] as String;

                  return FutureBuilder<DocumentSnapshot>(
                    future: FirebaseFirestore.instance
                        .collection('users')
                        .doc(userId)
                        .get(),
                    builder: (context, userSnapshot) {
                      if (!userSnapshot.hasData) {
                        return const ListTile(title: Text("Loading user..."));
                      }

                      final userData = userSnapshot.data!.data() as Map<String, dynamic>?;

                      final firstName = (userData?['firstName'] ?? '').toString();
                      final lastName  = (userData?['lastName'] ?? '').toString();
                      final photoUrl  = (userData?['photoUrl'] ?? '').toString();

                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundImage: photoUrl.isNotEmpty ? NetworkImage(photoUrl) : null,
                            child: photoUrl.isEmpty ? const Icon(Icons.person) : null,
                          ),
                          title: Text(
                            "$firstName $lastName".trim(),
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          // Show summed score and count of correct answers
                          subtitle: Text("Score: ${voter['score']} | Given Correct Answers: ${voter['correct']}"),
                          trailing: Text(
                            "#${index + 1}",
                            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
                          ),
                        ),
                      );
                    },
                  );
                },
              );
            },
          ),
        ],
      )


    );
  }
}
