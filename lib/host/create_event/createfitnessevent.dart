import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

// Define the FitnessEvent model
class FitnessEvent {
  final double price;
  final int totalNumberOfParticipants;
  final int currentNumberOfParticipants;
  final String day;
  final String date;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final String venue;
  final String activityType;
  final String workoutType;
  final String intensityLevel;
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

  // Convert the event to a JSON map for Firestore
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

// Define the Participant model
class Participant {
  final String name;
  final int age;

  Participant(this.name, this.age);

  // Convert the participant to a JSON map
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'age': age,
    };
  }
}

class CreateFitnessEvent extends StatefulWidget {
  const CreateFitnessEvent({super.key});

  @override
  _CreateFitnessEventState createState() => _CreateFitnessEventState();
}

class _CreateFitnessEventState extends State<CreateFitnessEvent> {
  final _formKey = GlobalKey<FormState>();

  double? _price;
  int? _totalNumberOfParticipants;
  int? _currentNumberOfParticipants;
  String? _day;
  String? _date;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  String? _venue;
  String? _selectedActivity;
  String? _workoutType;
  String? _intensityLevel;
  final List<Participant> _listOfParticipants = [];

  final List<String> _fitnessActivities = [
    'Yoga',
    'Pilates',
    'Zumba',
    'CrossFit',
    'Weightlifting',
    'Cardio',
    'HIIT',
    'Cycling',
    'Running',
  ];

  final List<String> _intensityLevels = [
    'Beginner',
    'Intermediate',
    'Advanced',
  ];

  void _selectDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
        _date = "${picked.toLocal()}".split(' ')[0];
      });
    }
  }

  void _selectStartTime() async {
    TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        _startTime = picked;
      });
    }
  }

  void _selectEndTime() async {
    TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        _endTime = picked;
      });
    }
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      FitnessEvent event = FitnessEvent(
        price: _price!,
        totalNumberOfParticipants: _totalNumberOfParticipants!,
        currentNumberOfParticipants: _currentNumberOfParticipants!,
        day: _day!,
        date: _date!,
        startTime: _startTime!,
        endTime: _endTime!,
        venue: _venue!,
        activityType: _selectedActivity!,
        workoutType: _workoutType ?? "",
        intensityLevel: _intensityLevel!,
        listOfParticipants: _listOfParticipants,
      );

      try {
        await FirebaseFirestore.instance
            .collection('fitnessevents')
            .add(event.toJson());
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Fitness event created successfully!')),
        );
        Navigator.of(context).pop();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to create fitness event: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Create Fitness Event  🏋️‍♂️',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xff64b231),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              SizedBox(
                height: 300,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset("assets/fitness.jpg", fit: BoxFit.cover),
                ),
              ),
              SizedBox(
                height: 10,
              ),
              DropdownButtonFormField<String>(
                value: _selectedActivity,
                decoration: InputDecoration(
                  labelText: 'Select Activity',
                  labelStyle: const TextStyle(color: Color(0xff64b231)),
                  filled: true,
                  fillColor: Colors.green[50],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(0),
                  ),
                ),
                items: _fitnessActivities.map((String activity) {
                  return DropdownMenuItem<String>(
                    value: activity,
                    child: Text(activity),
                  );
                }).toList(),
                onChanged: (String? value) {
                  setState(() {
                    _selectedActivity = value;
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please select an activity';
                  }
                  return null;
                },
                onSaved: (value) {
                  _selectedActivity = value;
                },
              ),
              SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: _intensityLevel,
                decoration: InputDecoration(
                  labelText: 'Select Intensity Level',
                  labelStyle: const TextStyle(color: Color(0xff64b231)),
                  filled: true,
                  fillColor: Colors.green[50],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(0),
                  ),
                ),
                items: _intensityLevels.map((String level) {
                  return DropdownMenuItem<String>(
                    value: level,
                    child: Text(level),
                  );
                }).toList(),
                onChanged: (String? value) {
                  setState(() {
                    _intensityLevel = value;
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please select an intensity level';
                  }
                  return null;
                },
                onSaved: (value) {
                  _intensityLevel = value;
                },
              ),
              _buildTextField(
                controller: TextEditingController(text: _date),
                label: 'Workout Type',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter workout type';
                  }
                  return null;
                },
                onSaved: (value) {
                  _workoutType = value;
                },
              ),
              _buildTextField(
                label: 'Price',
                controller: TextEditingController(text: _price.toString()),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter price';
                  }
                  return null;
                },
                onSaved: (value) {
                  _price = double.tryParse(value!);
                },
              ),
              _buildTextField(
                label: 'Total Number of Participants',
                controller: TextEditingController(
                    text: _totalNumberOfParticipants.toString()),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter total number of participants';
                  }
                  return null;
                },
                onSaved: (value) {
                  _totalNumberOfParticipants = int.tryParse(value!);
                },
              ),
              _buildTextField(
                label: 'Current Number of Participants',
                controller: TextEditingController(
                    text: _currentNumberOfParticipants.toString()),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter current number of participants';
                  }
                  return null;
                },
                onSaved: (value) {
                  _currentNumberOfParticipants = int.tryParse(value!);
                },
              ),
              _buildTextField(
                controller: TextEditingController(text: _day.toString()),
                label: 'Day',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter day';
                  }
                  return null;
                },
                onSaved: (value) {
                  _day = value;
                },
              ),
              _buildDatePicker(
                label: 'Date',
                onTap: _selectDate,
                controller: TextEditingController(text: _date),
                validator: (value) {
                  if (_date == null || _date!.isEmpty) {
                    return 'Please select date';
                  }
                  return null;
                },
              ),
              _buildTimePicker(
                label: 'Start Time',
                onTap: _selectStartTime,
                controller:
                    TextEditingController(text: _startTime?.format(context)),
                validator: (value) {
                  if (_startTime == null) {
                    return 'Please select start time';
                  }
                  return null;
                },
              ),
              _buildTimePicker(
                label: 'End Time',
                onTap: _selectEndTime,
                controller:
                    TextEditingController(text: _endTime?.format(context)),
                validator: (value) {
                  if (_endTime == null) {
                    return 'Please select end time';
                  }
                  return null;
                },
              ),
              _buildTextField(
                controller: TextEditingController(text: _venue),
                label: 'Venue',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter venue';
                  }
                  return null;
                },
                onSaved: (value) {
                  _venue = value;
                },
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: ElevatedButton(
                  onPressed: _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff64b231),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 50, vertical: 20),
                    textStyle: const TextStyle(fontSize: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30.0),
                    ),
                  ),
                  child: const Text(
                    'Create Event',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String? Function(String?) validator,
    required void Function(String?) onSaved,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        style: const TextStyle(color: Color(0xff64b231)),
        decoration: InputDecoration(
          hintStyle: const TextStyle(color: Color(0xff64b231)),
          labelText: label,
          labelStyle: const TextStyle(color: Color(0xff64b231)),
          filled: true,
          fillColor: Colors.green[50],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(0),
          ),
        ),
        validator: validator,
        onSaved: onSaved,
      ),
    );
  }

  Widget _buildDatePicker({
    required String label,
    required void Function() onTap,
    required TextEditingController controller,
    required String? Function(String?) validator,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        readOnly: true,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Color(0xff64b231)),
          filled: true,
          fillColor: Colors.green[50],
          border: const OutlineInputBorder(),
        ),
        onTap: onTap,
        controller: controller,
        validator: validator,
      ),
    );
  }

  Widget _buildTimePicker({
    required String label,
    required void Function() onTap,
    required TextEditingController controller,
    required String? Function(String?) validator,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        readOnly: true,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Color(0xff64b231)),
          filled: true,
          fillColor: Colors.green[50],
          border: const OutlineInputBorder(),
        ),
        onTap: onTap,
        controller: controller,
        validator: validator,
      ),
    );
  }
}
