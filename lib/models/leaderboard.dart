import 'package:local_flora_app/models/player.dart';

/// Leaderboard entry
class LeaderboardEntry {
  final Player player;
  final int rank;
  final int previousRank; // For animation purposes

  LeaderboardEntry({
    required this.player,
    required this.rank,
    this.previousRank = 0,
  });

  LeaderboardEntry copyWith({
    Player? player,
    int? rank,
    int? previousRank,
  }) {
    return LeaderboardEntry(
      player: player ?? this.player,
      rank: rank ?? this.rank,
      previousRank: previousRank ?? this.previousRank,
    );
  }
}

/// Leaderboard model
class Leaderboard {
  final List<LeaderboardEntry> entries;
  final DateTime lastUpdated;

  Leaderboard({
    required this.entries,
    DateTime? lastUpdated,
  }) : lastUpdated = lastUpdated ?? DateTime.now();

  /// Create leaderboard from players list
  factory Leaderboard.fromPlayers(List<Player> players, {Map<String, int>? previousRanks}) {
    // Sort players by score (descending), then by accuracy
    final sortedPlayers = List<Player>.from(players)
      ..sort((a, b) {
        if (a.score != b.score) {
          return b.score.compareTo(a.score);
        }
        return b.accuracy.compareTo(a.accuracy);
      });

    final entries = sortedPlayers.asMap().entries.map((entry) {
      final index = entry.key;
      final player = entry.value;
      final rank = index + 1;
      final previousRank = previousRanks?[player.playerId] ?? rank;

      return LeaderboardEntry(
        player: player,
        rank: rank,
        previousRank: previousRank,
      );
    }).toList();

    return Leaderboard(entries: entries);
  }

  /// Get top N players
  List<LeaderboardEntry> topPlayers(int n) {
    return entries.take(n).toList();
  }

  /// Get player rank
  int? getPlayerRank(String playerId) {
    final entry = entries.firstWhere(
      (e) => e.player.playerId == playerId,
      orElse: () => throw StateError('Player not found'),
    );
    return entry.rank;
  }

  /// Check if there are rank changes
  bool hasRankChanges() {
    return entries.any((e) => e.rank != e.previousRank);
  }
}

