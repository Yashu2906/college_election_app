import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

// Dummy success page
class VoteSuccessPage extends StatelessWidget {
  const VoteSuccessPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F1DB),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 80),
            const SizedBox(height: 20),
            const Text("Vote submitted successfully!",
                style: TextStyle(fontSize: 24, fontFamily: 'PatrickHand')),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.popUntil(context, (route) => route.isFirst);
              },
              child: const Text("Back to Home"),
            )
          ],
        ),
      ),
    );
  }
}

class VotingPage extends StatelessWidget {
  final String electionId; // This is the election code
  final Map<String, dynamic> electionData;

  const VotingPage({
    super.key,
    required this.electionId,
    required this.electionData,
  });

  Future<void> _handleVote(
    BuildContext context,
    String candidateId,
    String candidateName,
  ) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("User not logged in.")),
      );
      return;
    }

    final voteDocRef = FirebaseFirestore.instance
        .collection('elections')
        .doc(electionId) // Use election code as ID
        .collection('votes')
        .doc(user.uid);

    final voteDoc = await voteDocRef.get();

    if (voteDoc.exists) {
      // Already voted
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("You have already voted.")),
      );
      return;
    }

    // Save vote under this user
    await voteDocRef.set({
      'candidateId': candidateId,
      'candidateName': candidateName,
      'votedAt': Timestamp.now(),
      'userId': user.uid,
    });

    // Increment vote count in the candidate's document
    final candidateRef = FirebaseFirestore.instance
        .collection('elections')
        .doc(electionId)
        .collection('candidates')
        .doc(candidateId);

    await candidateRef.update({
      'votes': FieldValue.increment(1),
    });

    // Navigate to success screen
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const VoteSuccessPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F1DB),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F1DB),
        elevation: 0,
        title: const Text(
          'You can vote now.',
          style: TextStyle(color: Colors.black, fontFamily: 'PatrickHand'),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: FutureBuilder<QuerySnapshot>(
        future: FirebaseFirestore.instance
            .collection('elections')
            .doc(electionId)
            .collection('candidates')
            .get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No candidates found."));
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Election Info
              Container(
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      electionData['title'] ?? 'Election Title',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'PatrickHand',
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Organizer: ${electionData['organizer'] ?? 'Unknown'}",
                      style: const TextStyle(fontFamily: 'PatrickHand'),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Description: ${electionData['description'] ?? 'No description'}",
                      style: const TextStyle(fontFamily: 'PatrickHand'),
                    ),
                  ],
                ),
              ),

              // Candidate List
              ...snapshot.data!.docs.map((doc) {
                final data = doc.data() as Map<String, dynamic>;
                final candidateId = doc.id;

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(data['name'] ?? 'Candidate Name',
                          style: const TextStyle(
                              fontSize: 18, fontFamily: 'PatrickHand')),
                      Text("Age: ${data['age'] ?? ''}",
                          style: const TextStyle(fontFamily: 'PatrickHand')),
                      const SizedBox(height: 8),
                      const Icon(Icons.person, size: 40),
                      const SizedBox(height: 8),
                      Text("Message: ${data['message'] ?? ''}",
                          style: const TextStyle(fontFamily: 'PatrickHand')),
                      Text("Description: ${data['description'] ?? ''}",
                          style: const TextStyle(fontFamily: 'PatrickHand')),
                      const SizedBox(height: 12),
                      Center(
                        child: ElevatedButton(
                          onPressed: () => _handleVote(
                            context,
                            candidateId,
                            data['name'] ?? 'Candidate',
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(40),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 40,
                              vertical: 12,
                            ),
                          ),
                          child: const Text("Vote",
                              style: TextStyle(
                                  fontFamily: 'PatrickHand',
                                  color: Colors.white)),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}
