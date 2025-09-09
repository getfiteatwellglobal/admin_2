import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/create_polls/create_polls_cubit.dart';

class CreatePollScreen extends StatefulWidget {
  CreatePollScreen({super.key});

  @override
  State<CreatePollScreen> createState() => _CreatePollScreenState();
}

class _CreatePollScreenState extends State<CreatePollScreen> {
  final TextEditingController _questionController = TextEditingController();

  final TextEditingController _optionsController = TextEditingController();

  List<Map<String, dynamic>> myGroups = [];
  List<Map<String, String>> joinedGroupIds = [];

  bool isLoadingGroups = true;

  final List<Map<String, String>> categories = [
    {"id": "user", "name": "User"},
    {"id": "host", "name": "Host"},
    {"id": "judge", "name": "Judge"},
    {"id": "coach", "name": "Coach"},
    {"id": "instructor", "name": "Instructor"},
    {"id": "practitioner", "name": "Practitioner"},
  ];

  final ValueNotifier<String?> selectedGroup = ValueNotifier<String?>(null);
  final ValueNotifier<String?> selectedCategory = ValueNotifier<String?>(null);
  final ValueNotifier<String?> selectedCategoryName = ValueNotifier<String?>(null);

  @override
  void initState() {
    super.initState();
    fetchGroups();
  }

  Future<void> fetchGroups() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final joinedSnapshot = await FirebaseFirestore.instance
          .collectionGroup('joinedUsers')
          .where('userId', isEqualTo: user.uid)
          .get();

      List<Map<String, String>> groups = [];

      for (final doc in joinedSnapshot.docs) {
        final groupRef = doc.reference.parent.parent; // parent of 'joinedUsers'
        if (groupRef != null) {
          final groupDoc = await groupRef.get();
          final groupData = groupDoc.data();

          if (groupData != null && groupData['groupName'] != null) {
            groups.add({
              "id": groupDoc.id,
              "groupName": groupData['groupName'].toString(),
            });
          }
        }
      }

      setState(() {
        joinedGroupIds = groups;
        isLoadingGroups = false;
      });
    } catch (e) {
      print("Error fetching groups: $e");
      setState(() {
        isLoadingGroups = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CreatePollCubit(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Create Daily Poll"),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: BlocConsumer<CreatePollCubit, CreatePollState>(
            listener: (context, state) {
              if (state is CreatePollSuccess) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(state.message)),
                );
              } else if (state is CreatePollError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(state.error)),
                );
              }
            },
            builder: (context, state) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Select Group:"),
                  isLoadingGroups
                      ? const CircularProgressIndicator()
                      : ValueListenableBuilder<String?>(
                    valueListenable: selectedGroup,
                    builder: (_, selected, __) {
                      return DropdownButton<String>(
                        isExpanded: true,
                        value: selected,
                        hint: const Text("Choose Group"),
                        items: joinedGroupIds.map((group) {
                          return DropdownMenuItem(
                            value: group['id'],
                            child: Text(group['groupName']!),
                          );
                        }).toList(),
                        onChanged: (value) {
                          selectedGroup.value = value;
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  const Text("Select Category:"),
                  ValueListenableBuilder<String?>(
                    valueListenable: selectedCategory,
                    builder: (_, selected, __) {
                      return DropdownButton<String>(
                        isExpanded: true,
                        value: selected,
                        hint: const Text("Choose Category"),
                        items: categories.map((cat) {
                          return DropdownMenuItem(
                            value: cat['id'],
                            child: Text(cat['name']!),
                          );
                        }).toList(),
                        onChanged: (value) {
                          final cat =
                              categories.firstWhere((c) => c['id'] == value);
                          selectedCategory.value = cat['id'];
                          selectedCategoryName.value = cat['name'];
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _questionController,
                    decoration: const InputDecoration(
                      labelText: "Poll Question",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _optionsController,
                    decoration: const InputDecoration(
                      labelText: "Options (comma separated)",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: state is CreatePollLoading
                          ? null
                          : () {
                              final groupId = selectedGroup.value;
                              final catId = selectedCategory.value;
                              final catName = selectedCategoryName.value;
                              final question = _questionController.text.trim();
                              final options = _optionsController.text
                                  .split(',')
                                  .map((e) => e.trim())
                                  .where((e) => e.isNotEmpty)
                                  .toList();

                              if (catId == null ||
                                  question.isEmpty ||
                                  options.length < 2) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                        "Please complete all fields with at least 2 options."),
                                  ),
                                );
                                return;
                              }

                              context
                                  .read<CreatePollCubit>()
                                  .createOrUpdatePoll(
                                    groupId: groupId ?? "",
                                    categoryId: catId,
                                    categoryName: catName ?? catId,
                                    question: question,
                                    options: options,
                                  );
                            },
                      child: state is CreatePollLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text("Create Poll"),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
