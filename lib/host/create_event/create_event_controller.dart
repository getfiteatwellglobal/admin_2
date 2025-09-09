import 'package:flutter/material.dart';

class FitnessEvent {
  final double price;
  final int totalNumberOfParticipants;
  final int currentNumberOfParticipants;
  final String day;
  final String date;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final String venue;
  final String activityType; // Type of fitness activity (e.g., Yoga, HIIT)
  final String workoutType; // Specific workout type (e.g., Power Yoga, Cardio)
  final String intensityLevel; // Intensity level (e.g., Beginner, Advanced)
  final List<Participant> listOfParticipants;

  FitnessEvent({
    required this.price,
    required this.totalNumberOfParticipants,
    required this.currentNumberOfParticipants,
    required this.day,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.venue,
    required this.activityType,
    required this.workoutType,
    required this.intensityLevel,
    required this.listOfParticipants,
  });

  Map<String, dynamic> toJson() {
    return {
      'price': price,
      'totalNumberOfParticipants': totalNumberOfParticipants,
      'currentNumberOfParticipants': currentNumberOfParticipants,
      'day': day,
      'date': date,
      'startTime': {
        'hour': startTime.hour,
        'minute': startTime.minute,
      },
      'endTime': {
        'hour': endTime.hour,
        'minute': endTime.minute,
      },
      'venue': venue,
      'activityType': activityType,
      'workoutType': workoutType,
      'intensityLevel': intensityLevel,
      'listOfParticipants': listOfParticipants.map((p) => p.toJson()).toList(),
    };
  }
}

class Participant {
  final String name;
  final int age;

  Participant(this.name, this.age);

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'age': age,
    };
  }
}