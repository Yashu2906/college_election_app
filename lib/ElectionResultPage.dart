import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ElectionResultPage extends StatefulWidget {
  final String electionCode;
  final String password;

  const ElectionResultPage({
    super.key,
    required this.electionCode,
    required this.password,
  });

  @override
  State<ElectionResultPage> createState() => _ElectionResultPageState();
}

class _ElectionResultPageState extends State<ElectionResultPage> {
  String? _electionDocId;

  Future<List<Map<String, dynamic>>> _fetchCandidatesWithVotes() async {
    // Step 1: Find election document where code == electionCode
    final querySnapshot = await FirebaseFirestore.instance
        .collection('elections')
        .where('code', isEqualTo: widget.electionCode)
        .get();

    if (querySnapshot.docs.isEmpty) {
      throw Exception('Election not found');
    }

    final electionDoc = querySnapshot.docs.first;

    // Check password match
    if (electionDoc['password'] != widget.password) {
      throw Exception('Invalid password');
    }

    _electionDocId = electionDoc.id;

    // Step 2: Fetch candidates
    final candidatesSnapshot = await FirebaseFirestore.instance
        .collection('elections')
        .doc(_electionDocId)
        .collection('candidates')
        .get();

    final candidates = candidatesSnapshot.docs.map((doc) {
      final data = doc.data();
      return {
        'name': data['name'] ?? 'Unknown',
        'votes': data.containsKey('votes') ? data['votes'] as int : 0,
      };
    }).toList();

    return candidates;
  }

  int _getTotalVotes(List<Map<String, dynamic>> candidates) {
    return candidates.fold<int>(
        0, (sum, candidate) => sum + (candidate['votes'] as int));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F1DB),
      appBar: AppBar(
        backgroundColor: const Color(0xFFCDE9BA),
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Text(
          'Election Results',
          style: TextStyle(
            color: Colors.black,
            fontFamily: 'PatrickHand',
            fontSize: 24,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _fetchCandidatesWithVotes(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No candidates found.'));
          }

          final candidates = snapshot.data!;
          final totalVotes = _getTotalVotes(candidates);

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Results',
                  style: TextStyle(
                    fontSize: 22,
                    fontFamily: 'PatrickHand',
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Election Code: ${widget.electionCode}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontFamily: 'PatrickHand',
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: ListView.builder(
                    itemCount: candidates.length,
                    itemBuilder: (context, index) {
                      final candidate = candidates[index];
                      final name = candidate['name'];
                      final votes = candidate['votes'];
                      final percent = totalVotes == 0
                          ? 0
                          : (votes / totalVotes * 100).round();

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: _buildCandidateBar(
                          name: name,
                          votes: '$votes votes',
                          percent: '$percent%',
                          color:
                              Colors.primaries[index % Colors.primaries.length],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCandidateBar({
    required String name,
    required String votes,
    required String percent,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.person, size: 26),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                name,
                style: const TextStyle(
                  fontSize: 18,
                  fontFamily: 'PatrickHand',
                ),
              ),
            ),
            Text(
              votes,
              style: const TextStyle(
                fontSize: 16,
                fontFamily: 'PatrickHand',
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Stack(
          children: [
            Container(
              height: 12,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            FractionallySizedBox(
              widthFactor: double.tryParse(percent.replaceAll('%', ''))! / 100,
              child: Container(
                height: 12,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            Positioned(
              right: 8,
              top: -2,
              child: Text(
                percent,
                style: const TextStyle(
                  fontSize: 14,
                  fontFamily: 'PatrickHand',
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
