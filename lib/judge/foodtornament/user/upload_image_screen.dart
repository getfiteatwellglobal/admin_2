import 'dart:html' as html;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class ImageUploadScreen extends StatefulWidget {
  final String eventId;

  const ImageUploadScreen({super.key, required this.eventId});

  @override
  _ImageUploadScreenState createState() => _ImageUploadScreenState();
}

class _ImageUploadScreenState extends State<ImageUploadScreen> {
  html.File? _imageFile;
  Uint8List? _imageBytes;
  bool isLoading = false;
  String firstName = "";
  String lastName = "";
  String docId = "web_upload_${DateTime.now().millisecondsSinceEpoch}";

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> getImage() async {
    final html.FileUploadInputElement uploadInput = html.FileUploadInputElement()
      ..accept = 'image/*';
    uploadInput.click();

    uploadInput.onChange.listen((e) {
      final files = uploadInput.files;
      if (files != null && files.isNotEmpty) {
        final file = files[0];
        final reader = html.FileReader();

        reader.onLoadEnd.listen((e) {
          setState(() {
            _imageFile = file;
            _imageBytes = reader.result as Uint8List?;
          });
        });

        reader.readAsArrayBuffer(file);
      }
    });
  }

  Future<void> uploadImage() async {
    if (_imageBytes == null || _imageFile == null) return;

    EasyLoading.show(status: 'Uploading...');
    setState(() => isLoading = true);

    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('events/web')
          .child('${widget.eventId}_$uid.jpg');

      final uploadTask = storageRef.putData(
        _imageBytes!,
        SettableMetadata(contentType: _imageFile!.type),
      );

      final snapshot = await uploadTask.whenComplete(() {});
      final imageUrl = await snapshot.ref.getDownloadURL();

      await FirebaseFirestore.instance
          .collection('events')
          .doc(widget.eventId)
          .update({
        'competition.$uid': {
          'contestant_id': uid,
          'imageUrl': imageUrl,
          'contestantName': '$firstName $lastName',
        }
      });

      EasyLoading.showSuccess('Image uploaded successfully');
    } catch (e) {
      debugPrint('Upload error: $e');
      EasyLoading.showError('Failed to upload image');
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _loadUserData() async {
    final FirebaseFirestore firestore = FirebaseFirestore.instance;
    String uid = FirebaseAuth.instance.currentUser!.uid;
    DocumentSnapshot userDoc =
    await firestore.collection('users').doc(uid).get();
    Map<String, dynamic>? data = userDoc.data() as Map<String, dynamic>?;
    if (data != null) {

      firstName = data['firstName'];
      lastName = data['lastName'];

    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Upload Image'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              "$firstName $lastName",
              style: const TextStyle(fontSize: 20, color: Colors.green),
            ),
            const SizedBox(height: 10),
            _imageBytes == null
                ? GestureDetector(
              onTap: getImage,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                height: 250,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(.4),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: const Center(
                  child: Text(
                    'Select Image',
                    style: TextStyle(fontSize: 18, color: Colors.black54),
                  ),
                ),
              ),
            )
                : Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              height: 250,
              child: Image.memory(_imageBytes!),
            ),
            const SizedBox(height: 30),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ElevatedButton(
                onPressed: _imageBytes != null && !isLoading ? uploadImage : null,
                child: isLoading
                    ? const CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                )
                    : const Text('Upload Image'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}