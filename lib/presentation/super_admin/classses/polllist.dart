import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gitfit_admin/model/poll.dart';
import 'package:gitfit_admin/presentation/super_admin/classses/quiz.dart';

// class PollList extends StatelessWidget {
//   const PollList({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: StreamBuilder<QuerySnapshot>(
//         stream: FirebaseFirestore.instance.collection('polls').snapshots(),
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           }
//           if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//             return const Center(child: Text('No polls available.'));
//           }

//           final polls = snapshot.data!.docs;

//           return ListView.builder(
//             itemCount: polls.length,
//             itemBuilder: (context, index) {
//               final poll = PollModel.fromFirestore(
//                   polls[index].data() as Map<String, dynamic>);
//               final docId = polls[index].id;

//               return ListTile(
//                 title: Text(poll.question),
//                 subtitle: Text('Options: ${poll.options.join(', ')}'),
//                 trailing: IconButton(
//                   icon: const Icon(Icons.delete),
//                   onPressed: () {
//                     _deletePoll(docId);
//                   },
//                 ),
//               );
//             },
//           );
//         },
//       ),
//     );
//   }

//   Future<void> _deletePoll(String docId) async {
//     try {
//       await FirebaseFirestore.instance.collection('polls').doc(docId).delete();
//       // ScaffoldMessenger.of(context).showSnackBar(
//       //   const SnackBar(content: Text('Poll deleted successfully!')),
//       // );
//     } catch (error) {
//       // ScaffoldMessenger.of(context).showSnackBar(
//       //   SnackBar(content: Text('Error deleting poll: $error')),
//       // );
//     }
//   }
// }

class PollList extends StatefulWidget {
  const PollList({super.key});

  @override
  State<PollList> createState() => _PollListState();
}

class _PollListState extends State<PollList> {
  Map<String, String?> selectedOptions = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('polls').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No polls available.'));
          }

          final polls = snapshot.data!.docs;

          return ListView.builder(
            itemCount: polls.length,
            itemBuilder: (context, index) {
              final poll = PollModel.fromFirestore(
                  polls[index].data() as Map<String, dynamic>);
              final docId = polls[index].id;

              return Card(
                margin: const EdgeInsets.all(8.0),
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        poll.question,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Column(
                        children: poll.options.map((option) {
                          return RadioListTile<String>(
                            title: Text(option),
                            value: option,
                            groupValue: selectedOptions[docId],
                            onChanged: (value) {
                              setState(() {
                                selectedOptions[docId] = value;
                              });
                            },
                          );
                        }).toList(),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _deletePoll(docId),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _deletePoll(String docId) async {
    try {
      await FirebaseFirestore.instance.collection('polls').doc(docId).delete();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Poll deleted successfully!')),
      );
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting poll: $error')),
      );
    }
  }
}
