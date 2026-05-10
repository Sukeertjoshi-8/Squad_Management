import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../widgets/match_card.dart';
import 'create_match.dart';
import 'match_details.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0, // Removes the drop shadow from the top bar
        title: const Text(
          'Upcoming Matches',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
      ),
      // Here is your extended floating action button!
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const CreateMatchScreen(),
            ),
          );
        },
        backgroundColor: AppColors.turfGreen,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Create Match',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      // This ListView allows the screen to scroll
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 3,
        itemBuilder: (context, index) {
          final matchId = 'match_${index + 1}';
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MatchDetailsScreen(matchId: matchId),
                ),
              );
            },
            child: MatchCard(
              matchId: matchId,
              title: 'Friday Night 8v8',
              location: 'Tonight',
              time: '8:00 PM – 10:00 PM',
              confirmedPlayers: 11,
              totalPlayers: 14,
            ),
          );
        },
      ),
    );
  }
}
