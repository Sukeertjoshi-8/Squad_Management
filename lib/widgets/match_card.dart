import 'package:flutter/material.dart';
import '../theme/colors.dart';

class MatchCard extends StatelessWidget {
  final String matchId;
  final String title;
  final String location;
  final String time;
  final int confirmedPlayers;
  final int totalPlayers;

  const MatchCard({
    super.key,
    required this.matchId,
    required this.title,
    required this.location,
    required this.time,
    required this.confirmedPlayers,
    required this.totalPlayers,
  });

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: matchId,
      child: Material(
        color: Colors.transparent,
        child: Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              // The Turf Green RSVP Badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.turfGreen.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$confirmedPlayers/$totalPlayers In',
                  style: const TextStyle(
                    color: AppColors.turfGreen,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            location,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            time,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
      ), // closes Material
    ),  // closes Hero
    );
  }
}
