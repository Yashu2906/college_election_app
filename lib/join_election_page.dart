import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'voting_page.dart';

class JoinElectionPage extends StatefulWidget {
  const JoinElectionPage({super.key});

  @override
  State<JoinElectionPage> createState() => _JoinElectionPageState();
}

class _JoinElectionPageState extends State<JoinElectionPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;

  void _showAlert(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Alert"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          )
        ],
      ),
    );
  }

  Future<void> _joinElection() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final String code = _codeController.text.trim();
    final String password = _passwordController.text.trim();
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      _showAlert("User not logged in.");
      setState(() => _isLoading = false);
      return;
    }

    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('elections')
          .where('code', isEqualTo: code)
          .limit(1)
          .get();

      if (querySnapshot.docs.isEmpty) {
        _showAlert("Election not found.");
        setState(() => _isLoading = false);
        return;
      }

      final electionDoc = querySnapshot.docs.first;
      final electionData = electionDoc.data();

      if (electionData['password'] != password) {
        _showAlert("Incorrect password.");
        setState(() => _isLoading = false);
        return;
      }

      final voteSnapshot = await FirebaseFirestore.instance
          .collection('votes')
          .where('electionCode', isEqualTo: code)
          .where('userId', isEqualTo: user.uid)
          .get();

      if (voteSnapshot.docs.isNotEmpty) {
        _showAlert("You have already voted in this election.");
        setState(() => _isLoading = false);
        return;
      }

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => VotingPage(
            electionId: electionDoc.id,
            electionData: electionData,
          ),
        ),
      );
    } catch (e) {
      _showAlert("Error: ${e.toString()}");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F1DB),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F1DB),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Text(
          'Join Election',
          style: TextStyle(
            fontFamily: 'PatrickHand',
            fontSize: 24,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(Icons.notifications_none, color: Colors.black),
          ),
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(Icons.person, color: Colors.black),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              const Text(
                'Join an Election',
                style: TextStyle(
                  fontFamily: 'PatrickHand',
                  fontSize: 28,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Enter the election code and password to\nparticipate in the election.',
                style: TextStyle(
                  fontFamily: 'PatrickHand',
                  fontSize: 18,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 32),
              TextFormField(
                controller: _codeController,
                decoration: InputDecoration(
                  labelText: 'Election Code',
                  labelStyle: const TextStyle(fontFamily: 'PatrickHand'),
                  filled: true,
                  fillColor: const Color(0xFFD7E2D6),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
                ),
                validator: (value) => value == null || value.isEmpty
                    ? 'Enter election code'
                    : null,
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Election Password',
                  labelStyle: const TextStyle(fontFamily: 'PatrickHand'),
                  filled: true,
                  fillColor: const Color(0xFFD7E2D6),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Enter password' : null,
              ),
              const SizedBox(height: 36),
              Center(
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : ElevatedButton(
                        onPressed: _joinElection,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 80, vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: const Text(
                          'Join',
                          style: TextStyle(
                            fontSize: 18,
                            fontFamily: 'PatrickHand',
                            color: Colors.white,
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
