import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_flora_app/models/quiz_room.dart';
import 'package:local_flora_app/models/player.dart';
import 'package:local_flora_app/services/network_service.dart';
import 'package:local_flora_app/services/multiplayer_quiz_data_service.dart';
import 'package:uuid/uuid.dart';

/// Room state for multiplayer quiz
class RoomState {
  final QuizRoom? room;
  final bool isLoading;
  final String? error;
  final bool isHost;

  RoomState({
    this.room,
    this.isLoading = false,
    this.error,
    this.isHost = false,
  });

  RoomState copyWith({
    QuizRoom? room,
    bool? isLoading,
    String? error,
    bool? isHost,
  }) {
    return RoomState(
      room: room ?? this.room,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      isHost: isHost ?? this.isHost,
    );
  }

  bool get isInRoom => room != null;
  bool get canStartQuiz => isHost && room != null && room!.players.length >= 2;
}

/// Room notifier for managing room state
class RoomNotifier extends StateNotifier<RoomState> {
  final NetworkService _networkService;
  StreamSubscription<QuizRoom>? _roomUpdateSubscription;
  StreamSubscription<Player>? _playerJoinedSubscription;
  StreamSubscription<String>? _playerLeftSubscription;
  StreamSubscription<String>? _errorSubscription;

  RoomNotifier(this._networkService) : super(RoomState()) {
    _setupListeners();
  }

  void _setupListeners() {
    _roomUpdateSubscription = _networkService.roomUpdates.listen((room) {
      state = state.copyWith(room: room);
    });

    _playerJoinedSubscription = _networkService.playerJoined.listen((player) {
      if (state.room != null) {
        final updatedPlayers = List<Player>.from(state.room!.players)
          ..add(player);
        final updatedRoom = state.room!.copyWith(players: updatedPlayers);
        state = state.copyWith(room: updatedRoom);
      }
    });

    _playerLeftSubscription = _networkService.playerLeft.listen((playerId) {
      if (state.room != null) {
        final updatedPlayers = state.room!.players
            .where((p) => p.playerId != playerId)
            .toList();
        final updatedRoom = state.room!.copyWith(players: updatedPlayers);
        state = state.copyWith(room: updatedRoom);
      }
    });

    _errorSubscription = _networkService.errors.listen((error) {
      // When socket errors occur, add dummy players for prototyping
      if (state.room != null && error.toLowerCase().contains('timeout')) {
        _addDummyPlayersIfNeeded();
      }
      state = state.copyWith(error: error);
    });
  }

  /// Create a room
  /// For prototyping: Uses dummy data if server connection fails
  Future<void> createRoom({
    required String roomName,
    required String hostId,
    required int maxPlayers,
    required int questionCount,
    int? timeLimitPerQuestion,
    String? serverUrl,
    bool useDummyData = true, // Enable dummy data for prototyping
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      // Try to initialize connection
      bool connectionSuccess = false;
      try {
        if (!_networkService.isConnected) {
          final url = serverUrl ?? 'http://192.168.0.100:3000';
          await _networkService.initialize(url);
          connectionSuccess = _networkService.isConnected;
        } else {
          connectionSuccess = true;
        }
      } catch (e) {
        debugPrint('Network connection failed: $e');
        connectionSuccess = false;
      }

      // If connection failed and dummy data is enabled, create local room
      if (!connectionSuccess && useDummyData) {
        final dummyRoom = MultiplayerQuizDataService.createDummyRoom(
          roomId: const Uuid().v4(),
          roomName: roomName,
          hostId: hostId,
          hostUsername: 'Host',
          maxPlayers: maxPlayers,
          questionCount: questionCount,
        );
        
        // Set network service host flag for offline mode
        // This ensures startQuiz() checks pass
        _networkService.setHostStatus(true);
        // Set current room ID for offline mode
        _networkService.setCurrentRoomId(dummyRoom.roomId);
        
        state = state.copyWith(
          room: dummyRoom,
          isLoading: false,
          isHost: true,
          error: 'Using offline mode with dummy data. Server connection failed.',
        );
        return;
      }

      // Try to create room via network service
      final roomId = await _networkService.createRoom(
        roomName: roomName,
        hostId: hostId,
        maxPlayers: maxPlayers,
        questionCount: questionCount,
        timeLimitPerQuestion: timeLimitPerQuestion,
      );

      // Room will be updated via stream listener
      state = state.copyWith(
        isLoading: false,
        isHost: true,
      );
    } catch (e) {
      // Fallback to dummy data if network fails
      if (useDummyData) {
        final dummyRoom = MultiplayerQuizDataService.createDummyRoom(
          roomId: const Uuid().v4(),
          roomName: roomName,
          hostId: hostId,
          hostUsername: 'Host',
          maxPlayers: maxPlayers,
          questionCount: questionCount,
        );
        
        // Set network service host flag and room ID for offline mode
        _networkService.setHostStatus(true);
        _networkService.setCurrentRoomId(dummyRoom.roomId);
        
        state = state.copyWith(
          room: dummyRoom,
          isLoading: false,
          isHost: true,
          error: 'Using offline mode with dummy data. Server connection failed.',
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          error: e.toString(),
        );
      }
    }
  }

  /// Join a room
  Future<void> joinRoom({
    required String roomId,
    required String playerId,
    required String username,
    String? serverUrl,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      // Initialize connection if needed
      if (!_networkService.isConnected) {
        final url = serverUrl ?? 'http://192.168.0.100:3000';
        await _networkService.initialize(url);
      }

      await _networkService.joinRoom(
        roomId: roomId,
        playerId: playerId,
        username: username,
      );

      state = state.copyWith(
        isLoading: false,
        isHost: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  /// Leave room
  void leaveRoom() {
    _networkService.leaveRoom();
    state = RoomState();
  }

  /// Add dummy players to room for prototyping
  void _addDummyPlayersIfNeeded() {
    if (state.room == null) return;
    
    final currentPlayerCount = state.room!.players.length;
    final maxPlayers = state.room!.maxPlayers;
    
    // Add dummy players if we have less than 2 players
    if (currentPlayerCount < 2 && maxPlayers >= 2) {
      final dummyPlayers = MultiplayerQuizDataService.getDummyPlayers(
        count: (2 - currentPlayerCount).clamp(1, 5),
      );
      
      final updatedPlayers = List<Player>.from(state.room!.players)
        ..addAll(dummyPlayers);
      
      final updatedRoom = state.room!.copyWith(players: updatedPlayers);
      state = state.copyWith(room: updatedRoom);
    }
  }

  /// Manually add dummy players (for testing/prototyping)
  void addDummyPlayers({int count = 2}) {
    if (state.room == null) return;
    
    final dummyPlayers = MultiplayerQuizDataService.getDummyPlayers(count: count);
    final updatedPlayers = List<Player>.from(state.room!.players)
      ..addAll(dummyPlayers);
    
    final updatedRoom = state.room!.copyWith(players: updatedPlayers);
    state = state.copyWith(room: updatedRoom);
  }

  /// Start quiz (host only)
  void startQuiz() {
    if (!state.isHost) {
      throw Exception('Only host can start quiz');
    }
    
    if (!state.canStartQuiz) {
      throw Exception('Need at least 2 players to start quiz');
    }
    
    // If not connected to network or using dummy data, use offline mode
    final isOfflineMode = !_networkService.isConnected || 
                          state.error?.toLowerCase().contains('timeout') == true ||
                          state.error?.toLowerCase().contains('offline') == true;
    
    if (isOfflineMode) {
      // Offline mode: just update room status locally
      final updatedRoom = state.room!.copyWith(status: RoomStatus.inProgress);
      state = state.copyWith(room: updatedRoom);
    } else {
      // Online mode: use network service
      try {
        _networkService.startQuiz();
      } catch (e) {
        // If network fails, fall back to offline mode
        debugPrint('Network startQuiz failed, using offline mode: $e');
        final updatedRoom = state.room!.copyWith(status: RoomStatus.inProgress);
        state = state.copyWith(room: updatedRoom);
      }
    }
  }

  @override
  void dispose() {
    _roomUpdateSubscription?.cancel();
    _playerJoinedSubscription?.cancel();
    _playerLeftSubscription?.cancel();
    _errorSubscription?.cancel();
    super.dispose();
  }
}

/// Provider for room state
final networkServiceProvider = Provider<NetworkService>((ref) {
  final service = NetworkService();
  ref.onDispose(() => service.dispose());
  return service;
});

final roomProvider = StateNotifierProvider<RoomNotifier, RoomState>((ref) {
  final networkService = ref.watch(networkServiceProvider);
  return RoomNotifier(networkService);
});

