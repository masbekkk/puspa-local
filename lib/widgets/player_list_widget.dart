import 'package:flutter/material.dart';
import 'package:local_flora_app/models/player.dart';

/// Player List Widget
/// 
/// Displays list of players in a room with their status and scores.
class PlayerListWidget extends StatelessWidget {
  final List<Player> players;
  final String? currentPlayerId;
  final bool showScores;

  const PlayerListWidget({
    super.key,
    required this.players,
    this.currentPlayerId,
    this.showScores = false,
  });

  @override
  Widget build(BuildContext context) {
    if (players.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            'Waiting for players to join...',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      itemCount: players.length,
      itemBuilder: (context, index) {
        final player = players[index];
        final isCurrentPlayer = player.playerId == currentPlayerId;

        return Card(
          color: isCurrentPlayer
              ? Theme.of(context).primaryColor.withOpacity(0.1)
              : null,
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: isCurrentPlayer
                  ? Theme.of(context).primaryColor
                  : Colors.grey,
              child: Text(
                player.username[0].toUpperCase(),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text(
              player.username,
              style: TextStyle(
                fontWeight: isCurrentPlayer ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            subtitle: Text(
              'Joined ${_formatTime(player.joinedAt)}',
              style: TextStyle(fontSize: 12),
            ),
            trailing: showScores
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${player.score} pts',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      if (player.accuracy > 0)
                        Text(
                          '${player.accuracy.toStringAsFixed(0)}%',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                    ],
                  )
                : isCurrentPlayer
                    ? Chip(
                        label: const Text('You'),
                        backgroundColor: Theme.of(context).primaryColor.withOpacity(0.2),
                      )
                    : null,
          ),
        );
      },
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);

    if (difference.inMinutes < 1) {
      return 'just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }
}

