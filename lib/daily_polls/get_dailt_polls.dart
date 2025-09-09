import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../cubits/create_polls/get_daily_polls_cubit.dart';


class DailyPollScreen extends StatelessWidget {
  const DailyPollScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DailyPollCubit(),
      child: Scaffold(
        appBar: AppBar(title: const Text("Daily Poll")),
        body: BlocBuilder<DailyPollCubit, DailyPollState>(
          builder: (context, state) {
            final cubit = context.read<DailyPollCubit>();
            return StreamBuilder<DocumentSnapshot>(
              stream: cubit.getTodayPollStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || !snapshot.data!.exists) {
                  return const Center(child: Text("No poll available today."));
                }

                final pollDoc = snapshot.data!;
                final data = pollDoc.data() as Map<String, dynamic>;
                final question = data['question'] ?? "";
                final options = List<String>.from(data['options'] ?? []);
                final votes = List<int>.from(data['votes'] ?? []);
                final totalVotes = data['totalVotes'] ?? 0;

                return Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("🗳️ $question",
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      ...List.generate(options.length, (index) {
                        final voteCount =
                            votes.length > index ? votes[index] : 0;
                        final percentage = totalVotes > 0
                            ? (voteCount / totalVotes * 100).toStringAsFixed(1)
                            : "0";
                        final votedUsers =
                            List<String>.from(data['votedUsers'] ?? []);
                        final hasVoted = votedUsers.contains(
                            FirebaseAuth.instance.currentUser?.uid ?? "");

                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          child: ListTile(
                            title: Text(options[index]),
                            subtitle: Text("Votes: $voteCount ($percentage%)"),
                            trailing: ElevatedButton(
                              onPressed: hasVoted
                                  ? null
                                  : () async {
                                      try {
                                        await cubit.submitVote(
                                          userId: FirebaseAuth
                                              .instance.currentUser!.uid,
                                          pollId: pollDoc.id,
                                          selectedIndex: index,
                                        );
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            content: Text("Vote submitted!"),
                                          ),
                                        );
                                      } catch (e) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                                "Error submitting vote: $e"),
                                          ),
                                        );
                                      }
                                    },
                              child: Text(hasVoted ? "Voted" : "Vote"),
                            ),
                          ),
                        );
                      }),
                      const Divider(height: 30),
                      Text("🔢 Total Votes: $totalVotes",
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w600)),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
