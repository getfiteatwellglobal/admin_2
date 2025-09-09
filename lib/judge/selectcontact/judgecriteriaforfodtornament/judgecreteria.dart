

import 'package:flutter/material.dart';

class JudgingCriteriaScreen extends StatefulWidget {
  final Function(String, String, String, String) onScoresSaved;
  
  const JudgingCriteriaScreen({
    Key? key,
    required this.onScoresSaved,
  }) : super(key: key);

  @override
  _JudgingCriteriaScreenState createState() => _JudgingCriteriaScreenState();
}

class _JudgingCriteriaScreenState extends State<JudgingCriteriaScreen> {
  // Controllers for input fields
  final TextEditingController _platingController = TextEditingController();
  final TextEditingController _completionTimeController = TextEditingController();
  final TextEditingController _audienceVotesController = TextEditingController();
  final TextEditingController _ingredientUsageController = TextEditingController();

  // Variables to store saved scores
  String _platingScore = "";
  String _completionTimeScore = "";
  String _audienceVotesScore = "";
  String _ingredientUsageScore = "";

  @override
  void dispose() {
    // Dispose controllers to avoid memory leaks
    _platingController.dispose();
    _completionTimeController.dispose();
    _audienceVotesController.dispose();
    _ingredientUsageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCriterionCard(
            icon: Icons.photo_camera,
            title: "Plating (Max: 30 points)",
            description:
                "Judges score on presentation (1-30 points).\nCriteria: Creativity, Cleanliness, Visual Appeal.",
            color: Colors.blueAccent,
            controller: _platingController,
            maxPoints: 30,
          ),
          _buildCriterionCard(
            icon: Icons.timer,
            title: "Completion Time (Max: 20 points)",
            description:
                "First to finish: 20 points.\nEvery 30 seconds after the first finisher: -2 points.\nMaximum deduction: Down to 5 points minimum.",
            color: Colors.greenAccent,
            controller: _completionTimeController,
            maxPoints: 20,
          ),
          _buildCriterionCard(
            icon: Icons.people,
            title: "Audience Votes (Max: 25 points)",
            description:
                "1st Place Vote: 25 points.\n2nd Place Vote: 15 points.\n3rd Place Vote: 10 points.\n4th Place Vote and Below: 5 points.",
            color: Colors.purpleAccent,
            controller: _audienceVotesController,
            maxPoints: 25,
          ),
          _buildCriterionCard(
            icon: Icons.local_dining,
            title: "Ingredient Usage (Max: 25 points)",
            description:
                "Judges rate efficiency & creativity of ingredient use.\n1-25 points based on quality, balance, and innovation.",
            color: Colors.orangeAccent,
            controller: _ingredientUsageController,
            maxPoints: 25,
          ),
          const SizedBox(height: 20),
          Center(
            child: ElevatedButton(
              onPressed: _saveScores,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepOrangeAccent,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
              ),
              child: const Text(
                "Save Scores",
                style: TextStyle(fontSize: 18, color: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 20),
          if (_platingScore.isNotEmpty ||
              _completionTimeScore.isNotEmpty ||
              _audienceVotesScore.isNotEmpty ||
              _ingredientUsageScore.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Saved Scores:",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                if (_platingScore.isNotEmpty) 
                  Text("Plating: $_platingScore", style: const TextStyle(fontSize: 16)),
                if (_completionTimeScore.isNotEmpty)
                  Text("Completion Time: $_completionTimeScore", style: const TextStyle(fontSize: 16)),
                if (_audienceVotesScore.isNotEmpty)
                  Text("Audience Votes: $_audienceVotesScore", style: const TextStyle(fontSize: 16)),
                if (_ingredientUsageScore.isNotEmpty)
                  Text("Ingredient Usage: $_ingredientUsageScore", style: const TextStyle(fontSize: 16)),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildCriterionCard({
    required IconData icon,
    required String title,
    required String description,
    required Color color,
    required TextEditingController controller,
    required int maxPoints,
  }) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: controller,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: "Enter score (0-$maxPoints)",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _saveScores() {
    // Validate and save scores
    setState(() {
      _platingScore = _validateScore(_platingController.text, 30);
      _completionTimeScore = _validateScore(_completionTimeController.text, 20);
      _audienceVotesScore = _validateScore(_audienceVotesController.text, 25);
      _ingredientUsageScore = _validateScore(_ingredientUsageController.text, 25);
    });

    // Call the callback with the scores
    widget.onScoresSaved(
      _platingScore,
      _completionTimeScore,
      _audienceVotesScore,
      _ingredientUsageScore,
    );

    // Show a snackbar to confirm save
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Scores saved successfully'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  String _validateScore(String input, int maxPoints) {
    if (input.isEmpty) return "0";
    int score = int.tryParse(input) ?? 0;
    if (score < 0) return "0";
    if (score > maxPoints) return maxPoints.toString();
    return score.toString();
  }
}