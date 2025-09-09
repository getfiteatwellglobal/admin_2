import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LeaderboardScreen extends StatefulWidget {
  @override
  _LeaderboardScreenState createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  List<Map<String, dynamic>> _contestants = [];
  List<Map<String, dynamic>> _streakLeaderbordList = [];
  bool _isLoading = true;
  String _currentFilter = 'Streak';

  @override
  void initState() {
    super.initState();
    _fetchStreaks();
    _fetchContestants();
  }

  Future<void> _fetchStreaks() async {
    try {
      final eventsSnapshot =
          await FirebaseFirestore.instance.collection('rewards').get();

      List<Map<String, dynamic>> allStreaks = [];

      for (var streaktDoc in eventsSnapshot.docs) {
        final eventData = streaktDoc.data();

        allStreaks.add({
          'id': streaktDoc.id,
          'userName': eventData['userName'],
          'streak': eventData['streak'],
          'rewardPoints': eventData['rewardPoints']
        });

        // final competition = eventData['competition'] as List<dynamic>? ?? [];

        // for (var entry in competition) {
        //   final contestant = entry as Map<String, dynamic>;
        //   final totalScore = (contestant['platingScore'] ?? 0) +
        //       (contestant['completionTimeScore'] ?? 0) +
        //       (contestant['audienceVotesScore'] ?? 0) +
        //       (contestant['ingredientUsageScore'] ?? 0);

        //   allStreaks.add({
        //     'id': contestant['contestantId'],
        //     'name': contestant['contestantName'] ?? 'Unknown',
        //     'imageUrl': contestant['imageUrl'] ?? '',
        //     'totalScore': totalScore,
        //     'eventName': eventData['battleName'] ?? 'Unknown Event',
        //     'category': eventData['category'] ?? 'General',
        //     'platingScore': contestant['platingScore'] ?? 0,
        //     'completionTimeScore': contestant['completionTimeScore'] ?? 0,
        //     'audienceVotesScore': contestant['audienceVotesScore'] ?? 0,
        //     'ingredientUsageScore': contestant['ingredientUsageScore'] ?? 0,
        //   });
        // }
      }

      // Sort contestants by total score (descending)
      allStreaks.sort((a, b) => b['streak'].compareTo(a['streak']));

      setState(() {
        _streakLeaderbordList = allStreaks;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load leaderboard: $e')),
      );
    }
  }

  Future<void> _fetchContestants() async {
    try {
      final eventsSnapshot =
          await FirebaseFirestore.instance.collection('events').get();

      List<Map<String, dynamic>> allContestants = [];

      for (var eventDoc in eventsSnapshot.docs) {
        final eventData = eventDoc.data();
        final competition = eventData['competition'] as List<dynamic>? ?? [];

        for (var entry in competition) {
          final contestant = entry as Map<String, dynamic>;
          final totalScore = (contestant['platingScore'] ?? 0) +
              (contestant['completionTimeScore'] ?? 0) +
              (contestant['audienceVotesScore'] ?? 0) +
              (contestant['ingredientUsageScore'] ?? 0);

          allContestants.add({
            'id': contestant['contestantId'],
            'name': contestant['contestantName'] ?? 'Unknown',
            'imageUrl': contestant['imageUrl'] ?? '',
            'totalScore': totalScore,
            'eventName': eventData['battleName'] ?? 'Unknown Event',
            'category': eventData['category'] ?? 'General',
            'platingScore': contestant['platingScore'] ?? 0,
            'completionTimeScore': contestant['completionTimeScore'] ?? 0,
            'audienceVotesScore': contestant['audienceVotesScore'] ?? 0,
            'ingredientUsageScore': contestant['ingredientUsageScore'] ?? 0,
          });
        }
      }

      // Sort contestants by total score (descending)
      allContestants.sort((a, b) => b['totalScore'].compareTo(a['totalScore']));

      setState(() {
        _contestants = allContestants;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load leaderboard: $e')),
      );
    }
  }

  List<Map<String, dynamic>> _getFilteredContestants() {
    if (_currentFilter == 'Food') return _contestants;
    if (_currentFilter == 'Streak') return _streakLeaderbordList;

    return _contestants.where((c) => c['category'] == _currentFilter).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filteredContestants = _getFilteredContestants();

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color.fromRGBO(240, 244, 240, 1)!,
              const Color.fromARGB(255, 236, 242, 236)!
            ],
          ),
        ),
        child: Column(
          children: [
            AppBar(
              title: Text('Leaderboard',
                  style: TextStyle(
                      color: const Color.fromARGB(255, 0, 0, 0), fontSize: 24)),
              backgroundColor: Colors.transparent,
              elevation: 0,
            ),
            Container(
              margin: EdgeInsets.all(10),
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  FilterButton(
                    label: 'Streak',
                    icon: Icons.star,
                    isActive: _currentFilter == 'Streak',
                    onPressed: () => setState(() => _currentFilter = 'Streak'),
                  ),
                  FilterButton(
                    label: 'Food',
                    icon: Icons.food_bank,
                    isActive: _currentFilter == 'Food',
                    onPressed: () => setState(() => _currentFilter = 'Food'),
                  ),
                  FilterButton(
                    label: 'Fitness',
                    icon: Icons.fitness_center,
                    isActive: _currentFilter == 'Fitness',
                    onPressed: () => setState(() => _currentFilter = 'Fitness'),
                  ),
                  // FilterButton(
                  //   label: 'Sport',
                  //   icon: Icons.sports,
                  //   isActive: _currentFilter == 'Sport',
                  //   onPressed: () => setState(() => _currentFilter = 'Sport'),
                  // ),
                ],
              ),
            ),
            if (_currentFilter == 'Food') foodItems(filteredContestants),
            if (_currentFilter == 'Streak') streakItems(filteredContestants),
          ],
        ),
      ),
    );
  }

  Expanded streakItems(List<Map<String, dynamic>> filteredContestants) {
    return Expanded(
      child: _isLoading
          ? Center(child: CircularProgressIndicator(color: Colors.white))
          : filteredContestants.isEmpty
              ? Center(
                  child: Text(
                    'No contestants found',
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                )
              : ListView.builder(
                  itemCount: filteredContestants.length,
                  itemBuilder: (context, index) {
                    final streak = filteredContestants[index];
                    final isCurrentUser =
                        false; // Replace with your user check logic

                    return Card(
                      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isCurrentUser
                              ? Colors.green[700]
                              : Colors.green[300],
                          child: Text(
                            (index + 1).toString(),
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        title: Column(
                          children: [
                            // Text(
                            //   streak['id'],
                            //   style: TextStyle(
                            //     fontSize: 18,
                            //     fontWeight: FontWeight.bold,
                            //     color: Colors.green[900],
                            //   ),
                            // ),

                            Text(
                              streak['userName'] ?? "",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.green[900],
                              ),
                            ),
                          ],
                        ),
                        // subtitle: Text(
                        //   "streak['eventName']",
                        //   style: TextStyle(color: Colors.grey[600]),
                        // ),
                        trailing: Container(
                          padding:
                              EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.green[50],
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                "${streak['streak']} Points",
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.green[800],
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              // Text(
                              //   "Plating: ${contestant['platingScore']}",
                              //   style: TextStyle(fontSize: 10),
                              // ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  Expanded foodItems(List<Map<String, dynamic>> filteredContestants) {
    return Expanded(
      child: _isLoading
          ? Center(child: CircularProgressIndicator(color: Colors.white))
          : filteredContestants.isEmpty
              ? Center(
                  child: Text(
                    'No contestants found',
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                )
              : ListView.builder(
                  itemCount: filteredContestants.length,
                  itemBuilder: (context, index) {
                    final contestant = filteredContestants[index];
                    final isCurrentUser =
                        false; // Replace with your user check logic

                    return Card(
                      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isCurrentUser
                              ? Colors.green[700]
                              : Colors.green[300],
                          child: Text(
                            (index + 1).toString(),
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        title: Text(
                          contestant['name'],
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.green[900],
                          ),
                        ),
                        subtitle: Text(
                          contestant['eventName'],
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                        trailing: Container(
                          padding:
                              EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.green[50],
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                "${contestant['totalScore']} Points",
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.green[800],
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              // Text(
                              //   "Plating: ${contestant['platingScore']}",
                              //   style: TextStyle(fontSize: 10),
                              // ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}

class FilterButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isActive;
  final VoidCallback onPressed;

  const FilterButton({
    required this.label,
    required this.icon,
    required this.isActive,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: isActive
            ? Colors.white.withOpacity(0.5)
            : Colors.white.withOpacity(0.2),
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label),
    );
  }
}
