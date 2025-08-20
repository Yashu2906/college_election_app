import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ManageCandidatePage extends StatefulWidget {
  final String electionId; // Pass this from previous screen

  const ManageCandidatePage({super.key, required this.electionId});

  @override
  State<ManageCandidatePage> createState() => _ManageCandidatePageState();
}

class _ManageCandidatePageState extends State<ManageCandidatePage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController ageController = TextEditingController();
  final TextEditingController messageController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  File? _imageFile;

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _imageFile = File(picked.path);
      });
    }
  }

  Future<String?> uploadImage(File imageFile) async {
    try {
      final fileName = DateTime.now().millisecondsSinceEpoch.toString();
      final ref = FirebaseStorage.instance
          .ref()
          .child('candidate_images/$fileName.jpg');
      await ref.putFile(imageFile);
      return await ref.getDownloadURL();
    } catch (e) {
      print("Image upload error: $e");
      return null;
    }
  }

  Future<void> saveCandidate() async {
    final name = nameController.text.trim();
    final age = ageController.text.trim();
    final message = messageController.text.trim();
    final description = descriptionController.text.trim();

    if (name.isEmpty || age.isEmpty || message.isEmpty || description.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields")),
      );
      return;
    }

    String? imageUrl;
    if (_imageFile != null) {
      imageUrl = await uploadImage(_imageFile!);
    }

    await FirebaseFirestore.instance
        .collection('elections')
        .doc(widget.electionId)
        .collection('candidates')
        .add({
      'name': name,
      'age': age,
      'message': message,
      'description': description,
      'photoUrl': imageUrl ?? '',
      'createdAt': FieldValue.serverTimestamp(),
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Candidate added")),
    );

    // Clear fields
    nameController.clear();
    ageController.clear();
    messageController.clear();
    descriptionController.clear();
    setState(() {
      _imageFile = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3EFD9),
      appBar: AppBar(
        backgroundColor: const Color(0xFFE5DDC5),
        title: const Text("Add Candidate",
            style: TextStyle(fontFamily: 'Comic Neue')),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Candidate Details",
                style: TextStyle(
                    fontSize: 24,
                    fontFamily: 'Comic Neue',
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            buildInputField("Candidate Name", nameController),
            buildInputField("Age", ageController),
            buildInputField("Message", messageController, maxLines: 3),
            buildInputField("Description", descriptionController, maxLines: 3),
            const SizedBox(height: 20),
            Center(
              child: Column(
                children: [
                  _imageFile == null
                      ? const Icon(Icons.account_circle, size: 60)
                      : CircleAvatar(
                          backgroundImage: FileImage(_imageFile!),
                          radius: 30,
                        ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: pickImage,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      shape: const StadiumBorder(),
                    ),
                    child: const Text("Choose",
                        style: TextStyle(
                            color: Colors.white, fontFamily: 'Comic Neue')),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                ElevatedButton(
                  onPressed: saveCandidate,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    shape: const CircleBorder(),
                    padding: const EdgeInsets.all(24),
                  ),
                  child: const Text("Save",
                      style: TextStyle(
                          color: Colors.white, fontFamily: 'Comic Neue')),
                ),
                ElevatedButton(
                  onPressed: saveCandidate,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 32, vertical: 16),
                  ),
                  child: const Text("Add Candidate",
                      style: TextStyle(
                          color: Colors.white, fontFamily: 'Comic Neue')),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget buildInputField(String hint, TextEditingController controller,
      {int maxLines = 1}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFDDEFD9),
        border: Border.all(color: Colors.grey),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        style: const TextStyle(fontFamily: 'Comic Neue'),
        decoration: InputDecoration(
          hintText: hint,
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        ),
      ),
    );
  }
}
