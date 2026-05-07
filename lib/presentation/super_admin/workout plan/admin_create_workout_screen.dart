import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

// ─────────────────────────── Data Models ───────────────────────────

class WorkoutExercise {
  String bodyPart;
  String exerciseName;
  int sets;
  int reps;
  String weight;
  String notes;

  WorkoutExercise({
    this.bodyPart = '',
    this.exerciseName = '',
    this.sets = 3,
    this.reps = 10,
    this.weight = '',
    this.notes = '',
  });

  Map<String, Object> toMap() => <String, Object>{
        'bodyPart': bodyPart,
        'exerciseName': exerciseName,
        'sets': sets,
        'reps': reps,
        'weight': weight,
        'notes': notes,
      };

  factory WorkoutExercise.fromMap(Map<String, dynamic> map) => WorkoutExercise(
        bodyPart: map['bodyPart'] ?? '',
        exerciseName: map['exerciseName'] ?? '',
        sets: (map['sets'] is int)
            ? map['sets']
            : int.tryParse(map['sets']?.toString() ?? '') ?? 3,
        reps: (map['reps'] is int)
            ? map['reps']
            : int.tryParse(map['reps']?.toString() ?? '') ?? 10,
        weight: map['weight'] ?? '',
        notes: map['notes'] ?? '',
      );
}

class WorkoutDay {
  String dayLabel;
  List<WorkoutExercise> exercises;

  WorkoutDay({
    required this.dayLabel,
    List<WorkoutExercise>? exercises,
  }) : exercises = exercises ?? [];

  Map<String, Object> toMap() => <String, Object>{
        'dayLabel': dayLabel,
        'exercises': exercises.map((e) => e.toMap()).toList(),
      };

  factory WorkoutDay.fromMap(Map<String, dynamic> map) => WorkoutDay(
        dayLabel: map['dayLabel'] ?? '',
        exercises: (map['exercises'] as List? ?? [])
            .map((e) => WorkoutExercise.fromMap(Map<String, dynamic>.from(e)))
            .toList(),
      );
}

class WorkoutPlan {
  String? id;
  String name;
  String description;
  String difficulty;
  int durationWeeks;
  bool isPremium;
  double price;
  int coinValue;
  List<WorkoutDay> days;
  Timestamp? createdAt;

  WorkoutPlan({
    this.id,
    this.name = '',
    this.description = '',
    this.difficulty = 'Beginner',
    this.durationWeeks = 4,
    this.isPremium = false,
    this.price = 0.0,
    this.coinValue = 0,
    List<WorkoutDay>? days,
    this.createdAt,
  }) : days = days ?? [];

  Map<String, Object> toMap() => <String, Object>{
        'name': name,
        'description': description,
        'difficulty': difficulty,
        'durationWeeks': durationWeeks,
        'isPremium': isPremium,
        'price': price,
        'coinValue': coinValue,
        'days': days.map((d) => d.toMap()).toList(),
        'createdAt': createdAt ?? FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

  factory WorkoutPlan.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return WorkoutPlan(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      difficulty: data['difficulty'] ?? 'Beginner',
      durationWeeks: data['durationWeeks'] ?? 4,
      isPremium: data['isPremium'] ?? false,
      price: (data['price'] ?? 0.0).toDouble(),
      coinValue: data['coinValue'] ?? 0,
      days: (data['days'] as List? ?? [])
          .map((d) => WorkoutDay.fromMap(Map<String, dynamic>.from(d)))
          .toList(),
      createdAt: data['createdAt'],
    );
  }
}

// ─────────────────────────── Preset Templates ───────────────────────────

class _WorkoutPresets {
  static final List<WorkoutPlan> all = [
    WorkoutPlan(
      name: 'Abs & Core Blast',
      description:
          '3-day core-focused plan targeting abs, obliques, and lower back.',
      difficulty: 'Beginner',
      durationWeeks: 4,
      days: [
        WorkoutDay(dayLabel: 'Day 1 – Core Foundation', exercises: [
          WorkoutExercise(
              bodyPart: 'Core',
              exerciseName: 'Crunches',
              sets: 3,
              reps: 15,
              weight: 'BW'),
          WorkoutExercise(
              bodyPart: 'Core',
              exerciseName: 'Plank',
              sets: 3,
              reps: 30,
              weight: 'BW',
              notes: '30 sec hold'),
          WorkoutExercise(
              bodyPart: 'Core',
              exerciseName: 'Leg Raises',
              sets: 3,
              reps: 12,
              weight: 'BW'),
          WorkoutExercise(
              bodyPart: 'Core',
              exerciseName: 'Mountain Climbers',
              sets: 3,
              reps: 20,
              weight: 'BW'),
        ]),
        WorkoutDay(dayLabel: 'Day 2 – Obliques & Stability', exercises: [
          WorkoutExercise(
              bodyPart: 'Core',
              exerciseName: 'Russian Twists',
              sets: 3,
              reps: 20,
              weight: 'BW'),
          WorkoutExercise(
              bodyPart: 'Core',
              exerciseName: 'Bicycle Crunches',
              sets: 3,
              reps: 15,
              weight: 'BW'),
          WorkoutExercise(
              bodyPart: 'Core',
              exerciseName: 'Side Plank',
              sets: 3,
              reps: 20,
              weight: 'BW',
              notes: '20 sec each side'),
          WorkoutExercise(
              bodyPart: 'Core',
              exerciseName: 'Flutter Kicks',
              sets: 3,
              reps: 20,
              weight: 'BW'),
        ]),
        WorkoutDay(dayLabel: 'Day 3 – Full Core Burn', exercises: [
          WorkoutExercise(
              bodyPart: 'Core',
              exerciseName: 'V-Ups',
              sets: 4,
              reps: 12,
              weight: 'BW'),
          WorkoutExercise(
              bodyPart: 'Core',
              exerciseName: 'Hollow Body Hold',
              sets: 3,
              reps: 20,
              weight: 'BW',
              notes: '20 sec hold'),
          WorkoutExercise(
              bodyPart: 'Core',
              exerciseName: 'Ab Wheel Rollouts',
              sets: 3,
              reps: 10,
              weight: 'BW'),
          WorkoutExercise(
              bodyPart: 'Core',
              exerciseName: 'Dead Bug',
              sets: 3,
              reps: 12,
              weight: 'BW'),
        ]),
      ],
    ),
    WorkoutPlan(
      name: 'Leg Day Power',
      description:
          '3-day lower body plan targeting quads, hamstrings, glutes, and calves.',
      difficulty: 'Intermediate',
      durationWeeks: 4,
      days: [
        WorkoutDay(dayLabel: 'Day 1 – Quad Focus', exercises: [
          WorkoutExercise(
              bodyPart: 'Legs',
              exerciseName: 'Barbell Squat',
              sets: 4,
              reps: 10,
              weight: '60 kg'),
          WorkoutExercise(
              bodyPart: 'Legs',
              exerciseName: 'Leg Press',
              sets: 3,
              reps: 12,
              weight: '80 kg'),
          WorkoutExercise(
              bodyPart: 'Legs',
              exerciseName: 'Lunges',
              sets: 3,
              reps: 12,
              weight: '20 kg'),
          WorkoutExercise(
              bodyPart: 'Legs',
              exerciseName: 'Leg Extension',
              sets: 3,
              reps: 15,
              weight: '40 kg'),
        ]),
        WorkoutDay(dayLabel: 'Day 2 – Posterior Chain', exercises: [
          WorkoutExercise(
              bodyPart: 'Legs',
              exerciseName: 'Romanian Deadlift',
              sets: 4,
              reps: 10,
              weight: '60 kg'),
          WorkoutExercise(
              bodyPart: 'Legs',
              exerciseName: 'Leg Curl',
              sets: 3,
              reps: 12,
              weight: '35 kg'),
          WorkoutExercise(
              bodyPart: 'Legs',
              exerciseName: 'Glute Bridge',
              sets: 3,
              reps: 15,
              weight: 'BW'),
          WorkoutExercise(
              bodyPart: 'Legs',
              exerciseName: 'Calf Raises',
              sets: 4,
              reps: 20,
              weight: 'BW'),
        ]),
        WorkoutDay(dayLabel: 'Day 3 – Full Legs', exercises: [
          WorkoutExercise(
              bodyPart: 'Legs',
              exerciseName: 'Front Squat',
              sets: 4,
              reps: 8,
              weight: '50 kg'),
          WorkoutExercise(
              bodyPart: 'Legs',
              exerciseName: 'Step-Ups',
              sets: 3,
              reps: 12,
              weight: '10 kg'),
          WorkoutExercise(
              bodyPart: 'Legs',
              exerciseName: 'Sumo Squat',
              sets: 3,
              reps: 12,
              weight: '30 kg'),
          WorkoutExercise(
              bodyPart: 'Legs',
              exerciseName: 'Seated Calf Raises',
              sets: 4,
              reps: 20,
              weight: '20 kg'),
        ]),
      ],
    ),
    WorkoutPlan(
      name: 'Chest & Arms Builder',
      description:
          'Upper body plan alternating chest, biceps, and triceps for maximum pump.',
      difficulty: 'Intermediate',
      durationWeeks: 6,
      days: [
        WorkoutDay(dayLabel: 'Day 1 – Chest', exercises: [
          WorkoutExercise(
              bodyPart: 'Chest',
              exerciseName: 'Barbell Bench Press',
              sets: 4,
              reps: 10,
              weight: '60 kg'),
          WorkoutExercise(
              bodyPart: 'Chest',
              exerciseName: 'Incline Dumbbell Press',
              sets: 3,
              reps: 12,
              weight: '20 kg'),
          WorkoutExercise(
              bodyPart: 'Chest',
              exerciseName: 'Chest Fly',
              sets: 3,
              reps: 12,
              weight: '15 kg'),
          WorkoutExercise(
              bodyPart: 'Chest',
              exerciseName: 'Push-Ups',
              sets: 3,
              reps: 15,
              weight: 'BW'),
        ]),
        WorkoutDay(dayLabel: 'Day 2 – Biceps & Triceps', exercises: [
          WorkoutExercise(
              bodyPart: 'Arms',
              exerciseName: 'Barbell Curl',
              sets: 4,
              reps: 10,
              weight: '25 kg'),
          WorkoutExercise(
              bodyPart: 'Arms',
              exerciseName: 'Hammer Curls',
              sets: 3,
              reps: 12,
              weight: '12 kg'),
          WorkoutExercise(
              bodyPart: 'Arms',
              exerciseName: 'Tricep Dips',
              sets: 3,
              reps: 12,
              weight: 'BW'),
          WorkoutExercise(
              bodyPart: 'Arms',
              exerciseName: 'Skull Crushers',
              sets: 3,
              reps: 12,
              weight: '20 kg'),
        ]),
        WorkoutDay(dayLabel: 'Day 3 – Chest & Arms Combo', exercises: [
          WorkoutExercise(
              bodyPart: 'Chest',
              exerciseName: 'Cable Crossover',
              sets: 3,
              reps: 15,
              weight: '10 kg'),
          WorkoutExercise(
              bodyPart: 'Arms',
              exerciseName: 'Preacher Curl',
              sets: 3,
              reps: 10,
              weight: '15 kg'),
          WorkoutExercise(
              bodyPart: 'Arms',
              exerciseName: 'Tricep Pushdown',
              sets: 3,
              reps: 12,
              weight: '15 kg'),
          WorkoutExercise(
              bodyPart: 'Chest',
              exerciseName: 'Decline Push-Ups',
              sets: 3,
              reps: 15,
              weight: 'BW'),
        ]),
      ],
    ),
    WorkoutPlan(
      name: 'Back & Shoulders',
      description:
          'V-taper builder targeting lats, traps, rhomboids, and all three deltoid heads.',
      difficulty: 'Intermediate',
      durationWeeks: 4,
      days: [
        WorkoutDay(dayLabel: 'Day 1 – Back Width', exercises: [
          WorkoutExercise(
              bodyPart: 'Back',
              exerciseName: 'Pull-Ups',
              sets: 4,
              reps: 8,
              weight: 'BW'),
          WorkoutExercise(
              bodyPart: 'Back',
              exerciseName: 'Lat Pulldown',
              sets: 3,
              reps: 12,
              weight: '50 kg'),
          WorkoutExercise(
              bodyPart: 'Back',
              exerciseName: 'Seated Cable Row',
              sets: 3,
              reps: 12,
              weight: '45 kg'),
          WorkoutExercise(
              bodyPart: 'Back',
              exerciseName: 'Dumbbell Row',
              sets: 3,
              reps: 10,
              weight: '20 kg'),
        ]),
        WorkoutDay(dayLabel: 'Day 2 – Shoulders', exercises: [
          WorkoutExercise(
              bodyPart: 'Shoulders',
              exerciseName: 'Overhead Press',
              sets: 4,
              reps: 10,
              weight: '40 kg'),
          WorkoutExercise(
              bodyPart: 'Shoulders',
              exerciseName: 'Lateral Raises',
              sets: 3,
              reps: 15,
              weight: '8 kg'),
          WorkoutExercise(
              bodyPart: 'Shoulders',
              exerciseName: 'Front Raises',
              sets: 3,
              reps: 12,
              weight: '8 kg'),
          WorkoutExercise(
              bodyPart: 'Shoulders',
              exerciseName: 'Face Pulls',
              sets: 3,
              reps: 15,
              weight: '15 kg'),
        ]),
        WorkoutDay(dayLabel: 'Day 3 – Back Thickness', exercises: [
          WorkoutExercise(
              bodyPart: 'Back',
              exerciseName: 'Barbell Row',
              sets: 4,
              reps: 8,
              weight: '60 kg'),
          WorkoutExercise(
              bodyPart: 'Back',
              exerciseName: 'T-Bar Row',
              sets: 3,
              reps: 10,
              weight: '40 kg'),
          WorkoutExercise(
              bodyPart: 'Back',
              exerciseName: 'Deadlift',
              sets: 3,
              reps: 6,
              weight: '80 kg'),
          WorkoutExercise(
              bodyPart: 'Shoulders',
              exerciseName: 'Arnold Press',
              sets: 3,
              reps: 12,
              weight: '12 kg'),
        ]),
      ],
    ),
    WorkoutPlan(
      name: 'Full Body Beginner',
      description:
          'Perfect for beginners — 3 full-body sessions per week with fundamental movements.',
      difficulty: 'Beginner',
      durationWeeks: 6,
      days: [
        WorkoutDay(dayLabel: 'Day 1 – Full Body A', exercises: [
          WorkoutExercise(
              bodyPart: 'Legs',
              exerciseName: 'Bodyweight Squat',
              sets: 3,
              reps: 15,
              weight: 'BW'),
          WorkoutExercise(
              bodyPart: 'Chest',
              exerciseName: 'Push-Ups',
              sets: 3,
              reps: 10,
              weight: 'BW'),
          WorkoutExercise(
              bodyPart: 'Back',
              exerciseName: 'Dumbbell Row',
              sets: 3,
              reps: 10,
              weight: '10 kg'),
          WorkoutExercise(
              bodyPart: 'Core',
              exerciseName: 'Plank',
              sets: 3,
              reps: 20,
              weight: 'BW',
              notes: '20 sec hold'),
        ]),
        WorkoutDay(dayLabel: 'Day 2 – Full Body B', exercises: [
          WorkoutExercise(
              bodyPart: 'Legs',
              exerciseName: 'Lunges',
              sets: 3,
              reps: 10,
              weight: 'BW'),
          WorkoutExercise(
              bodyPart: 'Shoulders',
              exerciseName: 'Dumbbell Shoulder Press',
              sets: 3,
              reps: 10,
              weight: '8 kg'),
          WorkoutExercise(
              bodyPart: 'Back',
              exerciseName: 'Lat Pulldown',
              sets: 3,
              reps: 12,
              weight: '30 kg'),
          WorkoutExercise(
              bodyPart: 'Core',
              exerciseName: 'Crunches',
              sets: 3,
              reps: 15,
              weight: 'BW'),
        ]),
        WorkoutDay(dayLabel: 'Day 3 – Full Body C', exercises: [
          WorkoutExercise(
              bodyPart: 'Legs',
              exerciseName: 'Glute Bridge',
              sets: 3,
              reps: 15,
              weight: 'BW'),
          WorkoutExercise(
              bodyPart: 'Chest',
              exerciseName: 'Incline Push-Ups',
              sets: 3,
              reps: 12,
              weight: 'BW'),
          WorkoutExercise(
              bodyPart: 'Arms',
              exerciseName: 'Dumbbell Curl',
              sets: 3,
              reps: 12,
              weight: '8 kg'),
          WorkoutExercise(
              bodyPart: 'Core',
              exerciseName: 'Leg Raises',
              sets: 3,
              reps: 12,
              weight: 'BW'),
        ]),
      ],
    ),
    WorkoutPlan(
      name: 'HIIT Circuit',
      description:
          'High-intensity interval training — short rest, max effort. Burns fat fast.',
      difficulty: 'Advanced',
      durationWeeks: 4,
      days: [
        WorkoutDay(dayLabel: 'Day 1 – Upper HIIT', exercises: [
          WorkoutExercise(
              bodyPart: 'Chest',
              exerciseName: 'Explosive Push-Ups',
              sets: 4,
              reps: 12,
              weight: 'BW',
              notes: '20s on, 10s rest'),
          WorkoutExercise(
              bodyPart: 'Back',
              exerciseName: 'Renegade Row',
              sets: 4,
              reps: 10,
              weight: '15 kg',
              notes: '20s on, 10s rest'),
          WorkoutExercise(
              bodyPart: 'Shoulders',
              exerciseName: 'Dumbbell Thruster',
              sets: 4,
              reps: 12,
              weight: '12 kg',
              notes: '20s on, 10s rest'),
          WorkoutExercise(
              bodyPart: 'Core',
              exerciseName: 'Mountain Climbers',
              sets: 4,
              reps: 20,
              weight: 'BW',
              notes: '20s on, 10s rest'),
        ]),
        WorkoutDay(dayLabel: 'Day 2 – Lower HIIT', exercises: [
          WorkoutExercise(
              bodyPart: 'Legs',
              exerciseName: 'Jump Squats',
              sets: 4,
              reps: 15,
              weight: 'BW',
              notes: '20s on, 10s rest'),
          WorkoutExercise(
              bodyPart: 'Legs',
              exerciseName: 'Jumping Lunges',
              sets: 4,
              reps: 12,
              weight: 'BW',
              notes: '20s on, 10s rest'),
          WorkoutExercise(
              bodyPart: 'Legs',
              exerciseName: 'Broad Jumps',
              sets: 4,
              reps: 8,
              weight: 'BW',
              notes: '20s on, 10s rest'),
          WorkoutExercise(
              bodyPart: 'Core',
              exerciseName: 'Burpees',
              sets: 4,
              reps: 10,
              weight: 'BW',
              notes: '20s on, 10s rest'),
        ]),
        WorkoutDay(dayLabel: 'Day 3 – Full Body HIIT', exercises: [
          WorkoutExercise(
              bodyPart: 'Full Body',
              exerciseName: 'Burpees',
              sets: 4,
              reps: 10,
              weight: 'BW',
              notes: '20s on, 10s rest'),
          WorkoutExercise(
              bodyPart: 'Full Body',
              exerciseName: 'Box Jumps',
              sets: 4,
              reps: 10,
              weight: 'BW',
              notes: '20s on, 10s rest'),
          WorkoutExercise(
              bodyPart: 'Core',
              exerciseName: 'Battle Ropes',
              sets: 4,
              reps: 20,
              weight: 'BW',
              notes: '20s on, 10s rest'),
          WorkoutExercise(
              bodyPart: 'Full Body',
              exerciseName: 'Kettlebell Swing',
              sets: 4,
              reps: 15,
              weight: '16 kg',
              notes: '20s on, 10s rest'),
        ]),
      ],
    ),
  ];
}

// ─────────────────────────── Main List Screen ───────────────────────────

class AdminCreateWorkoutScreen extends StatelessWidget {
  const AdminCreateWorkoutScreen({super.key});

  Future<void> _seedStarterTemplates(BuildContext context) async {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final collection = FirebaseFirestore.instance.collection('workoutPlans');
    final existingSnapshot = await collection.get();
    final existingNames = existingSnapshot.docs
        .map(
          (doc) => ((doc.data()['name'] ?? '') as String).trim().toLowerCase(),
        )
        .toSet();

    final batch = FirebaseFirestore.instance.batch();
    var createdCount = 0;

    for (final preset in _WorkoutPresets.all) {
      final normalizedName = preset.name.trim().toLowerCase();
      if (existingNames.contains(normalizedName)) {
        continue;
      }

      final docRef = collection.doc();
      batch.set(docRef, {
        ...preset.toMap(),
        'isStarterTemplate': true,
      });
      createdCount++;
    }

    if (createdCount == 0) {
      scaffoldMessenger.showSnackBar(
        const SnackBar(
          content: Text('Starter templates already exist.'),
        ),
      );
      return;
    }

    await batch.commit();

    scaffoldMessenger.showSnackBar(
      SnackBar(
        content: Text('$createdCount starter workout templates added.'),
      ),
    );
  }

  Future<void> _showPresetPicker(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Preset Workout Templates',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Start from a reusable template for abs, legs, chest, arms, and more.',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 16),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: _WorkoutPresets.all.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final preset = _WorkoutPresets.all[index];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor:
                              const Color(0xFF76B927).withOpacity(0.12),
                          foregroundColor: const Color(0xFF76B927),
                          child: const Icon(Icons.fitness_center),
                        ),
                        title: Text(
                          preset.name,
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          preset.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(fontSize: 12),
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.pop(sheetContext);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => WorkoutPlanFormScreen(
                                presetPlan: preset,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _deletePlan(BuildContext context, String id) async {
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Delete Plan?'),
            content: const Text(
                'This will permanently delete this workout plan template.'),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel')),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                onPressed: () => Navigator.pop(context, true),
                child:
                    const Text('Delete', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ) ??
        false;

    if (confirmed) {
      await FirebaseFirestore.instance
          .collection('workoutPlans')
          .doc(id)
          .delete();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text('Workout Plans',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
        actions: [
          TextButton.icon(
            onPressed: () => _seedStarterTemplates(context),
            icon: const Icon(Icons.library_add, size: 18),
            label: Text(
              'Add Starters',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          FloatingActionButton.extended(
            heroTag: 'preset_workout_template',
            onPressed: () => _showPresetPicker(context),
            icon: const Icon(Icons.auto_awesome),
            label: Text('Use Preset', style: GoogleFonts.poppins()),
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFF76B927),
          ),
          const SizedBox(height: 10),
          FloatingActionButton.extended(
            heroTag: 'create_workout_plan',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const WorkoutPlanFormScreen(),
              ),
            ),
            icon: const Icon(Icons.add),
            label: Text('Create Plan', style: GoogleFonts.poppins()),
            backgroundColor: const Color(0xFF76B927),
            foregroundColor: Colors.white,
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('workoutPlans')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.fitness_center, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text('No workout plans yet',
                      style: GoogleFonts.poppins(
                          fontSize: 18, color: Colors.grey[600])),
                  const SizedBox(height: 8),
                  Text('Tap "Add Starters" or "Create Plan" to begin',
                      style: GoogleFonts.poppins(color: Colors.grey[400])),
                ],
              ),
            );
          }
          final plans =
              snapshot.data!.docs.map((d) => WorkoutPlan.fromDoc(d)).toList();
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
            itemCount: plans.length,
            itemBuilder: (context, i) => _PlanCard(
              plan: plans[i],
              onEdit: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) =>
                        WorkoutPlanFormScreen(existingPlan: plans[i])),
              ),
              onDelete: () => _deletePlan(context, plans[i].id!),
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────── Plan Card ───────────────────────────

class _PlanCard extends StatelessWidget {
  final WorkoutPlan plan;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _PlanCard(
      {required this.plan, required this.onEdit, required this.onDelete});

  Color _difficultyColor(String d) {
    switch (d) {
      case 'Beginner':
        return Colors.green;
      case 'Intermediate':
        return Colors.orange;
      case 'Advanced':
        return Colors.red;
      default:
        return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(plan.name,
                      style: GoogleFonts.poppins(
                          fontSize: 17, fontWeight: FontWeight.w600)),
                ),
                if (plan.isPremium)
                  Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFD700),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star, size: 14, color: Colors.black87),
                        const SizedBox(width: 4),
                        Text('Premium',
                            style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87)),
                      ],
                    ),
                  ),
                IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blueGrey),
                    onPressed: onEdit,
                    tooltip: 'Edit Plan'),
                IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: onDelete,
                    tooltip: 'Delete Plan'),
              ],
            ),
            if (plan.description.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(plan.description,
                  style: GoogleFonts.poppins(
                      color: Colors.grey[600], fontSize: 13),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _InfoChip(
                    icon: Icons.bar_chart,
                    label: plan.difficulty,
                    color: _difficultyColor(plan.difficulty)),
                _InfoChip(
                    icon: Icons.calendar_today,
                    label:
                        '${plan.durationWeeks} week${plan.durationWeeks != 1 ? 's' : ''}',
                    color: Colors.indigo),
                _InfoChip(
                    icon: Icons.list_alt,
                    label:
                        '${plan.days.length} day${plan.days.length != 1 ? 's' : ''}',
                    color: Colors.teal),
                if (plan.isPremium && plan.price > 0)
                  _InfoChip(
                      icon: Icons.attach_money,
                      label: '\$${plan.price.toStringAsFixed(2)}',
                      color: Colors.deepOrange),
                if (plan.isPremium && plan.coinValue > 0)
                  _InfoChip(
                      icon: Icons.toll,
                      label: '${plan.coinValue} coins',
                      color: Colors.amber[800]!),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _InfoChip(
      {required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(label,
              style: GoogleFonts.poppins(
                  fontSize: 12, color: color, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

// ─────────────────────────── Create / Edit Form Screen ───────────────────────────

class WorkoutPlanFormScreen extends StatefulWidget {
  final WorkoutPlan? existingPlan;
  final WorkoutPlan? presetPlan;

  const WorkoutPlanFormScreen({super.key, this.existingPlan, this.presetPlan});

  @override
  State<WorkoutPlanFormScreen> createState() => _WorkoutPlanFormScreenState();
}

class _WorkoutPlanFormScreenState extends State<WorkoutPlanFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _durationController = TextEditingController();
  final _priceController = TextEditingController();
  final _coinController = TextEditingController();

  String _difficulty = 'Beginner';
  bool _isPremium = false;
  bool _isSaving = false;
  List<WorkoutDay> _days = [];

  /// Body parts loaded from Firestore workoutData: [{name, exercises}]
  List<Map<String, dynamic>> _bodyPartsData = [];
  bool _loadingBodyParts = true;

  static const _difficulties = [
    'Beginner',
    'Intermediate',
    'Advanced',
    'All Levels'
  ];

  @override
  void initState() {
    super.initState();
    _loadBodyParts();
    final sourcePlan = widget.existingPlan ?? widget.presetPlan;
    if (sourcePlan != null) {
      final p = sourcePlan;
      _nameController.text = p.name;
      _descController.text = p.description;
      _durationController.text = p.durationWeeks.toString();
      _priceController.text = p.price > 0 ? p.price.toString() : '';
      _coinController.text = p.coinValue > 0 ? p.coinValue.toString() : '';
      _difficulty = p.difficulty;
      _isPremium = p.isPremium;
      _days = p.days
          .map((d) => WorkoutDay(
                dayLabel: d.dayLabel,
                exercises: d.exercises
                    .map((e) => WorkoutExercise(
                          bodyPart: e.bodyPart,
                          exerciseName: e.exerciseName,
                          sets: e.sets,
                          reps: e.reps,
                          weight: e.weight,
                          notes: e.notes,
                        ))
                    .toList(),
              ))
          .toList();
    } else {
      _durationController.text = '4';
      _days = [WorkoutDay(dayLabel: 'Day 1')];
    }
  }

  Future<void> _loadBodyParts() async {
    final snap =
        await FirebaseFirestore.instance.collection('workoutData').get();
    if (!mounted) return;
    setState(() {
      _bodyPartsData = snap.docs
          .map((d) => {
                'name': d['name'] as String,
                'exercises': List<String>.from(d['exercises'] ?? []),
              })
          .toList()
        ..sort((a, b) => (a['name'] as String).compareTo(b['name'] as String));
      _loadingBodyParts = false;
    });
  }

  List<String> _exercisesForBodyPart(String bodyPart) {
    final match = _bodyPartsData.firstWhere(
      (b) => b['name'] == bodyPart,
      orElse: () => <String, dynamic>{
        'name': bodyPart,
        'exercises': <String>[],
      },
    );
    return List<String>.from(match['exercises'] as List);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final plan = WorkoutPlan(
      id: widget.existingPlan?.id,
      name: _nameController.text.trim(),
      description: _descController.text.trim(),
      difficulty: _difficulty,
      durationWeeks: int.tryParse(_durationController.text) ?? 4,
      isPremium: _isPremium,
      price: double.tryParse(_priceController.text) ?? 0.0,
      coinValue: int.tryParse(_coinController.text) ?? 0,
      days: _days,
      createdAt: widget.existingPlan?.createdAt,
    );

    final col = FirebaseFirestore.instance.collection('workoutPlans');
    if (plan.id != null) {
      await col.doc(plan.id).update(plan.toMap());
    } else {
      await col.add(plan.toMap());
    }

    if (mounted) Navigator.pop(context);
  }

  void _addDay() {
    setState(() => _days.add(WorkoutDay(dayLabel: 'Day ${_days.length + 1}')));
  }

  void _removeDay(int index) => setState(() => _days.removeAt(index));

  void _addExercise(int dayIndex) {
    setState(() {
      _days[dayIndex].exercises.add(WorkoutExercise(
            bodyPart: _bodyPartsData.isNotEmpty
                ? _bodyPartsData.first['name'] as String
                : '',
          ));
    });
  }

  void _removeExercise(int dayIndex, int exIndex) =>
      setState(() => _days[dayIndex].exercises.removeAt(exIndex));

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _durationController.dispose();
    _priceController.dispose();
    _coinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingPlan != null;
    final isPreset = widget.existingPlan == null && widget.presetPlan != null;
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(
            isEditing
                ? 'Edit Workout Plan'
                : isPreset
                    ? 'Customize Preset Workout'
                    : 'Create Workout Plan',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
        actions: [
          if (_isSaving)
            const Padding(
              padding: EdgeInsets.all(14),
              child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2)),
            )
          else
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: ElevatedButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save, size: 18),
                label: Text('Save Plan', style: GoogleFonts.poppins()),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF76B927),
                  foregroundColor: Colors.white,
                ),
              ),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Plan Details ──
              _buildSection(
                title: 'Plan Details',
                icon: Icons.info_outline,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isPreset) ...[
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF76B927).withOpacity(0.10),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: const Color(0xFF76B927).withOpacity(0.18),
                          ),
                        ),
                        child: Text(
                          'This plan started from a preset template. Adjust the name, pricing, sets, reps, weight, and exercises before saving it as your own reusable workout plan.',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.grey[800],
                          ),
                        ),
                      ),
                    ],
                    _labeledField(
                      label: 'Plan Name *',
                      child: TextFormField(
                        controller: _nameController,
                        decoration:
                            _inputDeco(hint: 'e.g. Full Body 4-Week Blast'),
                        style: GoogleFonts.poppins(fontSize: 14),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Name is required'
                            : null,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _labeledField(
                      label: 'Description',
                      child: TextFormField(
                        controller: _descController,
                        maxLines: 3,
                        decoration: _inputDeco(
                            hint:
                                'Brief overview of what this plan targets...'),
                        style: GoogleFonts.poppins(fontSize: 14),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _labeledField(
                            label: 'Difficulty',
                            child: DropdownButtonFormField<String>(
                              value: _difficulty,
                              decoration: _inputDeco(),
                              items: _difficulties
                                  .map((d) => DropdownMenuItem(
                                      value: d,
                                      child: Text(d,
                                          style: GoogleFonts.poppins(
                                              fontSize: 14))))
                                  .toList(),
                              onChanged: (v) =>
                                  setState(() => _difficulty = v!),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _labeledField(
                            label: 'Duration (weeks) *',
                            child: TextFormField(
                              controller: _durationController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly
                              ],
                              decoration: _inputDeco(hint: '4'),
                              style: GoogleFonts.poppins(fontSize: 14),
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Required'
                                  : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ── Pricing ──
              _buildSection(
                title: 'Pricing',
                icon: Icons.monetization_on_outlined,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Switch(
                          value: _isPremium,
                          activeColor: const Color(0xFF76B927),
                          onChanged: (v) => setState(() => _isPremium = v),
                        ),
                        const SizedBox(width: 8),
                        Text('Premium Plan',
                            style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w500, fontSize: 15)),
                        if (_isPremium) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFD700),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.star,
                                    size: 13, color: Colors.black87),
                                const SizedBox(width: 4),
                                Text('Premium',
                                    style: GoogleFonts.poppins(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black87)),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (_isPremium) ...[
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _labeledField(
                              label: 'Price (USD)',
                              child: TextFormField(
                                controller: _priceController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                        decimal: true),
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                      RegExp(r'^\d+\.?\d{0,2}'))
                                ],
                                decoration:
                                    _inputDeco(hint: '9.99', prefixText: '\$ '),
                                style: GoogleFonts.poppins(fontSize: 14),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _labeledField(
                              label: 'Coin Value',
                              child: TextFormField(
                                controller: _coinController,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly
                                ],
                                decoration: _inputDeco(
                                    hint: '100', prefixIcon: Icons.toll),
                                style: GoogleFonts.poppins(fontSize: 14),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Set a USD price, coin value, or both. '
                        'Premium plans are highlighted in the user\'s workout planner calendar.',
                        style: GoogleFonts.poppins(
                            fontSize: 12, color: Colors.grey[500]),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ── Workout Days & Exercises ──
              _buildSection(
                title: 'Workout Days & Exercises',
                icon: Icons.calendar_month,
                child: _loadingBodyParts
                    ? const Center(
                        child: Padding(
                            padding: EdgeInsets.all(24),
                            child: CircularProgressIndicator()))
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (_days.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Text(
                                'No days added yet. Tap "Add Day" to start building.',
                                style: GoogleFonts.poppins(
                                    color: Colors.grey[500]),
                              ),
                            ),
                          ..._days.asMap().entries.map((e) => _DayCard(
                                key: ValueKey(
                                    'day_${e.key}_${e.value.dayLabel}'),
                                dayIndex: e.key,
                                day: e.value,
                                bodyPartsData: _bodyPartsData,
                                exercisesForBodyPart: _exercisesForBodyPart,
                                onDayLabelChanged: (v) =>
                                    setState(() => _days[e.key].dayLabel = v),
                                onAddExercise: () => _addExercise(e.key),
                                onRemoveExercise: (ei) =>
                                    _removeExercise(e.key, ei),
                                onExerciseChanged: (ei, ex) => setState(
                                    () => _days[e.key].exercises[ei] = ex),
                                onRemoveDay: () => _removeDay(e.key),
                              )),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: _addDay,
                              icon: const Icon(Icons.add),
                              label:
                                  Text('Add Day', style: GoogleFonts.poppins()),
                              style: OutlinedButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                side:
                                    const BorderSide(color: Color(0xFF76B927)),
                                foregroundColor: const Color(0xFF76B927),
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: 24),

              // ── Save Button ──
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : _save,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.save),
                  label: Text(isEditing ? 'Update Plan' : 'Save Plan',
                      style: GoogleFonts.poppins(
                          fontSize: 16, fontWeight: FontWeight.w600)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF76B927),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(
      {required String title, required IconData icon, required Widget child}) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(icon, color: const Color(0xFF76B927), size: 20),
              const SizedBox(width: 8),
              Text(title,
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600, fontSize: 15)),
            ]),
            const Divider(height: 20),
            child,
          ],
        ),
      ),
    );
  }

  Widget _labeledField({required String label, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style:
                GoogleFonts.poppins(fontWeight: FontWeight.w500, fontSize: 13)),
        const SizedBox(height: 6),
        child,
      ],
    );
  }

  InputDecoration _inputDeco(
      {String? hint, String? prefixText, IconData? prefixIcon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.poppins(color: Colors.grey[400], fontSize: 14),
      prefixText: prefixText,
      prefixIcon: prefixIcon != null ? Icon(prefixIcon, size: 18) : null,
      filled: true,
      fillColor: Colors.grey[50],
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey[300]!)),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey[300]!)),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF76B927))),
      errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.red)),
    );
  }
}

// ─────────────────────────── Day Card ───────────────────────────

class _DayCard extends StatelessWidget {
  final int dayIndex;
  final WorkoutDay day;
  final List<Map<String, dynamic>> bodyPartsData;
  final List<String> Function(String) exercisesForBodyPart;
  final ValueChanged<String> onDayLabelChanged;
  final VoidCallback onAddExercise;
  final ValueChanged<int> onRemoveExercise;
  final void Function(int, WorkoutExercise) onExerciseChanged;
  final VoidCallback onRemoveDay;

  const _DayCard({
    super.key,
    required this.dayIndex,
    required this.day,
    required this.bodyPartsData,
    required this.exercisesForBodyPart,
    required this.onDayLabelChanged,
    required this.onAddExercise,
    required this.onRemoveExercise,
    required this.onExerciseChanged,
    required this.onRemoveDay,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(10),
        color: Colors.white,
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: true,
          tilePadding: const EdgeInsets.symmetric(horizontal: 12),
          childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          leading: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF76B927).withOpacity(0.12),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text('${dayIndex + 1}',
                style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF76B927))),
          ),
          title: TextFormField(
            initialValue: day.dayLabel,
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: 'Day label (e.g. Day 1, Push Day, Monday)',
              hintStyle:
                  GoogleFonts.poppins(color: Colors.grey[400], fontSize: 13),
            ),
            style:
                GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14),
            onChanged: onDayLabelChanged,
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                  '${day.exercises.length} exercise${day.exercises.length != 1 ? 's' : ''}',
                  style: GoogleFonts.poppins(
                      fontSize: 12, color: Colors.grey[500])),
              IconButton(
                icon: const Icon(Icons.delete_outline,
                    color: Colors.red, size: 20),
                tooltip: 'Remove Day',
                onPressed: onRemoveDay,
              ),
            ],
          ),
          children: [
            if (day.exercises.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text('No exercises yet. Tap "Add Exercise" to add one.',
                    style: GoogleFonts.poppins(
                        color: Colors.grey[400], fontSize: 13)),
              ),
            ...day.exercises.asMap().entries.map((e) => _ExerciseRow(
                  key: ValueKey('ex_${dayIndex}_${e.key}'),
                  exIndex: e.key,
                  exercise: e.value,
                  bodyPartsData: bodyPartsData,
                  exercisesForBodyPart: exercisesForBodyPart,
                  onChanged: (ex) => onExerciseChanged(e.key, ex),
                  onRemove: () => onRemoveExercise(e.key),
                )),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: onAddExercise,
              icon: const Icon(Icons.add, size: 16),
              label: Text('Add Exercise',
                  style: GoogleFonts.poppins(fontSize: 13)),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF76B927),
                side: const BorderSide(color: Color(0xFF76B927)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────── Exercise Row ───────────────────────────

class _ExerciseRow extends StatefulWidget {
  final int exIndex;
  final WorkoutExercise exercise;
  final List<Map<String, dynamic>> bodyPartsData;
  final List<String> Function(String) exercisesForBodyPart;
  final ValueChanged<WorkoutExercise> onChanged;
  final VoidCallback onRemove;

  const _ExerciseRow({
    super.key,
    required this.exIndex,
    required this.exercise,
    required this.bodyPartsData,
    required this.exercisesForBodyPart,
    required this.onChanged,
    required this.onRemove,
  });

  @override
  State<_ExerciseRow> createState() => _ExerciseRowState();
}

class _ExerciseRowState extends State<_ExerciseRow> {
  late String _bodyPart;
  late String _exerciseName;
  late TextEditingController _setsCtrl;
  late TextEditingController _repsCtrl;
  late TextEditingController _weightCtrl;
  late TextEditingController _notesCtrl;

  @override
  void initState() {
    super.initState();
    _bodyPart = widget.exercise.bodyPart.isNotEmpty
        ? widget.exercise.bodyPart
        : (widget.bodyPartsData.isNotEmpty
            ? widget.bodyPartsData.first['name'] as String
            : '');
    _exerciseName = widget.exercise.exerciseName;
    _setsCtrl = TextEditingController(text: widget.exercise.sets.toString());
    _repsCtrl = TextEditingController(text: widget.exercise.reps.toString());
    _weightCtrl = TextEditingController(text: widget.exercise.weight);
    _notesCtrl = TextEditingController(text: widget.exercise.notes);
  }

  @override
  void dispose() {
    _setsCtrl.dispose();
    _repsCtrl.dispose();
    _weightCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _notify() {
    widget.onChanged(WorkoutExercise(
      bodyPart: _bodyPart,
      exerciseName: _exerciseName,
      sets: int.tryParse(_setsCtrl.text) ?? 3,
      reps: int.tryParse(_repsCtrl.text) ?? 10,
      weight: _weightCtrl.text.trim(),
      notes: _notesCtrl.text.trim(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final exercises = widget.exercisesForBodyPart(_bodyPart);
    final validExercise =
        exercises.contains(_exerciseName) ? _exerciseName : null;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        border: Border.all(color: Colors.grey[200]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row header
          Row(
            children: [
              Text('Exercise ${widget.exIndex + 1}',
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: Colors.grey[700])),
              const Spacer(),
              GestureDetector(
                onTap: widget.onRemove,
                child: const Icon(Icons.close, size: 18, color: Colors.red),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Body Part + Exercise dropdowns
          Row(
            children: [
              Expanded(
                child: _miniLabel(
                  'Body Part',
                  DropdownButtonFormField<String>(
                    value:
                        widget.bodyPartsData.any((b) => b['name'] == _bodyPart)
                            ? _bodyPart
                            : null,
                    isExpanded: true,
                    decoration: _inputDeco(),
                    hint: Text('Select',
                        style: GoogleFonts.poppins(fontSize: 13)),
                    items: widget.bodyPartsData
                        .map((b) => DropdownMenuItem<String>(
                              value: b['name'] as String,
                              child: Text(b['name'] as String,
                                  style: GoogleFonts.poppins(fontSize: 13)),
                            ))
                        .toList(),
                    onChanged: (v) {
                      if (v == null) return;
                      setState(() {
                        _bodyPart = v;
                        final exList = widget.exercisesForBodyPart(v);
                        _exerciseName = exList.isNotEmpty ? exList.first : '';
                      });
                      _notify();
                    },
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _miniLabel(
                  'Exercise',
                  DropdownButtonFormField<String>(
                    value: validExercise,
                    isExpanded: true,
                    decoration: _inputDeco(),
                    hint: Text('Select',
                        style: GoogleFonts.poppins(fontSize: 13)),
                    items: exercises
                        .map((ex) => DropdownMenuItem<String>(
                              value: ex,
                              child: Text(ex,
                                  style: GoogleFonts.poppins(fontSize: 13)),
                            ))
                        .toList(),
                    onChanged: (v) {
                      if (v == null) return;
                      setState(() => _exerciseName = v);
                      _notify();
                    },
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Sets / Reps / Weight
          Row(
            children: [
              _compactNumField(_setsCtrl, 'Sets', hint: '3'),
              const SizedBox(width: 8),
              _compactNumField(_repsCtrl, 'Reps', hint: '10'),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: _miniLabel(
                  'Weight',
                  TextFormField(
                    controller: _weightCtrl,
                    onChanged: (_) => _notify(),
                    decoration:
                        _inputDeco().copyWith(hintText: 'e.g. 10 kg / BW'),
                    style: GoogleFonts.poppins(fontSize: 13),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Notes
          _miniLabel(
            'Notes (optional)',
            TextFormField(
              controller: _notesCtrl,
              onChanged: (_) => _notify(),
              maxLines: 2,
              decoration:
                  _inputDeco().copyWith(hintText: 'e.g. Rest 60s between sets'),
              style: GoogleFonts.poppins(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniLabel(String label, Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600])),
        const SizedBox(height: 4),
        child,
      ],
    );
  }

  Widget _compactNumField(TextEditingController ctrl, String label,
      {String? hint}) {
    return Expanded(
      child: _miniLabel(
        label,
        TextFormField(
          controller: ctrl,
          onChanged: (_) => _notify(),
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: _inputDeco().copyWith(hintText: hint),
          style: GoogleFonts.poppins(fontSize: 13),
        ),
      ),
    );
  }

  InputDecoration _inputDeco() => InputDecoration(
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: BorderSide(color: Colors.grey[300]!)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: BorderSide(color: Colors.grey[300]!)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: const BorderSide(color: Color(0xFF76B927))),
      );
}
