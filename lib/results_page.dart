import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:college_election_app/ElectionResultPage.dart';
import 'package:college_election_app/home_page.dart';
import 'package:college_election_app/join_election_page.dart';
import 'package:college_election_app/my_election_page.dart';

class ResultsPage extends StatefulWidget {
  const ResultsPage({super.key});

  @override
  State<ResultsPage> createState() => _ResultsPageState();
}

class _ResultsPageState extends State<ResultsPage> {
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  Future<void> _navigateToResults(BuildContext context) async {
    final code = _codeController.text.trim();
    final password = _passwordController.text.trim();

    if (code.isEmpty || password.isEmpty) {
      _showAlert("Please enter both code and password.");
      return;
    }

    try {
      final query = await FirebaseFirestore.instance
          .collection('elections')
          .where('code', isEqualTo: code)
          .limit(1)
          .get();

      if (query.docs.isEmpty) {
        _showAlert("Election not found.");
        return;
      }

      final doc = query.docs.first;
      final data = doc.data();

      if (data['password'] != password) {
        _showAlert("Invalid password.");
        return;
      }

      // Navigate to results page
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ElectionResultPage(
            electionCode: code,
            password: password,
          ),
        ),
      );
    } catch (e) {
      _showAlert("Error occurred. Try again.");
      debugPrint(e.toString());
    }
  }

  void _showAlert(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    _codeController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F1DB),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F1DB),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Results',
          style: TextStyle(
            color: Colors.black,
            fontFamily: 'PatrickHand',
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        actions: const [
          Icon(Icons.notifications, color: Colors.black),
          SizedBox(width: 12),
          Icon(Icons.person, color: Colors.black),
          SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                color: const Color(0xFFDDF3C2),
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    TabItem(icon: Icons.home, label: 'Home'),
                    TabItem(icon: Icons.how_to_vote, label: 'My Elections'),
                    TabItem(icon: Icons.person_add, label: 'Join'),
                    TabItem(icon: Icons.bar_chart, label: 'Result'),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Center(
                child: Text(
                  'Result',
                  style: TextStyle(
                    fontSize: 22,
                    fontFamily: 'PatrickHand',
                    color: Colors.black,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  'Enter the election code and password to see the results.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'PatrickHand',
                    color: Colors.black,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: TextFormField(
                  controller: _codeController,
                  decoration: const InputDecoration(
                    labelText: 'Election Code',
                    filled: true,
                    fillColor: Color(0xFFD7E2D6),
                    border: OutlineInputBorder(),
                  ),
                  style: const TextStyle(fontFamily: 'PatrickHand'),
                ),
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    filled: true,
                    fillColor: Color(0xFFD7E2D6),
                    border: OutlineInputBorder(),
                  ),
                  style: const TextStyle(fontFamily: 'PatrickHand'),
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 40, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  onPressed: () => _navigateToResults(context),
                  child: const Text(
                    'Enter',
                    style: TextStyle(
                      fontFamily: 'PatrickHand',
                      fontSize: 18,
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

class TabItem extends StatelessWidget {
  final IconData icon;
  final String label;

  const TabItem({super.key, required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (label == 'Home') {
          Navigator.push(
              context, MaterialPageRoute(builder: (_) => const HomePage()));
        } else if (label == 'My Elections') {
          Navigator.push(context,
              MaterialPageRoute(builder: (_) => const MyElectionsPage()));
        } else if (label == 'Join') {
          Navigator.push(context,
              MaterialPageRoute(builder: (_) => const JoinElectionPage()));
        }
      },
      child: Column(
        children: [
          Icon(icon, color: Colors.black),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.black,
              fontFamily: 'PatrickHand',
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
