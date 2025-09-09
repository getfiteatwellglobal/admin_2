import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gitfit_admin/host/create_event/foodtournament/view_tournaments_results.dart';

import 'package:intl/intl.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

import '../../../model/foodtornament_model.dart';
import 'editfoodtornament.dart';

class EventDetailScreen extends StatefulWidget {
  final EventModel event;

  const EventDetailScreen({
    super.key,
    required this.event,
  });

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  bool _isEventStarted = false;

  @override
  void initState() {
    super.initState();
    // Check if event is already started
    _checkEventStatus();
  }

  Future<void> _checkEventStatus() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('events')
          .doc(widget.event.eventID)
          .get();

      if (doc.exists) {
        setState(() {
          _isEventStarted = doc.data()?['status'] == 'started';
        });
      }
    } catch (e) {
      print('Error checking event status: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.event.battleName),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _navigateToEditEvent(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Event Image
            if (widget.event.recipeImageUrl != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  widget.event.recipeImageUrl!,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            const SizedBox(height: 20),

            // Event Status Badge
            if (_isEventStarted)
              Container(
                width: double.infinity,
                padding:
                const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle, color: Colors.green, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'EVENT IN PROGRESS',
                      style: TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            if (_isEventStarted) const SizedBox(height: 20),

            // Event Info Section
            _buildSectionTitle('Event Information'),
            _buildDetailRow(
                Icons.event, 'Battle Name', widget.event.battleName),
            _buildDetailRow(Icons.location_on, 'Venue', widget.event.venue),
            _buildDetailRow(
                Icons.calendar_today,
                'Created Date',
                DateFormat('MMMM dd, yyyy - hh:mm a')
                    .format(widget.event.createdAt)),
            _buildDetailRow(Icons.person, 'Host', widget.event.hostName),
            _buildDetailRow(Icons.phone, 'Host Phone', widget.event.hostPhone),

            // Recipe Section
            const SizedBox(height: 20),
            _buildSectionTitle('Recipe Details'),
            _buildDetailRow(
                Icons.restaurant, 'Recipe Name', widget.event.recipeName),
            const SizedBox(height: 10),
            _buildSubSection('Ingredients'),
            ...widget.event.ingredients
                .map((ingredient) => _buildListItem(ingredient))
            ,
            const SizedBox(height: 10),
            _buildSubSection('Directions'),
            ...widget.event.directions
                .map((step) => _buildListItem(step))
            ,

            // Participants Section
            const SizedBox(height: 20),
            _buildSectionTitle('Participants'),
            _buildParticipantSection('Judges', widget.event.internalJudges),
            _buildParticipantSection('Contestants', widget.event.internalContestants),

            // Start Event Button (for authorized users)
            // if (widget.isUser && !_isEventStarted) ...[
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _confirmStartEvent,
                icon: const Icon(Icons.play_arrow),
                label: const Text(
                  'START EVENT',
                  style: TextStyle(fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // ... (keep all your existing helper methods: _buildSectionTitle,
  // _buildSubSection, _buildDetailRow, _buildListItem, _buildParticipantSection)

  Future<void> _confirmStartEvent() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Start Event'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.warning_amber, color: Colors.orange, size: 48),
            SizedBox(height: 16),
            Text(
              'Are you sure you want to start this event?',
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8),
            Text(
              'This action cannot be undone and will make the event active for all participants.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
            ),
            child: const Text('START EVENT'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _startEvent();
    }
  }

  Future<void> _startEvent() async {
    try {
      EasyLoading.show(status: 'Starting event...');

      await FirebaseFirestore.instance
          .collection('events')
          .doc(widget.event.eventID)
          .update({
        'status': 'started',
        'startedAt': FieldValue.serverTimestamp(),
      });

      setState(() {
        _isEventStarted = true;
      });

      EasyLoading.dismiss();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Event started successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      EasyLoading.dismiss();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to start event: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _navigateToEditEvent(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Editfoodtornament(
          event: widget.event,
          onSave: (updatedEvent) {
            // Refresh the view after editing
            setState(() {});
          },
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.green,
        ),
      ),
    );
  }

  Widget _buildSubSection(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildParticipantSection(
      String title, List<Map<String, dynamic>> participants) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSubSection('$title (${participants.length})'),
        ...participants
            .map((participant) => Padding(
          padding:
          const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
          child: Row(
            children: [
              const Icon(Icons.person_outline,
                  size: 20, color: Colors.grey),
              const SizedBox(width: 8),
              Text(
                participant['name'] ?? 'No name',
                style: const TextStyle(fontSize: 15),
              ),
              if (participant['phone'] != null &&
                  participant['phone'].isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: Text(
                    participant['phone'],
                    style: TextStyle(
                        color: Colors.grey[600], fontSize: 14),
                  ),
                ),
            ],
          ),
        ))
        ,
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 24, color: Colors.grey),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasscodeRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: Text(
              value,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.copy, size: 20),
            onPressed: () {
              // FlutterClipboard.copy(value);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('$label copied to clipboard')),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildListItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 6, right: 8),
            child: Icon(Icons.circle, size: 8, color: Colors.grey),
          ),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }

//   Widget _buildPasscodeRow(String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8),
//       child: Row(
//         children: [
//           Text(
//             '$label: ',
//             style: const TextStyle(fontWeight: FontWeight.bold),
//           ),
//           Expanded(
//             child: Text(
//               value,
//               overflow: TextOverflow.ellipsis,
//             ),
//           ),
//           IconButton(
//             icon: const Icon(Icons.copy, size: 20),
//             onPressed: () {
//               // FlutterClipboard.copy(value);
//               ScaffoldMessenger.of(context).showSnackBar(
//                 SnackBar(content: Text('$label copied to clipboard')),
//               );
//             },
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildListItem(String text) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Padding(
//             padding: EdgeInsets.only(top: 6, right: 8),
//             child: Icon(Icons.circle, size: 8, color: Colors.grey),
//           ),
//           Expanded(
//             child: Text(
//               text,
//               style: const TextStyle(fontSize: 15),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   void _navigateToEditEvent(BuildContext context) {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => EditEventScreen(
//           event: widget.event,
//           onSave: (updatedEvent) {
//             // You might want to refresh the event details after editing
//             setState(() {});
//           },
//         ),
//       ),
//     );
//   }

//   Future<void> _startEvent() async {
//     bool confirm = await showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Start Event'),
//         content: const Text(
//             'Are you sure you want to start this event? This action cannot be undone.'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context, false),
//             child: const Text('Cancel'),
//           ),
//           TextButton(
//             onPressed: () => Navigator.pop(context, true),
//             child: const Text('Start'),
//           ),
//         ],
//       ),
//     );

//     if (confirm == true) {
//       try {
//         // Update event status in Firestore
//         await FirebaseFirestore.instance
//             .collection('events')
//             .doc(widget.event.eventID)
//             .update({'status': 'started'});

//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Event started successfully')),
//         );
//       } catch (e) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Failed to start event: $e')),
//         );
//       }
//     }
//   }
}
