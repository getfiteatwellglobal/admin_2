import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:gitfit_admin/host/create_event/foodtournament/view_tournaments_results.dart';

import '../../../model/foodtornament_model.dart';
import '../../../utils/colors.dart';

class JudgeHomePage extends StatefulWidget {
  @override
  _JudgeHomePageState createState() => _JudgeHomePageState();
}

class _JudgeHomePageState extends State<JudgeHomePage> {
  List<EventModel> _events = [];
  bool _isLoading = true;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  void initState() {
    super.initState();
    _fetchEvents();
  }

  Future<void> _fetchEvents() async {
    try {
      final snapshot = await _firestore.collection('events').get();

      setState(() {
        _events =
            snapshot.docs.map((doc) => EventModel.fromFirestore(doc)).toList();
        _isLoading = false;
      });
    } catch (e) {
      print('Error fetching events: $e');
      setState(() {
        _isLoading = false;
      });
      _showError('Failed to load events. Please try again.');
    }
  }

  void _navigateToScoringPage(EventModel event) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => JudgeScoringPage(
          eventId: event.eventID,
          battleName: event.battleName,
        ),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.grey,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  Widget _buildEventCard(EventModel event) {
    return Card(
      elevation: 2,
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _navigateToScoringPage(event),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.emoji_events,
                    color: Colors.green, size: 24),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.battleName,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
                      ),
                    ),
                    SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.people_outline,
                            size: 14, color: Colors.grey[600]),
                        SizedBox(width: 4),
                        Text(
                          '${event.internalContestants.length + event.externalContestants.length} contestants',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.grey[400]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            'assets/images/empty_events.png',
            height: 150,
            width: 150,
          ),
          SizedBox(height: 20),
          Text(
            'No Events Available',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Check back later for new events',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
          SizedBox(height: 20),
          ElevatedButton(
            onPressed: _fetchEvents,
            style: ElevatedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: Text('Refresh'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Judge Panel',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.green,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _fetchEvents,
          ),
        ],
      ),
      body: _isLoading
          ? Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
        ),
      )
          : RefreshIndicator(
        onRefresh: _fetchEvents,
        color: AppColors.primaryColor,
        child: _events.isEmpty
            ? _buildEmptyState()
            : ListView.builder(
          padding: EdgeInsets.symmetric(vertical: 16),
          itemCount: _events.length,
          itemBuilder: (ctx, index) =>
              _buildEventCard(_events[index]),
        ),
      ),
    );
  }
}

class JudgeScoringPage extends StatefulWidget {
  final String eventId;
  final String battleName;

  const JudgeScoringPage({super.key,
    required this.eventId,
    required this.battleName,
  });

  @override
  _JudgeScoringPageState createState() => _JudgeScoringPageState();
}

class _JudgeScoringPageState extends State<JudgeScoringPage> {
  late Map<String, Map<String, dynamic>> _scores;
  bool _isLoading = true;
  bool _isSubmitting = false;
  List<Map<String, dynamic>> _contestants = [];

  @override
  void initState() {
    super.initState();
    _fetchCompetitionData();
  }

  Future<void> _fetchCompetitionData() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('events')
          .doc(widget.eventId)
          .get();

      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;

        // Check if competition is a Map or List
        dynamic competitionData = data['competition'];
        List<Map<String, dynamic>> competition = [];

        if (competitionData is Map) {
          // Convert Map to List of contestants
          competition = competitionData.entries.map((entry) {
            return {
              'contestantId': entry.key,
              ...(entry.value as Map<String, dynamic>),
            };
          }).toList();
        } else if (competitionData is List) {
          // Already in List format
          competition = competitionData.map((entry) {
            return entry as Map<String, dynamic>;
          }).toList();
        }

        setState(() {
          _contestants = competition.map((entry) {
            return {
              'id': entry['contestantId'] ?? entry['id'] ?? '',
              'name': entry['contestantName'] ?? entry['name'] ?? 'Unknown',
              'imageUrl': entry['imageUrl'] ?? '',
              'platingScore': entry['platingScore'] ?? 0,
              'completionTimeScore': entry['completionTimeScore'] ?? 0,
              'ingredientUsageScore': entry['ingredientUsageScore'] ?? 0,
            };
          }).toList();

          // Initialize scores
          _scores = {};
          for (var contestant in _contestants) {
            _scores[contestant['id']] = {
              'platingScore': contestant['platingScore'],
              'completionTimeScore': contestant['completionTimeScore'],
              'ingredientUsageScore': contestant['ingredientUsageScore'],
            };
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load competition data: $e')),
      );
      print('Failed to load competition data: $e');
    }
  }

  Future<void> _submitScores() async {
    setState(() => _isSubmitting = true);

    try {
      final eventRef =
      FirebaseFirestore.instance.collection('events').doc(widget.eventId);

      WriteBatch batch = FirebaseFirestore.instance.batch();

      for (var contestant in _contestants) {
        final contestantId = contestant['id'];
        final scores = _scores[contestantId] ?? {};

        // Instead of overwriting competition, update only this contestant’s fields
        batch.update(eventRef, {
          'competition.$contestantId.contestantName': contestant['name'],
          'competition.$contestantId.imageUrl': contestant['imageUrl'],
          'competition.$contestantId.platingScore': scores['platingScore'] ?? 0,
          'competition.$contestantId.completionTimeScore':
          scores['completionTimeScore'] ?? 0,
          'competition.$contestantId.ingredientUsageScore':
          scores['ingredientUsageScore'] ?? 0,
        });
      }

      await batch.commit();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Scores submitted successfully!')),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to submit scores: $e')),
      );
    } finally {
      setState(() => _isSubmitting = false);
    }
  }


  Widget _buildScoreCard(Map<String, dynamic> contestant) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Contestant Image
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.grey[200],
                  ),
                  child: contestant['imageUrl']?.isNotEmpty == true
                      ? ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      contestant['imageUrl'],
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Icon(
                          Icons.person,
                          size: 40,
                          color: Colors.grey),
                    ),
                  )
                      : Icon(Icons.person, size: 40, color: Colors.grey),
                ),
                SizedBox(width: 16),
                // Contestant Name and Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        contestant['name'],
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      SizedBox(height: 8),
                      // You can add additional contestant info here if needed
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            _buildScoreSlider(
              label: 'Plating',
              value:
              _scores[contestant['id']]?['platingScore']?.toDouble() ?? 0.0,
              onChanged: (value) => setState(() {
                _scores[contestant['id']]?['platingScore'] = value.toInt();
              }),
            ),
            _buildScoreSlider(
              label: 'Completion Time',
              value: _scores[contestant['id']]?['completionTimeScore']
                  ?.toDouble() ??
                  0.0,
              onChanged: (value) => setState(() {
                _scores[contestant['id']]?['completionTimeScore'] =
                    value.toInt();
              }),
            ),
            _buildScoreSlider(
              label: 'Ingredient Usage',
              value: _scores[contestant['id']]?['ingredientUsageScore']
                  ?.toDouble() ??
                  0.0,
              onChanged: (value) => setState(() {
                _scores[contestant['id']]?['ingredientUsageScore'] =
                    value.toInt();
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreSlider({
    required String label,
    required double value,
    required Function(double) onChanged,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: TextStyle(fontSize: 16)),
              Chip(
                label: Text(value.toInt().toString()),
                backgroundColor: Colors.blue[100],
              ),
            ],
          ),
          Slider(
            value: value,
            min: 0,
            max: 10,
            divisions: 10,
            label: value.toInt().toString(),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.battleName),
        centerTitle: true,
        elevation: 0,
        actions: [
          TextButton(onPressed: (){
            Navigator.push(context, MaterialPageRoute(builder: (context) => ViewTournamentsResults(eventId: widget.eventId, userRole: 'Judge')));
          }, child: Text('Results'))
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _contestants.isEmpty
          ? Center(
        child: Text(
          'No contestants found',
          style: TextStyle(fontSize: 18),
        ),
      )
          : Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.symmetric(vertical: 8),
              itemCount: _contestants.length,
              itemBuilder: (ctx, index) =>
                  _buildScoreCard(_contestants[index]),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(16),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: _isSubmitting ? null : _submitScores,
              child: _isSubmitting
                  ? CircularProgressIndicator(color: Colors.white)
                  : Text(
                'Submit Scores',
                style: TextStyle(fontSize: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
