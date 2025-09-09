import 'package:flutter/material.dart';

class BasketballEvent {
  final double price;
  final int totalNumberOfParticipants;
  final int currentNumberOfParticipants;
  final String day;
  final String date;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final String venue;
  List<Participant>? listOfParticipants;
  final String sportType;

  BasketballEvent({
    required this.price,
    required this.totalNumberOfParticipants,
    required this.currentNumberOfParticipants,
    required this.day,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.venue,
    this.listOfParticipants,
    required this.sportType,
  });

  Map<String, dynamic> toJson() {
    return {
      'price': price,
      'totalNumberOfParticipants': totalNumberOfParticipants,
      'currentNumberOfParticipants': currentNumberOfParticipants,
      'day': day,
      'date': date,
      'startTime': '${startTime.hour}:${startTime.minute}',
      'endTime': '${endTime.hour}:${endTime.minute}',
      'venue': venue,
      'listOfParticipants': listOfParticipants?.map((p) => p.toJson()).toList() ?? [],
      'sportType': sportType,
    };
  }
}

class Participant {
  final String name;
  final String phone;

  Participant({required this.name, required this.phone});

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'phone': phone,
    };
  }
}
