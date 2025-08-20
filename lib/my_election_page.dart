import 'package:flutter/material.dart';
import 'home_page.dart';
import 'join_election_page.dart';
import 'results_page.dart';

class MyElectionsPage extends StatelessWidget {
  const MyElectionsPage({super.key});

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
          'My Elections',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontFamily: 'PatrickHand',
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
      body: Column(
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
          const Text(
            'My Elections',
            style: TextStyle(
              fontSize: 22,
              fontFamily: 'PatrickHand',
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF5DE),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.black26),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Election Code: 123456',
                    style: TextStyle(
                      fontFamily: 'PatrickHand',
                      fontSize: 18,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Description: College Election for CR Selection',
                    style: TextStyle(
                      fontFamily: 'PatrickHand',
                      fontSize: 16,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Post: Class Representative (CR)',
                    style: TextStyle(
                      fontFamily: 'PatrickHand',
                      fontSize: 16,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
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
            context,
            MaterialPageRoute(builder: (context) => const HomePage()),
          );
        } else if (label == 'Join') {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const JoinElectionPage()),
          );
        } else if (label == 'Result') {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ResultsPage()),
          );
        }
        // Do nothing for 'My Elections' since it's the current page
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
