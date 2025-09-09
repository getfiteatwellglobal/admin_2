import 'package:cloud_firestore/cloud_firestore.dart';

class ClassModel {
  final String id;
  final String className;
  final String description;
  final String exerciseName;
  final Timestamp date; // Use Timestamp for Firestore
  final String level;
  final String duration;
  final String location;
  final String courseLink;
  final String imageUrl;
  final DateTime updatedAt;
  final bool isJoin; // Add isJoin field
  final String category; // Add category field
  final String classType; // New field for class type
  final double classFee; // New field for class fee
  final String userId; // New field for user ID
  final String classStatus; // New field for class status
  final Timestamp starttime; // New field for start time
  final Timestamp endtime; // New field for end time
  final List<Map<String, dynamic>> participant; // New field for participants
  final String shortvideo; // New field for short video URL

  ClassModel({
    required this.id,
    required this.className,
    required this.description,
    required this.exerciseName,
    required this.date,
    required this.level,
    required this.duration,
    required this.location,
    required this.courseLink,
    required this.imageUrl,
    required this.updatedAt,
    this.isJoin = false, // Default value for isJoin
    this.category = '', // Default value for category
    this.classType = '', // Default value for class type
    this.classFee = 0.0, // Default value for class fee
    this.userId = '', // Default value for user ID as an empty string
    this.classStatus = 'not joined', // Default value for class status
    required this.starttime, // Required start time
    required this.endtime, // Required end time
    this.participant = const [], // Default value for participant
    this.shortvideo = '', // Default value for short video URL
  });

  factory ClassModel.fromFirestore(String id, Map<String, dynamic> data) {
    return ClassModel(
      id: id,
      className: data['className'] ?? '',
      description: data['description'] ?? '',
      exerciseName: data['exerciseName'] ?? '',
      date: data['date'] is Timestamp
          ? data['date']
          : Timestamp.now(), // Check if date is Timestamp, else use now
      level: data['level'] ?? '',
      duration: data['duration'] ?? '',
      location: data['location'] ?? '',
      courseLink: data['courseLink'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      updatedAt: (data['updatedAt'] is Timestamp)
          ? (data['updatedAt'] as Timestamp).toDate()
          : DateTime.now(), // Default to now if updatedAt is not a Timestamp
      isJoin: data['isJoin'] ?? false, // Include isJoin field
      category: data['category'] ?? '', // Include category field
      classType: data['classType'] ?? '', // Include class type field
      classFee: (data['classFee'] ?? 0.0).toDouble(), // Include class fee field
      userId: data['userId'] ??
          '', // Include user ID field, default to empty string
      classStatus:
          data['classStatus'] ?? 'not joined', // Include class status field
      // Include polls status field
      starttime: data['starttime'] is Timestamp
          ? data['starttime']
          : Timestamp.now(), // Check if starttime is Timestamp, else use now
      endtime: data['endtime'] is Timestamp
          ? data['endtime']
          : Timestamp.now(), // Check if endtime is Timestamp, else use now
      participant: List<Map<String, dynamic>>.from(
        data['participant']?.map((participant) => {
                  'userid': participant['userid'] ?? '',
                  'userclassstatus': participant['userclassstatus'] ?? '',
                  'usercalsslevel': participant['usercalsslevel'] ?? '',
                  'classname': participant['classname'] ?? '',
                  'classcatogory': participant['classcatogory'] ?? '',
                  "pollsStatus": participant['pollsStatus'] ,
                }) ??
            [], // Include participant field with proper structure
      ),
      shortvideo: data['shortvideo'] ?? '', // Include short video fieldcd
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'className': className,
      'description': description,
      'exerciseName': exerciseName,
      'date': date,
      'level': level,
      'duration': duration,
      'location': location,
      'courseLink': courseLink,
      'imageUrl': imageUrl,
      'updatedAt': updatedAt,
      'isJoin': isJoin, // Include isJoin in the map
      'category': category, // Include category in the map
      'classType': classType, // Include class type in the map
      'classFee': classFee, // Include class fee in the map
      'userId': userId, // Include user ID in the map
      'classStatus': classStatus, // Include class status in the map
      // Include polls status in the map
      'starttime': starttime, // Include starttime in the map
      'endtime': endtime, // Include endtime in the map
      'participant': participant
          .map((participant) => {
                'userid': participant['userid'],
                'userclassstatus': participant['userclassstatus'],
                'usercalsslevel': participant['usercalsslevel'],
                'classname': participant['classname'],
                'classcatogory': participant['classcatogory'],
                "pollsStatus": participant['pollsStatus'] 
              })
          .toList(), // Include participant in the map with proper structure
      'shortvideo': shortvideo, // Include short video in the map
    };
  }
}
