import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fast_contacts/fast_contacts.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../host/create_event/create_event_controller.dart';
import '../../model/basketball_event.dart';
import '../selectcontact/selectcontact.dart';
import 'addteams_widget.dart';

class CreateSportEvent extends StatefulWidget {
  final List<Contact> initialSelection;
  const CreateSportEvent({super.key, required this.initialSelection});

  @override
  _CreateSportEventState createState() => _CreateSportEventState();
}

class _CreateSportEventState extends State<CreateSportEvent> {
  final _formKey = GlobalKey<FormState>();

  double? _price;
  int? _totalNumberOfParticipants;
  int? _currentNumberOfParticipants;
  String? _day;
  String? _date;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  String? _venue;
  String? _selectedSport; // Variable to store the selected sport
  List<Contact> _selectedContacts = [];
  final TextEditingController _team1Controller = TextEditingController();
  final TextEditingController _team2Controller = TextEditingController();
  @override
  void initState() {
    super.initState();
    _selectedContacts = List.from(widget.initialSelection);
  }

  List<Contact> selectedJudge = [];
  List<Contact> selectedReferees = [];
  List<Map<String, dynamic>> teams = [];
  //  selecte  referes from  contacts

  Future<void> _openSelectreferescreen() async {
    final List<Contact>? contacts = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => Selectcontactscreen()),
    );

    if (contacts != null) {
      setState(() {
        selectedReferees = contacts;
      });
    }
  }

  Future<void> _openSelectcontactscreen() async {
    final List<Contact>? contacts = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => Selectcontactscreen()),
    );

    if (contacts != null) {
      setState(() {
        selectedJudge = contacts;
      });
    }
  }

  // Controllers for text fields

  // List of sports for the dropdown
  final List<String> _sports = [
    'Basketball',
    'Football',
    'Tennis',
    'Volleyball',
    'Cricket',
    'Badminton',
    'Swimming',
    'Running',
    'Cycling',
  ];

  void _selectDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      final formatted = DateFormat('MM/dd/yyyy').format(picked);
      setState(() {
        _date = formatted;
        // _date = "${picked.toLocal()}".split(' ')[0];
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

      // Ensure all nullable values have default fallbacks
      BasketballEvent event = BasketballEvent(
        price: _price ?? 0,
        totalNumberOfParticipants:
        _totalNumberOfParticipants ?? 0, // Default to 0 if null
        currentNumberOfParticipants: _currentNumberOfParticipants ?? 0,
        day: _day ?? 'Unknown', // Provide a default value
        date: _date ?? "", // Use current date if null
        startTime: _startTime ?? TimeOfDay.now(), // Default to current time
        endTime: _endTime ?? TimeOfDay.now(), // Default to current time
        venue: _venue ?? 'No venue specified', // Provide a fallback
        listOfParticipants: [],
        sportType: _selectedSport ?? 'Basketball', // Set a default sport type
      );

      try {
        await FirebaseFirestore.instance
            .collection('basketballevents')
            .add(event.toJson());

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Event created successfully!')),
        );
        Navigator.of(context).pop();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to create event: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Create Sport  Event  ',
          // style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        // backgroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // SizedBox(
              //   height: 300,
              //   child: ClipRRect(
              //     borderRadius: BorderRadius.circular(10),
              //     child: Image.asset(AssetConstants.sport, fit: BoxFit.cover),
              //   ),
              // ),
              //
              // SizedBox(
              //   height: 10.h,
              // ),
              // Dropdown for selecting sport
              DropdownButtonFormField<String>(
                value: _selectedSport,
                decoration: InputDecoration(
                  labelText: 'Select Sport',
                  labelStyle: const TextStyle(color: Colors.black),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(0),
                  ),
                ),
                items: _sports.map((String sport) {
                  return DropdownMenuItem<String>(
                    value: sport,
                    child: Text(sport),
                  );
                }).toList(),
                onChanged: (String? value) {
                  setState(() {
                    _selectedSport = value;
                  });
                },
                validator: (value) {
                  // if (value == null || value.isEmpty) {
                  //   return 'Please select a sport';
                  // }
                  // return null;
                },
                onSaved: (value) {
                  _selectedSport = value;
                },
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
              // _buildTextField(
              //   label: 'Total Number of Participants',
              //   controller: TextEditingController(
              //       text: _totalNumberOfParticipants.toString()),
              //   validator: (value) {
              //     // if (value == null || value.isEmpty) {
              //     //   return 'Please enter total number of participants';
              //     // }
              //     // return null;
              //   },
              //   onSaved: (value) {
              //     _totalNumberOfParticipants = int.tryParse(value!);
              //   },
              // ),
              // _buildTextField(
              //   label: 'Current Number of Participants',
              //   keyboardType: TextInputType.number,
              //   validator: (value) {
              //     if (value == null || value.isEmpty) {
              //       return 'Please enter current number of participants';
              //     }
              //     return null;
              //   },
              //   onSaved: (value) {
              //     _currentNumberOfParticipants = int.tryParse(value!);
              //   },
              // ),
              Align(
                alignment: Alignment.topLeft,
                child: ElevatedButton.icon(
                  icon: Icon(Icons.add, color: Colors.white),
                  label: Text(
                    "Add  Coaches",
                    style: TextStyle(color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: _openSelectcontactscreen,
                ),
              ),
              SizedBox(height: 20), // Add some spacing
              if (selectedJudge.isEmpty)
                Text(
                  "No  coache selected",
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                    fontStyle: FontStyle.italic,
                  ),
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: selectedJudge.map((contact) {
                    return Card(
                      margin: EdgeInsets.symmetric(vertical: 8),
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: ListTile(
                        title: Text(
                          contact.structuredName!.displayName ?? 'No Name',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          contact.phones.isNotEmpty
                              ? contact.phones.first.number
                              : 'No Phone',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                        trailing: Icon(Icons.person, color: Colors.blueAccent),
                      ),
                    );
                  }).toList(),
                ),

              Align(
                alignment: Alignment.topLeft,
                child: ElevatedButton.icon(
                  icon: Icon(Icons.add, color: Colors.white),
                  label: Text(
                    "Add Referees",
                    style: TextStyle(color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: _openSelectreferescreen,
                ),
              ),
              SizedBox(height: 20), // Add some spacing
              if (selectedJudge.isEmpty)
                Text(
                  "No  Referees",
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                    fontStyle: FontStyle.italic,
                  ),
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: selectedReferees.map((contact) {
                    return Card(
                      margin: EdgeInsets.symmetric(vertical: 8),
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: ListTile(
                        title: Text(
                          contact.structuredName!.displayName ?? 'No Name',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          contact.phones.isNotEmpty
                              ? contact.phones.first.number
                              : 'No Phone',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                        trailing: Icon(Icons.person, color: Colors.blueAccent),
                      ),
                    );
                  }).toList(),
                ),

              SizedBox(height: 16),

              //   onSaved: (value) {
              //     _day = value;
              //   },
              // ),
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
                height: 400,
                child: TeamManagementWidget(
                  onTeamsUpdated: (updatedTeams) {
                    setState(() {
                      teams = updatedTeams;
                    });
                  },
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: ElevatedButton(
                  onPressed: _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    padding: EdgeInsets.symmetric(
                      horizontal: 50,
                    ),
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
        style: const TextStyle(color: Colors.black),
        decoration: InputDecoration(
          hintStyle: const TextStyle(color: Colors.black),
          labelText: label,
          labelStyle: const TextStyle(color: Colors.black),
          // filled: true,
          // fillColor: Colors.green[50],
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
          // filled: true,
          // fillColor: Colors.green[50],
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
          // filled: true,
          // fillColor: Colors.green[50],
          border: const OutlineInputBorder(),
        ),
        onTap: onTap,
        controller: controller,
        validator: validator,
      ),
    );
  }
}
