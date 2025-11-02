import 'package:flutter/material.dart';
import 'package:local_flora_app/models/leaderboard.dart';
import 'package:local_flora_app/models/player.dart';
import 'package:local_flora_app/widgets/leaderboard_widget.dart';
import 'package:local_flora_app/services/multiplayer_quiz_data_service.dart';

/// Leaderboard Screen
/// 
/// Displays final leaderboard after quiz completion.
class LeaderboardScreen extends StatelessWidget {
  final Leaderboard? leaderboard;
  final String? currentPlayerId;
  final bool useDummyData;

  const LeaderboardScreen({
    super.key,
    this.leaderboard,
    this.currentPlayerId,
    this.useDummyData = false,
  });

  @override
  Widget build(BuildContext context) {
    final leaderboardToShow = leaderboard ?? 
        (useDummyData ? MultiplayerQuizDataService.createDummyLeaderboardQuick() : null);

    if (leaderboardToShow == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Leaderboard'),
        ),
        body: const Center(
          child: Text('No leaderboard data available'),
        ),
      );
    }

    final winner = leaderboardToShow.entries.isNotEmpty 
        ? leaderboardToShow.entries.first.player 
        : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Final Leaderboard'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Winner announcement
            if (winner != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.amber.shade400,
                      Colors.orange.shade400,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.emoji_events,
                      size: 64,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Winner!',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      winner.username,
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${winner.score} points • ${winner.accuracy.toStringAsFixed(1)}% accuracy',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            // Leaderboard
            Padding(
              padding: const EdgeInsets.all(16),
              child: LeaderboardWidget(
                leaderboard: leaderboardToShow,
                currentPlayerId: currentPlayerId,
              ),
            ),
            // Action buttons
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.popUntil(
                        context,
                        (route) => route.isFirst,
                      ),
                      icon: const Icon(Icons.home),
                      label: const Text('Home'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        // Could navigate to create new room or retry quiz
                        Navigator.popUntil(context, (route) => route.isFirst);
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Play Again'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

