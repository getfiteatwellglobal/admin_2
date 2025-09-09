import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

import '../../../judge/foodtornament/hoster/foodtornamentdetail.dart';
import '../../../model/foodtornament_model.dart';
import 'createfoodtournament.dart';

class EventsListScreen extends StatelessWidget {
  const EventsListScreen({
    super.key,
  });

  Stream<List<EventModel>> getEvents() {
    return FirebaseFirestore.instance
        .collection('events')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => EventModel.fromFirestore(doc)).toList());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Food Tournament'),
        actions: [
          // if (isUser)
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _navigateToCreateEvent(context),
          ),
        ],
      ),
      body: StreamBuilder<List<EventModel>>(
        stream: getEvents(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No events available'));
          }

          final events = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: events.length,
            itemBuilder: (context, index) {
              final event = events[index];
              return _buildEventCard(context, event);
            },
          );
        },
      ),
    );
  }

  Widget _buildEventCard(BuildContext context, EventModel event) {
    final date = DateFormat('MMM dd, yyyy').format(event.createdAt);

    return GestureDetector(
      onTap: () => _navigateToEventDetail(context, event),
      child: Container(
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              blurRadius: 4,
              offset: const Offset(0, 2),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (event.recipeImageUrl != null && event.recipeImageUrl!.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      event.recipeImageUrl!,
                      height: 80,
                      width: 80,
                      fit: BoxFit.cover,
                    ),
                  ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            event.battleName,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        event.recipeName,
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(date, style: TextStyle(color: Colors.grey[600])),
                const SizedBox(width: 16),
                const Icon(Icons.location_on, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(event.venue, style: TextStyle(color: Colors.grey[600])),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${event.internalContestants.length + event.externalContestants.length} contestants',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    Text(
                      '${event.internalJudges.length + event.externalJudges.length} judges',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
                ElevatedButton(
                  onPressed: () => _navigateToEventDetail(context, event),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text('View Details',
                      style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
            Row(
              children: [
                if (event.questions != null && event.questions!.isNotEmpty)
                  TextButton(
                    onPressed: () => _showQuestionsDialog(context, event),
                    child: const Text('View Questions'),
                  ),
                const SizedBox(width: 8),
                if (event.creatorID == FirebaseAuth.instance.currentUser?.uid)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => _launchQuestionToUsers(context, event),
                      child: const Text('Launch Question'),
                    ),
                  ),
              ],),
          ],
        ),
      ),
    );
  }

  void _showQuestionsDialog(BuildContext context, EventModel event) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Event Questions'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: event.questions?.length ?? 0,
            itemBuilder: (context, index) {
              final question = event.questions![index];
              final correctOptionIndex = (question['correctOption'] as num?)?.toInt() ?? -1;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${index + 1}. ${question['question']}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ...List.generate((question['options'] as List).length, (optionIndex) {
                    final optionText = question['options'][optionIndex];
                    return Text(
                      '${String.fromCharCode(65 + optionIndex)}. $optionText',
                      style: TextStyle(
                        color: correctOptionIndex == optionIndex ? Colors.green : null,
                        fontWeight: correctOptionIndex == optionIndex ? FontWeight.bold : null,
                      ),
                    );
                  }),
                  const SizedBox(height: 16),
                ],
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _launchQuestionToUsers(BuildContext context, EventModel event, {int questionIndex = 0}) async {
    if (event.questions == null || event.questions!.isEmpty || questionIndex >= event.questions!.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No questions available to launch')),
      );
      return;
    }

    final question = event.questions![questionIndex];

    try {
      await FirebaseFirestore.instance
          .collection('events')
          .doc(event.eventID)
          .update({
        'activeQuestion': question,
        'questionExpiry': DateTime.now().add(const Duration(seconds: 30)),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Question launched to users!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error launching question: ${e.toString()}')),
      );
    }
  }

  void _navigateToCreateEvent(BuildContext context) {
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => HostScreen(
              initialSelection: [],
            )));
  }

  void _navigateToEventDetail(BuildContext context, EventModel event) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>  EventDetailScreen(
          event: event,
        ),
      ),
    );
  }

  Future<void> _confirmDeleteEvent(
      BuildContext context, EventModel event) async {
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Event'),
        content: const Text(
            'Are you sure you want to delete this event? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await FirebaseFirestore.instance
            .collection('events')
            .doc(event.eventID)
            .delete();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Event deleted successfully')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete event: $e')),
        );
      }
    }
  }
}
