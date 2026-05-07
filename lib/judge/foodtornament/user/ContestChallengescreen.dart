import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:gitfit_admin/host/create_event/foodtournament/view_tournaments_results.dart';
import 'package:gitfit_admin/judge/foodtornament/user/upload_image_screen.dart';

import '../../../model/foodtornament_model.dart';
import '../../../utils/colors.dart';

class ContestantChallengeScreen extends StatefulWidget {
  final EventModel eventModel;
  const ContestantChallengeScreen({
    Key? key,
    required this.eventModel,
  }) : super(key: key);

  @override
  State<ContestantChallengeScreen> createState() =>
      _ContestantChallengeScreenState();
}

class _ContestantChallengeScreenState extends State<ContestantChallengeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.eventModel.battleName, // Use battleName from eventModel
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.green,
        actions: [
          TextButton(
              onPressed: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => ViewTournamentsResults(
                            eventId: widget.eventModel.eventID, userRole: 'User')));
              },
              child: Text('Results', style: TextStyle(color: Colors.black),))
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Challenge Header
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    'Challenge Details',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,    
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    widget.eventModel
                        .getChallengeDescription(), // Use helper method
                    style: TextStyle(fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            SizedBox(height: 24),

            // Recipe Information
            _buildRecipeSection(),
            SizedBox(height: 24),

            // Flayer Images Section
            Text(
              'Event Flayers',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.black,
              ),
            ),
            SizedBox(height: 12),

            // First Flayer Image
            if (widget.eventModel.firstImageUrl != null &&
                widget.eventModel.firstImageUrl!.isNotEmpty)
              _buildFlayerImage(widget.eventModel.firstImageUrl!),
            SizedBox(height: 20),

            // Second Flayer Image
            if (widget.eventModel.secondImageUrl != null &&
                widget.eventModel.secondImageUrl!.isNotEmpty)
              _buildFlayerImage(widget.eventModel.secondImageUrl!),
            SizedBox(height: 32),

            // Upload Results Button
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        ImageUploadScreen(eventId: widget.eventModel.eventID),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'UPLOAD MY RESULTS',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            SizedBox(height: 16),

            // Additional Info
            _buildInstructionsSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildRecipeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recipe: ${widget.eventModel.recipeName}',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        SizedBox(height: 12),

        // Ingredients
        Text(
          'Ingredients:',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: widget.eventModel.ingredients.map((ingredient) {
            return Padding(
              padding: EdgeInsets.only(left: 8, bottom: 4),
              child: Text('• $ingredient', style: TextStyle(fontSize: 14)),
            );
          }).toList(),
        ),
        SizedBox(height: 16),

        // Directions
        Text(
          'Directions:',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: widget.eventModel.directions.asMap().entries.map((entry) {
            return Padding(
              padding: EdgeInsets.only(left: 8, bottom: 8),
              child: Text(
                '${entry.key + 1}. ${entry.value}',
                style: TextStyle(fontSize: 14),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildFlayerImage(String imageUrl) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: CachedNetworkImage(
          imageUrl: imageUrl,
          placeholder: (context, url) => Container(
            height: 200,
            color: Colors.grey[200],
            child: Center(child: CircularProgressIndicator()),
          ),
          errorWidget: (context, url, error) => Container(
            height: 200,
            color: Colors.grey[200],
            child: Icon(Icons.error),
          ),
          fit: BoxFit.cover,
          height: 200,
          width: double.infinity,
        ),
      ),
    );
  }

  Widget _buildInstructionsSection() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Instructions:',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
          SizedBox(height: 8),
          Text('- Prepare your dish according to the challenge',
              style: TextStyle(fontSize: 14)),
          Text('- Take photos of your preparation and final dish',
              style: TextStyle(fontSize: 14)),
          Text('- Upload your results before the deadline',
              style: TextStyle(fontSize: 14)),
          Text('- Judges will evaluate your submission',
              style: TextStyle(fontSize: 14)),
        ],
      ),
    );
  }
}
