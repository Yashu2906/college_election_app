import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:college_election_app/ManageCandidatePage.dart';
import 'package:flutter/material.dart';

class CreateElectionPage extends StatefulWidget {
  const CreateElectionPage({super.key});

  @override
  State<CreateElectionPage> createState() => _CreateElectionPageState();
}

class _CreateElectionPageState extends State<CreateElectionPage> {
  final TextEditingController electionNameController = TextEditingController();
  final TextEditingController organizerNameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController electionCodeController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  String? selectedElectionType;
  DateTime? startDateTime;
  DateTime? endDateTime;
  DateTime? resultDateTime;

  final List<String> electionTypes = [
    'Student Union',
    'Department Rep',
    'Class Rep',
    'Other'
  ];

  Future<void> _selectDateTime(
      BuildContext context, Function(DateTime) onSelected) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );

      if (pickedTime != null) {
        final selected = DateTime(
          pickedDate.year,
          pickedDate.month,
          pickedDate.day,
          pickedTime.hour,
          pickedTime.minute,
        );
        onSelected(selected);
      }
    }
  }

  Widget _buildTextField(String label, TextEditingController controller,
      {int maxLines = 1, bool obscureText = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: const Color(0xFFDDEED9),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }

  Widget _buildDateField(String label, DateTime? dateTime, Function() onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: GestureDetector(
        onTap: onTap,
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            filled: true,
            fillColor: const Color(0xFFDDEED9),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            suffixIcon: const Icon(Icons.calendar_today),
          ),
          child: Text(
            dateTime != null
                ? "${dateTime.toLocal()}".split('.')[0]
                : 'Select Date & Time',
            style: TextStyle(
              color: dateTime != null ? Colors.black : Colors.grey,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: 'Election Type',
          filled: true,
          fillColor: const Color(0xFFDDEED9),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: selectedElectionType,
            isExpanded: true,
            hint: const Text('Select Election Type'),
            items: electionTypes
                .map((type) => DropdownMenuItem(
                      value: type,
                      child: Text(type),
                    ))
                .toList(),
            onChanged: (value) {
              setState(() {
                selectedElectionType = value;
              });
            },
          ),
        ),
      ),
    );
  }

  Future<void> _createElection() async {
    final title = electionNameController.text.trim();
    final organizer = organizerNameController.text.trim();
    final description = descriptionController.text.trim();
    final electionType = selectedElectionType;
    final code = electionCodeController.text.trim();
    final password = passwordController.text.trim();

    if (title.isEmpty ||
        organizer.isEmpty ||
        electionType == null ||
        code.isEmpty ||
        password.isEmpty ||
        startDateTime == null ||
        endDateTime == null ||
        resultDateTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all required fields")),
      );
      return;
    }

    try {
      // 🔒 Check if election code already exists
      final existing = await FirebaseFirestore.instance
          .collection('elections')
          .where('code', isEqualTo: code)
          .get();

      if (existing.docs.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Election Code already exists")),
        );
        return;
      }

      final docRef =
          await FirebaseFirestore.instance.collection('elections').add({
        'title': title,
        'organizer': organizer,
        'type': electionType,
        'description': description,
        'code': code,
        'password': password,
        'startDate': startDateTime,
        'endDate': endDateTime,
        'resultDate': resultDateTime,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // 🧭 Navigate after successful creation
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ManageCandidatePage(electionId: docRef.id),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error creating election: ${e.toString()}")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF7E4),
      appBar: AppBar(
        title: const Text('Create New Election'),
        backgroundColor: const Color(0xFFFDF7E4),
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Election Details',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            _buildTextField('Election Name', electionNameController),
            _buildTextField('Organizer Name', organizerNameController),
            _buildDropdown(),
            _buildTextField('Description / Notes', descriptionController,
                maxLines: 4),
            _buildDateField('Start Date & Time', startDateTime, () {
              _selectDateTime(context, (date) {
                setState(() => startDateTime = date);
              });
            }),
            _buildDateField('End Date & Time', endDateTime, () {
              _selectDateTime(context, (date) {
                setState(() => endDateTime = date);
              });
            }),
            _buildDateField('Result Date & Time', resultDateTime, () {
              _selectDateTime(context, (date) {
                setState(() => resultDateTime = date);
              });
            }),
            _buildTextField('Election Code', electionCodeController),
            _buildTextField('Password', passwordController, obscureText: true),
            const SizedBox(height: 20),
            Center(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(40),
                  ),
                ),
                onPressed: _createElection,
                child: const Text('Create', style: TextStyle(fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
