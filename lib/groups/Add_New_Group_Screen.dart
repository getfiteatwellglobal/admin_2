import 'dart:convert' show json;
import 'dart:io';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:gitfit_admin/groups/Group_Home_Screen.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import 'Confirm_Group_Screen.dart';

class AddNewGroupScreen extends StatefulWidget {
  const AddNewGroupScreen({super.key});

  @override
  _AddNewGroupScreenState createState() => _AddNewGroupScreenState();
}

class _AddNewGroupScreenState extends State<AddNewGroupScreen> {
  final TextEditingController _groupNameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _schoolController = TextEditingController();
  String _selectedCategory = 'Interest';
  List<String> schoolName = [];
  bool isLoading = false;

  Future<void> getLatLong() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    var lat = pref.getDouble('latitude');
    var lng = pref.getDouble('longitude');

    List<Map<String, dynamic>> universities = await getNearbyUniversities(
        lat!, lng!);

    // Store names only
    setState(() {
      schoolName = universities.map((u) => u['name'].toString()).toList();
    });
  }

  Future<List<Map<String, dynamic>>> getNearbyUniversities(double lat,
      double lng) async {
    final apiKey = 'AIzaSyDW5iaBxFFZRwpY5vkM1zEELD_ZhV85uc0';
    final url =
        'https://maps.googleapis.com/maps/api/place/nearbysearch/json?location=$lat,$lng&radius=5000&type=university&key=$apiKey';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      final List universities = jsonData['results'];

      return universities
          .map((u) =>
      {
        'name': u['name'],
        'address': u['vicinity'],
        'lat': u['geometry']['location']['lat'],
        'lng': u['geometry']['location']['lng'],
      }).toList();
    } else {
      throw Exception('Failed to fetch universities');
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getLatLong();
  }

  void showSchoolPopup() {
    showDialog(
      context: context,
      builder: (context) =>
          AlertDialog(
            title: Text("Nearby Schools"),
            content: SizedBox(
                width: double.maxFinite,
                child: RawAutocomplete<String>(
                  textEditingController: _schoolController,
                  focusNode: FocusNode(),
                  optionsBuilder: (TextEditingValue textEditingValue) {
                    // Filter the list based on user input
                    if (textEditingValue.text.isEmpty) {
                      return const Iterable<
                          String>.empty(); // Don't show anything initially
                    }
                    return schoolName.where((String option) {
                      return option
                          .toLowerCase()
                          .contains(textEditingValue.text.toLowerCase());
                    });
                  },
                  fieldViewBuilder: (BuildContext context,
                      TextEditingController textController,
                      FocusNode focusNode, VoidCallback onFieldSubmitted) {
                    return TextField(
                      controller: textController,
                      focusNode: focusNode,
                      decoration: InputDecoration(
                        labelText: 'Select Your School',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(5),
                        ),
                        hintText: "Select Your School",

                      ),
                    );
                  },
                  optionsViewBuilder: (BuildContext context,
                      AutocompleteOnSelected<String> onSelected,
                      Iterable<String> options) {
                    return Align(
                      alignment: Alignment.topLeft,
                      child: Material(
                        elevation: 4.0,
                        child: SizedBox(
                          height: 200.0, // Height for dropdown list
                          child: ListView.builder(
                            padding: EdgeInsets.all(8.0),
                            itemCount: options.length,
                            itemBuilder: (BuildContext context, int index) {
                              final String option = options.elementAt(index);
                              return ListTile(
                                title: Text(option),
                                onTap: () {
                                  onSelected(
                                      option); // When the user selects an item
                                },
                              );
                            },
                          ),
                        ),
                      ),
                    );
                  },
                  onSelected: (String selection) {
                    print('You selected: $selection');
                  },
                )
            ),
            actions: [
              TextButton(
                child: Text("Submit"),
                onPressed: () => Navigator.of(context).pop(),
              )
            ],
          ),
    );
  }

  Uint8List? _webImageBytes;
  String? _imageUrl;

  Future<void> _pickImageAndUpload() async {
    final ImagePicker picker = ImagePicker();
    final XFile? pickedFile = await picker.pickImage(
        source: ImageSource.gallery);

    if (pickedFile != null) {
      _webImageBytes = await pickedFile.readAsBytes();
      String fileName = 'group_${DateTime
          .now()
          .millisecondsSinceEpoch}.jpg';

      try {
        final ref = FirebaseStorage.instance.ref().child(
            'groupImages/$fileName');
        final uploadTask = await ref.putData(_webImageBytes!);
        _imageUrl = await uploadTask.ref.getDownloadURL();

        setState(() {});
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error uploading image: $e')),
        );
      }
    }
  }

  Future<void> createGroup() async {
    setState(() {
      isLoading = true;
    });

    try {
      DocumentReference groupRef = await FirebaseFirestore.instance.collection(
          'groups').add({
        'groupName': _groupNameController.text,
        'description': _descriptionController.text,
        'category': _selectedCategory.toString(),
        'groupImage': _imageUrl ?? "", // Will store empty string if no image
        'createdAt': FieldValue.serverTimestamp(),
        if (_selectedCategory == 'School') 'schoolName': _schoolController
            .text ?? "",
      });

      await groupRef.update({'id': groupRef.id});

      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (context) => GroupHomeScreen()));
      // Navigator.push(
      //   context,
      //   MaterialPageRoute(
      //     builder: (context) => ConfirmGroupScreen(
      //       groupId: groupRef.id,
      //       imagePath: imageUrl ?? "", // Can be null
      //       groupName: _groupNameController.text,
      //       category: _selectedCategory,
      //     ),
      //   ),
      // );
    } catch (e) {
      print('Error: $e');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Create Group'),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: GestureDetector(
                  onTap: _pickImageAndUpload,
                  child: Container(
                    width: 175,
                    height: 175,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.add, size: 40),
                  ),
                ),
              ),
              SizedBox(height: 20),
              Text('Group Name'),
              TextField(
                controller: _groupNameController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Enter group name',
                ),
              ),
              SizedBox(height: 20),
              Text('Description'),
              TextField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Enter description',
                ),
              ),

              SizedBox(height: 20),
              Text('Category'),
              Column(
                children: [
                  RadioListTile(
                    title: Text('School'),
                    value: 'School',
                    groupValue: _selectedCategory,
                    onChanged: (value) {
                      setState(() {
                        _selectedCategory = value.toString();
                        if (_selectedCategory == "School") {
                          showSchoolPopup();
                        }
                      });
                    },
                  ),
                  RadioListTile(
                    title: Text('Company'),
                    value: 'Company',
                    groupValue: _selectedCategory,
                    onChanged: (value) {
                      setState(() {
                        _selectedCategory = value.toString();
                      });
                    },
                  ),
                  RadioListTile(
                    title: Text('Interest'),
                    value: 'Interest',
                    groupValue: _selectedCategory,
                    onChanged: (value) {
                      setState(() {
                        _selectedCategory = value.toString();
                      });
                    },
                  ),
                ],
              ),
              SizedBox(height: 30,),
              SizedBox(
                height: 45,
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5)
                      )
                  ),
                  onPressed: isLoading ? null : () {
                    createGroup();
                  },
                  child: isLoading
                      ? CircularProgressIndicator(color: Colors.white,)
                      : Text('Next',
                    style: TextStyle(color: Colors.white, fontSize: 18),),
                ),
              ),
              SizedBox(height: 10,)
            ],
          ),
        ),
      ),
    );
  }
}