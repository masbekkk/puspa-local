import 'package:local_flora_app/models/quiz_room.dart';
import 'package:local_flora_app/models/player.dart';
import 'package:local_flora_app/services/multiplayer_quiz_data_service.dart';
import 'package:uuid/uuid.dart';

/// Prototype Room Service - Fully offline dummy data service
/// 
/// This service provides all room functionality without any socket dependencies.
/// Perfect for prototyping and testing.
class PrototypeRoomService {
  static QuizRoom? _currentRoom;
  static String? _currentHostId;

  /// Create a room (fully offline)
  static QuizRoom createRoom({
    required String roomName,
    required String hostId,
    required int maxPlayers,
    required int questionCount,
    int? timeLimitPerQuestion,
    String? hostUsername,
  }) {
    final room = MultiplayerQuizDataService.createDummyRoom(
      roomId: const Uuid().v4(),
      roomName: roomName,
      hostId: hostId,
      hostUsername: hostUsername ?? 'Host',
      maxPlayers: maxPlayers,
      questionCount: questionCount,
    );
    
    _currentRoom = room;
    _currentHostId = hostId;
    
    return room;
  }

  /// Join a room (fully offline - just adds player to current room)
  static bool joinRoom({
    required String roomId,
    required String playerId,
    required String username,
  }) {
    if (_currentRoom == null || _currentRoom!.roomId != roomId) {
      return false; // Room not found
    }

    if (_currentRoom!.players.length >= _currentRoom!.maxPlayers) {
      return false; // Room full
    }

    // Check if player already exists
    if (_currentRoom!.players.any((p) => p.playerId == playerId || p.username == username)) {
      return false; // Username taken
    }

    final newPlayer = Player(
      playerId: playerId,
      username: username,
      score: 0,
      accuracy: 0.0,
    );

    final updatedPlayers = List<Player>.from(_currentRoom!.players)..add(newPlayer);
    _currentRoom = _currentRoom!.copyWith(players: updatedPlayers);
    
    return true;
  }

  /// Add dummy players automatically
  static void addDummyPlayers({int count = 2}) {
    if (_currentRoom == null) return;
    
    final dummyPlayers = MultiplayerQuizDataService.getDummyPlayers(count: count);
    final updatedPlayers = List<Player>.from(_currentRoom!.players)..addAll(dummyPlayers);
    _currentRoom = _currentRoom!.copyWith(players: updatedPlayers);
  }

  /// Get current room
  static QuizRoom? getCurrentRoom() => _currentRoom;

  /// Check if user is host
  static bool isHost(String playerId) => _currentHostId == playerId;

  /// Start quiz
  static bool startQuiz() {
    if (_currentRoom == null) return false;
    if (_currentRoom!.players.length < 2) return false;
    
    _currentRoom = _currentRoom!.copyWith(status: RoomStatus.inProgress);
    return true;
  }

  /// Leave room
  static void leaveRoom(String playerId) {
    if (_currentRoom == null) return;
    
    final updatedPlayers = _currentRoom!.players.where((p) => p.playerId != playerId).toList();
    
    if (updatedPlayers.isEmpty || playerId == _currentHostId) {
      // Room is empty or host left - clear room
      _currentRoom = null;
      _currentHostId = null;
    } else {
      _currentRoom = _currentRoom!.copyWith(players: updatedPlayers);
    }
  }

  /// Clear current room
  static void clearRoom() {
    _currentRoom = null;
    _currentHostId = null;
  }
}

