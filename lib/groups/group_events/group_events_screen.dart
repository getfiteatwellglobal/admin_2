import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../asset.dart';

class GroupEventsScreen extends StatefulWidget {
  final String groupId;
  const GroupEventsScreen({super.key, required this.groupId});

  @override
  State<GroupEventsScreen> createState() => _GroupEventsScreenState();
}

class _GroupEventsScreenState extends State<GroupEventsScreen> {
  final _formKey = GlobalKey<FormState>();

  double? _price = 0;
  String? _eventName;
  String? _day;
  String? _date;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  String? _venue;
  List<String> eventNameList = [
    'Health Fair',
    'Class',
    'Challenge',
    'Practice'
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Create Event',
        ),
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
                  child: Image.asset(AssetConstants.health, fit: BoxFit.cover),
                ),
              ),
              SizedBox(
                height: 16,
              ),
              DropdownButtonFormField(
                  decoration: InputDecoration(
                    labelText: 'Select Event',
                      fillColor: Colors.grey.shade50,
                      focusColor: Colors.grey.shade50,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(5))),
                  items: eventNameList.map((event) {
                    return DropdownMenuItem(
                      value: event,
                      child: Text(event),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _eventName = value;
                    });
                  }),
              SizedBox(
                height: 10,
              ),
              _buildTextField(
                label: 'Price',
                controller: TextEditingController(text: _price.toString()),
                validator: (value) {
                  // if (value == null || value.isEmpty) {
                  //   return 'Please enter price';
                  // }
                  // return null;
                },
                onSaved: (value) {
                  _price = double.tryParse(value!);
                },
              ),
              _buildDatePicker(
                label: 'Date',
                onTap: _selectDate,
                controller: TextEditingController(text: _date),
                validator: (value) {
                  // if (_date == null || _date!.isEmpty) {
                  //   return 'Please select date';
                  // }
                  // return null;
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
                  // if (_endTime == null) {
                  //   return 'Please select end time';
                  // }
                  // return null;
                },
              ),
              _buildTextField(
                label: 'Venue',
                controller: TextEditingController(text: _venue),
                validator: (value) {
                  // if (value == null || value.isEmpty) {
                  //   return 'Please enter venue';
                  // }
                  // return null;
                },
                onSaved: (value) {
                  _venue = value;
                },
              ),
              SizedBox(
                height: 10,
              ),
              SizedBox(
                height: 45,
                child: ElevatedButton(
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      _formKey.currentState!.save();

                      try {
                        await FirebaseFirestore.instance.collection('groupsEvents').add({
                          'eventName': _eventName ?? '',
                          'price': _price ?? 0.0,
                          'date': _date ?? '',
                          'startTime': _startTime?.format(context) ?? '',
                          'endTime': _endTime?.format(context) ?? '',
                          'venue': _venue ?? '',
                          'timestamp': FieldValue.serverTimestamp(),
                          'groupId': widget.groupId
                        });

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Event created successfully')),
                        );
                        Navigator.pop(context);
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error creating event: $e')),
                        );
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    padding: EdgeInsets.symmetric(
                      horizontal: 50,
                    ),
                    textStyle: const TextStyle(fontSize: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5.0),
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
        style: const TextStyle(color: Colors.black),
        decoration: InputDecoration(
          hintStyle: const TextStyle(color: Colors.black),
          labelText: label,
          labelStyle: const TextStyle(color: Colors.black),
          filled: true,
          fillColor: Colors.grey[50],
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
          labelStyle: const TextStyle(color: Colors.black),
          filled: true,
          fillColor: Colors.grey[50],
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
          labelStyle: const TextStyle(color: Colors.black),
          filled: true,
          fillColor: Colors.grey[50],
          border: const OutlineInputBorder(),
        ),
        onTap: onTap,
        controller: controller,
        validator: validator,
      ),
    );
  }
}
