import 'dart:convert';
import 'dart:html' as html;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:gitfit_admin/model/classmodel.dart';
import 'package:gitfit_admin/presentation/super_admin/classses/Class.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_fonts/google_fonts.dart';

class AddClasses extends StatefulWidget {
  final String? category;
  final ClassModel? recipe;

  const AddClasses({super.key, this.recipe, this.category});

  @override
  State<AddClasses> createState() => _AddClassesState();
}

class _AddClassesState extends State<AddClasses> {
  late final TextEditingController classNameController;
  late final TextEditingController descriptionController;
  late final TextEditingController exerciseNameController;
  late final TextEditingController dateController;
  late final TextEditingController starttimeController;
  late final TextEditingController endtimeController;
  late final TextEditingController durationController;
  late final TextEditingController locationController;
  late final TextEditingController courseLinkController;
  late final TextEditingController classFeeController;
  late final TextEditingController shortvideocontroller;

  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();
  XFile? _image;
  bool _isLoading = false;
  String? _imageBytes;
  html.File? _imageFile;
  html.File? _videoFile;
  String? _videoBytes;

  String _selectedLevel = 'Beginner'; // Default level
  String _selectedCategory = 'Select category'; // Default category
  String _selectedClassType = 'Virtual'; // Default class type
  final List<String> _categories = [
    'Select category',
    'Food',
    'Fitness',
    'Meditation',
    'Sport',
  ];
  final List<String> _classTypes = [
    'Virtual',
    'In-Person',
  ];

  @override
  void initState() {
    super.initState();

    // Initialize controllers
    classNameController = TextEditingController();
    descriptionController = TextEditingController();
    exerciseNameController = TextEditingController();
    dateController = TextEditingController();
    starttimeController = TextEditingController();
    endtimeController = TextEditingController();
    durationController = TextEditingController();
    locationController = TextEditingController();
    courseLinkController = TextEditingController();
    classFeeController = TextEditingController();
    shortvideocontroller = TextEditingController();

    // If editing a class, populate fields
    if (widget.recipe != null) {
      classNameController.text = widget.recipe!.className;
      descriptionController.text = widget.recipe!.description;
      exerciseNameController.text = widget.recipe!.exerciseName;
      dateController.text =
          widget.recipe!.date.toDate().toString().split(' ')[0];
      starttimeController.text =
          widget.recipe!.starttime.toDate().toString().split(' ')[1];
      endtimeController.text =
          widget.recipe!.endtime.toDate().toString().split(' ')[1];
      durationController.text = widget.recipe!.duration;
      courseLinkController.text = widget.recipe!.courseLink;
      classFeeController.text = widget.recipe!.classFee.toString();
      _selectedLevel = widget.recipe!.level;
      _selectedCategory = widget.recipe!.category;
      _selectedClassType = widget.recipe!.classType;
      locationController.text = widget.recipe!.location;
    }
  }

  @override
  void dispose() {
    classNameController.dispose();
    descriptionController.dispose();
    exerciseNameController.dispose();
    dateController.dispose();
    starttimeController.dispose();
    endtimeController.dispose();
    durationController.dispose();
    locationController.dispose();
    courseLinkController.dispose();
    classFeeController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final input = html.FileUploadInputElement()..accept = 'image/*';
    input.click();

    await input.onChange.first;
    if (input.files?.isNotEmpty ?? false) {
      final file = input.files![0];
      _imageFile = file;

      final reader = html.FileReader();
      reader.readAsDataUrl(file);
      await reader.onLoad.first;

      setState(() {
        _imageBytes = reader.result as String;
      });
    }
  }

  Future<void> _pickVideo() async {
    final input = html.FileUploadInputElement()..accept = 'video/*';
    input.click();

    await input.onChange.first;
    if (input.files?.isNotEmpty ?? false) {
      final file = input.files![0];
      _videoFile = file;

      final reader = html.FileReader();
      reader.readAsDataUrl(file);
      await reader.onLoad.first;

      setState(() {
        _videoBytes = reader.result as String;
      });
    }
  }

  Future<String?> _uploadImage() async {
    if (_imageFile == null) return null;
    try {
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('class_images')
          .child('${DateTime.now().millisecondsSinceEpoch}.jpg');

      final reader = html.FileReader();
      reader.readAsArrayBuffer(_imageFile!);
      await reader.onLoad.first;
      final bytes = reader.result as Uint8List;

      await storageRef.putData(bytes);
      return await storageRef.getDownloadURL();
    } catch (e) {
      print('Error uploading image: $e');
      return null;
    }
  }

  Future<String?> _uploadVideo() async {
    if (_videoFile == null) return null;
    try {
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('class_videos')
          .child('${DateTime.now().millisecondsSinceEpoch}.mp4');

      final reader = html.FileReader();
      reader.readAsArrayBuffer(_videoFile!);
      await reader.onLoad.first;
      final bytes = reader.result as Uint8List;

      await storageRef.putData(bytes);
      return await storageRef.getDownloadURL();
    } catch (e) {
      print('Error uploading video: $e');
      return null;
    }
  }

  Future<void> _submitClass() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final imageUrl = await _uploadImage();
      final videoUrl = await _uploadVideo();
      final data = {
        'className': classNameController.text,
        'description': descriptionController.text,
        'exerciseName': exerciseNameController.text,
        'date': Timestamp.fromDate(DateTime.parse(dateController.text)),
        'starttime': Timestamp.fromDate(DateTime.parse(
            "${dateController.text} ${starttimeController.text}:00")), // Add seconds
        'endtime': Timestamp.fromDate(DateTime.parse(
            "${dateController.text} ${endtimeController.text}:00")), // Add seconds
        'level': _selectedLevel,
        'duration': durationController.text,
        'location': _selectedClassType == 'In-Person'
            ? locationController.text
            : '', // Include location only if In-Person
        'courseLink': courseLinkController.text,
        'imageUrl': imageUrl,
        'isJoin': false,
        'userId': "",

        'classStatus': "not join",
        'category': _selectedCategory,
        'classType': _selectedClassType,
        'classFee': double.tryParse(classFeeController.text) ?? 0.0,
        'updatedAt': FieldValue.serverTimestamp(),
        'participant': [],
        'shortvideo': shortvideocontroller.text, // Add video URL
      };

      // Save to Firestore
      if (widget.recipe != null) {
        await FirebaseFirestore.instance
            .collection('Classes')
            .doc(widget.recipe!.id)
            .update(data);
      } else {
        data['createdAt'] = FieldValue.serverTimestamp();
        await FirebaseFirestore.instance.collection('Classes').add(data);
      }

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  '${widget.recipe != null ? 'Updated' : 'Added'} successfully!')),
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const Class_screenn()),
        );
      }
    } catch (e) {
      print('Error submitting class: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Method to show date picker
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
        dateController.text =
            "${picked.toLocal()}".split(' ')[0]; // Format the date
      });
    }
  }

  // Method to show time picker for start time
  Future<void> _selectStartTime(BuildContext context) async {
    final TimeOfDay initialTime = starttimeController.text.isNotEmpty
        ? TimeOfDay.fromDateTime(
            DateTime.parse("1970-01-01 ${starttimeController.text}"))
        : TimeOfDay.now();

    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
    );
    if (picked != null) {
      setState(() {
        starttimeController.text =
            "${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}"; // Format time
      });
    }
  }

  // Method to show time picker for end time
  Future<void> _selectEndTime(BuildContext context) async {
    final TimeOfDay initialTime = endtimeController.text.isNotEmpty
        ? TimeOfDay.fromDateTime(
            DateTime.parse("1970-01-01 ${endtimeController.text}"))
        : TimeOfDay.now();

    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
    );
    if (picked != null) {
      setState(() {
        endtimeController.text =
            "${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}"; // Format time
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.recipe != null ? 'Edit Class' : 'Add New Class',
          style: GoogleFonts.playfairDisplay(
              fontSize: 24, fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton.icon(
            onPressed: _isLoading ? null : _submitClass,
            icon: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check),
            label: const Text('Save'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: _imageBytes != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.memory(
                            base64Decode(_imageBytes!.split(',').last),
                            fit: BoxFit.cover,
                          ),
                        )
                      : _buildImagePlaceholder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller:
                    shortvideocontroller, // Reuse the courseLinkController for the video link
                decoration: const InputDecoration(
                  labelText: 'Short Video Link',
                  hintText: 'Enter YouTube or other video link',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a video link';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: classNameController,
                decoration: const InputDecoration(
                  labelText: 'Class Name',
                  hintText: 'Enter class name',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter class name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'Enter class description',
                ),
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter description';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _selectedCategory == "Food"
                  ? Container()
                  : TextFormField(
                      controller: exerciseNameController,
                      decoration: const InputDecoration(
                        labelText: 'Exercise Name',
                        hintText: 'Enter exercise name',
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter exercise name';
                        }
                        return null;
                      },
                    ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () => _selectDate(context),
                child: AbsorbPointer(
                  child: TextFormField(
                    controller: dateController,
                    decoration: const InputDecoration(
                      labelText: 'Date',
                      hintText: 'Select date',
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter date';
                      }
                      return null;
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () => _selectStartTime(context),
                child: AbsorbPointer(
                  child: TextFormField(
                    controller: starttimeController,
                    decoration: const InputDecoration(
                      labelText: 'Start Time',
                      hintText: 'Select start time',
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter start time';
                      }
                      return null;
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () => _selectEndTime(context),
                child: AbsorbPointer(
                  child: TextFormField(
                    controller: endtimeController,
                    decoration: const InputDecoration(
                      labelText: 'End Time',
                      hintText: 'Select end time',
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter end time';
                      }
                      return null;
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: classFeeController,
                decoration: const InputDecoration(
                  labelText: 'Class Fee',
                  hintText: 'Enter class fee',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter class fee';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedLevel,
                decoration: const InputDecoration(
                  labelText: 'Level',
                ),
                items: ['Beginner', 'Pro', 'Intermediate']
                    .map((level) => DropdownMenuItem(
                          value: level,
                          child: Text(level),
                        ))
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedLevel = value);
                  }
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedClassType,
                decoration: const InputDecoration(
                  labelText: 'Class Type',
                ),
                items: _classTypes
                    .map((classType) => DropdownMenuItem(
                          value: classType,
                          child: Text(classType),
                        ))
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedClassType = value);
                  }
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: durationController,
                decoration: const InputDecoration(
                  labelText: 'Duration',
                  hintText: 'Enter duration',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter duration';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Conditional Location Field
              if (_selectedClassType == 'In-Person') ...[
                TextFormField(
                  controller: locationController,
                  decoration: const InputDecoration(
                    labelText: 'Location',
                    hintText: 'Enter location (e.g., Online or In Person)',
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter location';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
              ],
              TextFormField(
                controller: courseLinkController,
                decoration: const InputDecoration(
                  labelText: 'Course Link',
                  hintText: 'Enter YouTube link or other course link',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter course link';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Category',
                ),
                items: _categories
                    .map((category) => DropdownMenuItem(
                          value: category,
                          child: Text(category),
                        ))
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedCategory = value);
                  }
                },
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.add_photo_alternate_outlined,
            size: 48, color: Colors.grey[400]),
        const SizedBox(height: 8),
        Text('Add Class Image', style: TextStyle(color: Colors.grey[600])),
      ],
    );
  }
}
