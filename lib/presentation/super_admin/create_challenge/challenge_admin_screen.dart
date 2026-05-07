import 'package:flutter/material.dart';
import 'package:gitfit_admin/presentation/super_admin/create_challenge/challenge_list_screen.dart';
import 'package:gitfit_admin/presentation/super_admin/create_challenge/ChallengeProvider/create_challenge_provider.dart';
import 'package:provider/provider.dart';

final List<String> fortyDayChallenge = [
  "Record a commitment video (why you’re joining).",
  "Place a water jug near you – commit to refilling it twice.",
  "Add one extra fruit to your meals.",
  "Reorganize one pantry shelf (clear processed snacks).",
  "Take 5 minutes for visualization of your ideal self.",
  "Log your sleep start & wake time.",

  "End week with a gratitude list (3 things).",
  "Go to bed 15 minutes earlier.",
  "Add one extra vegetable to your meals.",
  "Spend 2 minutes on deep breath work (inhale 4, hold 4, exhale 6).",
  "Swap one drink/snack for a healthier option.",
  "Declutter one fridge shelf (make healthy foods visible).",
  "Walk 5–10 minutes after a meal.",
  
  "Record a check-in video: “How I feel after 2 weeks.”",

  "Log all meals today in the app.",
  "Add 5 more minutes to yesterday’s walk.",
  "Prep a fruit or veggie snack for tomorrow.",
  "Journal one line about your mood.",
  "Try a 5-min guided meditation (audio/video).",
  "Tidy a kitchen counter for fresh produce display.",
  "Celebrate win: share a photo of your healthiest meal this week.",
  "Drink a full glass of water before each meal.",
  "Add stretching for 5 minutes before bed.",
  "Log sleep & meals again.",
  "Invite a family member/friend to join one action with you.",
  "Walk outside for 15 minutes, no phone.",
  "Declutter a cabinet or snack drawer.",
  "Record a progress video: “Here’s what’s changed for me.”",
  "Do a breath + stretch + water combo in the morning.",
  "Replace one heavy meal with a plant-based option.",
  "Go to bed 30 minutes earlier than normal.",
  "Add color to your plate: at least 3 colors of plants.",
  "Write down a new affirmation and repeat it 5x.",
  "Share your step count (goal: +500 over last week).",
  "Declutter one non-food area (mental clarity from physical space).",
  "Log all meals & sleep again.",
  "Spend 10 minutes visualizing your next 40 days.",
  "Walk 20 minutes + do 2 mins breathwork after.",
  "Make a fruit/veggie dish and share photo.",
  "Record your final reflection video: “This is what I learned and how I’ve grown.”"
];

class ChallengeAdminScreen extends StatelessWidget {
  const ChallengeAdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ChallengeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin - Create Challenge"),
        elevation: 2,
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ChallengeListScreen(),
                ),
              );
            },
            icon: const Icon(Icons.list_alt),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Card(
          elevation: 4,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Challenge Details",
                    style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 10),
                TextField(
                  controller: provider.titleController,
                  decoration: const InputDecoration(
                    labelText: "Challenge Title",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: provider.descController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: "Challenge Description",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),

                // 🔹 Challenge Type Dropdown
                DropdownButtonFormField<String>(
                  value: provider.challengeType,
                  decoration: const InputDecoration(
                    labelText: "Challenge Type",
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: "Lose", child: Text("Weight Loss")),
                    DropdownMenuItem(value: "Gain", child: Text("Weight Gain")),
                  ],
                  onChanged: (value) {
                    provider.setChallengeType(value!);
                  },
                ),

                const SizedBox(height: 15),

                TextField(
                  controller: provider.daysController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Total Days (e.g. 40)",
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => provider.generateTaskFields(),
                ),

                const SizedBox(height: 20),

                if (provider.taskControllers.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Select Tasks for Each Day",
                          style: Theme.of(context).textTheme.headlineMedium),
                      const SizedBox(height: 10),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: provider.taskControllers.length,
                        itemBuilder: (context, index) {
                          return TaskDropdown(
                            index: index,
                            selectedTask: provider.taskControllers[index].text,
                            onChanged: (value) {
                              provider.taskControllers[index].text = value!;
                            },
                          );
                        },
                      ),
                    ],
                  ),

                const SizedBox(height: 30),
                Center(
                  child: ElevatedButton.icon(
                    icon: provider.isSaving
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Icon(Icons.save),
                    label: Text(
                      provider.isSaving ? "Saving..." : "Save Challenge",
                    ),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 30, vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: const TextStyle(fontSize: 16),
                    ),
                    onPressed: provider.isSaving
                        ? null
                        : () => provider.saveChallenge(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class TaskDropdown extends StatelessWidget {
  final int index;
  final String? selectedTask;
  final ValueChanged<String?> onChanged;

  const TaskDropdown({
    super.key,
    required this.index,
    required this.selectedTask,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: DropdownButtonFormField<String>(
        value: selectedTask?.isEmpty ?? true ? null : selectedTask,
        items: fortyDayChallenge
            .map((task) => DropdownMenuItem(
                  value: task,
                  child: Text(
                    task,
                    style: const TextStyle(fontSize: 14),
                  ),
                ))
            .toList(),
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: "Day ${index + 1} Task",
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          prefixIcon: const Icon(Icons.check_circle_outline),
        ),
      ),
    );
  }
}


// final List<String> fortyDayChallenge = [
//   // Week 1: Awareness
//   "Record a commitment video (why you’re joining).",
//   "Place a water jug near you – commit to refilling it twice.",
//   "Add one extra fruit to your meals.",
//   "Reorganize one pantry shelf (clear processed snacks).",
//   "Take 5 minutes for visualization of your ideal self.",
//   "Log your sleep start & wake time.",
//   "End week with a gratitude list (3 things).",

//   // Week 2: Energy & Environment
//   "Go to bed 15 minutes earlier.",
//   "Add one extra vegetable to your meals.",
//   "Spend 2 minutes on deep breath work (inhale 4, hold 4, exhale 6).",
//   "Swap one drink/snack for a healthier option.",
//   "Declutter one fridge shelf (make healthy foods visible).",
//   "Walk 5–10 minutes after a meal.",
//   "Record a check-in video: “How I feel after 2 weeks.”",

//   // Week 3: Habits & Mindset
//   "Log all meals today in the app.",
//   "Add 5 more minutes to yesterday’s walk.",
//   "Prep a fruit or veggie snack for tomorrow.",
//   "Journal one line about your mood.",
//   "Try a 5-min guided meditation (audio/video).",
//   "Tidy a kitchen counter for fresh produce display.",
//   "Celebrate win: share a photo of your healthiest meal this week.",

//   // Week 4: Building Streaks
//   "Drink a full glass of water before each meal.",
//   "Add stretching for 5 minutes before bed.",
//   "Log sleep & meals again.",
//   "Invite a family member/friend to join one action with you.",
//   "Walk outside for 15 minutes, no phone.",
//   "Declutter a cabinet or snack drawer.",
//   "Record a progress video: “Here’s what’s changed for me.”",

//   // Week 5: Level Up
//   "Do a breath + stretch + water combo in the morning.",
//   "Replace one heavy meal with a plant-based option.",
//   "Go to bed 30 minutes earlier than normal.",
//   "Add color to your plate: at least 3 colors of plants.",
//   "Write down a new affirmation and repeat it 5x.",
//   "Share your step count (goal: +500 over last week).",
//   "Declutter one non-food area (mental clarity from physical space).",

//   // Week 6: Integration & Celebration
//   "Log all meals & sleep again.",
//   "Spend 10 minutes visualizing your next 40 days.",
//   "Walk 20 minutes + do 2 mins breathwork after.",
//   "Make a fruit/veggie dish and share photo.",
//   "Record your final reflection video: “This is what I learned and how I’ve grown.”"
// ];
