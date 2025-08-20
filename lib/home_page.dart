import 'package:college_election_app/create_election_page.dart';
import 'package:college_election_app/my_election_page.dart';
import 'package:college_election_app/notification_page.dart';
import 'package:college_election_app/results_page.dart';
import 'package:flutter/material.dart';
import 'package:college_election_app/join_election_page.dart';
import 'package:college_election_app/profile_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F1DB), // Match entire background
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F1DB),
        elevation: 0,
        title: const Text(
          'College Electi...',
          style: TextStyle(
            color: Colors.black,
            fontFamily: 'ComicNeue', // Use a fun handwritten style font
            fontWeight: FontWeight.w500,
            fontSize: 20,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications, color: Colors.black),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const NotificationPage()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.person, color: Colors.black),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfilePage()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          _buildNavBar(context),
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome to the College\nElection App',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w400,
                    fontFamily: 'ComicNeue', // Apply font match
                  ),
                ),
                SizedBox(height: 16),
                Text(
                  'Make your voice heard! Participate in the college election and choose your future leaders.',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'ComicNeue',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.black,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const CreateElectionPage(),
            ),
          );
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildNavBar(BuildContext context) {
    return Container(
      color: Colors.lightGreen[100],
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(Icons.home, 'Home', context, const HomePage(),
              isHome: true),
          _buildNavItem(Icons.how_to_vote, 'My Elections', context,
              const MyElectionsPage()),
          _buildNavItem(
              Icons.group_add, 'Join', context, const JoinElectionPage()),
          _buildNavItem(
              Icons.assessment, 'Result', context, const ResultsPage()),
        ],
      ),
    );
  }

  Widget _buildNavItem(
      IconData icon, String label, BuildContext context, Widget destinationPage,
      {bool isHome = false}) {
    return GestureDetector(
      onTap: () {
        if (isHome) {
          Navigator.popUntil(context, (route) => route.isFirst);
        } else {
          Navigator.push(
            context,
            PageRouteBuilder(
              pageBuilder: (context, animation, secondaryAnimation) =>
                  destinationPage,
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                const begin = Offset(1.0, 0.0);
                const end = Offset.zero;
                const curve = Curves.easeInOut;
                var tween = Tween(begin: begin, end: end)
                    .chain(CurveTween(curve: curve));
                return SlideTransition(
                    position: animation.drive(tween), child: child);
              },
            ),
          );
        }
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.black),
          const SizedBox(height: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.black,
              fontFamily: 'ComicNeue',
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
