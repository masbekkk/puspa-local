import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_flora_app/constants/routes.dart';
import 'package:local_flora_app/models/quiz_room.dart';
import 'package:local_flora_app/providers/room_provider.dart';
import 'package:local_flora_app/widgets/room_code_widget.dart';
import 'package:local_flora_app/widgets/player_list_widget.dart';
import 'package:local_flora_app/services/multiplayer_quiz_data_service.dart';
import 'package:uuid/uuid.dart';
import 'dart:async';

/// Waiting Room Screen
/// 
/// Shows room details, connected players, and host controls.
class WaitingRoomScreen extends ConsumerStatefulWidget {
  const WaitingRoomScreen({super.key});

  @override
  ConsumerState<WaitingRoomScreen> createState() => _WaitingRoomScreenState();
}

class _WaitingRoomScreenState extends ConsumerState<WaitingRoomScreen> {
  String? _currentPlayerId;
  Timer? _socketErrorTimer;

  @override
  void initState() {
    super.initState();
    _currentPlayerId = const Uuid().v4(); // In real app, get from shared preferences
    
    // Check for socket errors and add dummy players after a delay
    _socketErrorTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      final roomState = ref.read(roomProvider);
      if (roomState.room != null && 
          roomState.error != null && 
          roomState.error!.toLowerCase().contains('timeout') &&
          roomState.room!.players.length < 2) {
        ref.read(roomProvider.notifier).addDummyPlayers(count: 2);
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _socketErrorTimer?.cancel();
    super.dispose();
  }

  void _leaveRoom() {
    final roomNotifier = ref.read(roomProvider.notifier);
    roomNotifier.leaveRoom();
    if (mounted) {
      Navigator.popUntil(context, (route) => route.isFirst);
    }
  }

  void _startQuiz() {
    final roomState = ref.read(roomProvider);
    if (roomState.canStartQuiz) {
      final roomNotifier = ref.read(roomProvider.notifier);
      roomNotifier.startQuiz();
      // Navigation to quiz screen will happen via stream listener
    }
  }

  @override
  Widget build(BuildContext context) {
    final roomState = ref.watch(roomProvider);

    // Handle quiz start event
    ref.listen<RoomState>(roomProvider, (previous, next) {
      if (next.room?.status == RoomStatus.inProgress && mounted) {
        // For now, navigate to leaderboard with dummy data for prototyping
        // TODO: Navigate to actual multiplayer quiz screen when implemented
        final dummyLeaderboard = MultiplayerQuizDataService.createDummyLeaderboard(
          players: next.room!.players,
          questionCount: next.room!.questionCount,
        );
        Navigator.pushReplacementNamed(
          context,
          Routes.leaderboard,
          arguments: {
            'leaderboard': dummyLeaderboard,
            'currentPlayerId': _currentPlayerId,
          },
        );
      }
    });

    if (roomState.room == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              const Text('Loading room...'),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _leaveRoom,
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      );
    }

    final room = roomState.room!;
    final isHost = roomState.isHost;

    return Scaffold(
      appBar: AppBar(
        title: Text(room.roomName),
        actions: [
          IconButton(
            icon: const Icon(Icons.exit_to_app),
            onPressed: _leaveRoom,
            tooltip: 'Leave Room',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Room Code
            RoomCodeWidget(roomCode: room.roomId),
            const SizedBox(height: 24),
            // Room Info
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.info_outline),
                        const SizedBox(width: 8),
                        Text(
                          'Room Settings',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildInfoRow(
                      context,
                      'Questions',
                      '${room.questionCount}',
                      Icons.quiz,
                    ),
                    _buildInfoRow(
                      context,
                      'Max Players',
                      '${room.players.length}/${room.maxPlayers}',
                      Icons.group,
                    ),
                    if (room.timeLimitPerQuestion != null)
                      _buildInfoRow(
                        context,
                        'Time Limit',
                        '${room.timeLimitPerQuestion}s per question',
                        Icons.timer,
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Players List
            Text(
              'Players (${room.players.length}/${room.maxPlayers})',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            PlayerListWidget(
              players: room.players,
              currentPlayerId: _currentPlayerId,
            ),
            const SizedBox(height: 24),
            // Host Controls
            if (isHost) ...[
              // Show error message if socket errors
              if (roomState.error != null && roomState.error!.toLowerCase().contains('timeout'))
                Card(
                  color: Colors.blue.withOpacity(0.1),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.wifi_off, color: Colors.blue),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Using offline mode with dummy players',
                                style: TextStyle(color: Colors.blue[900], fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton.icon(
                          onPressed: () {
                            ref.read(roomProvider.notifier).addDummyPlayers(count: 2);
                          },
                          icon: const Icon(Icons.person_add),
                          label: const Text('Add Dummy Players'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (room.players.length < 2 && !(roomState.error?.toLowerCase().contains('timeout') ?? false))
                Card(
                  color: Colors.orange.withOpacity(0.1),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(Icons.info, color: Colors.orange),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Waiting for at least 2 players to start',
                            style: TextStyle(color: Colors.orange[900]),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (room.players.length >= 2)
                ElevatedButton.icon(
                  onPressed: roomState.canStartQuiz ? _startQuiz : null,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Start Quiz'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
            ] else
              Card(
                color: Colors.blue.withOpacity(0.1),
                child: const Padding(
                  padding: EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.hourglass_empty, color: Colors.blue),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Waiting for host to start the quiz...',
                          style: TextStyle(color: Colors.blue),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: TextStyle(color: Colors.grey[600]),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

