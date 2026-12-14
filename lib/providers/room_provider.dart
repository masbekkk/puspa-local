import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_flora_app/models/quiz_room.dart';
import 'package:local_flora_app/models/player.dart';
import 'package:local_flora_app/services/network_service.dart';
import 'package:local_flora_app/services/multiplayer_quiz_data_service.dart';
import 'package:local_flora_app/services/prototype_room_service.dart';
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
    // Only set up network listeners if not in prototype mode
    // For prototype mode, we use PrototypeRoomService which doesn't need listeners
    _roomUpdateSubscription = _networkService.roomUpdates.listen((room) {
      // Only update if we're not using prototype mode
      if (state.error == null || !state.error!.toLowerCase().contains('prototype')) {
        state = state.copyWith(room: room);
      }
    });

    _playerJoinedSubscription = _networkService.playerJoined.listen((player) {
      if (state.room != null && (state.error == null || !state.error!.toLowerCase().contains('prototype'))) {
        final updatedPlayers = List<Player>.from(state.room!.players)
          ..add(player);
        final updatedRoom = state.room!.copyWith(players: updatedPlayers);
        state = state.copyWith(room: updatedRoom);
      }
    });

    _playerLeftSubscription = _networkService.playerLeft.listen((playerId) {
      if (state.room != null && (state.error == null || !state.error!.toLowerCase().contains('prototype'))) {
        final updatedPlayers = state.room!.players
            .where((p) => p.playerId != playerId)
            .toList();
        final updatedRoom = state.room!.copyWith(players: updatedPlayers);
        state = state.copyWith(room: updatedRoom);
      }
    });

    // Ignore socket errors in prototype mode
    _errorSubscription = _networkService.errors.listen((error) {
      // Only show errors if not in prototype mode
      if (state.error == null || !state.error!.toLowerCase().contains('prototype')) {
        state = state.copyWith(error: error);
      }
    });
  }

  /// Create a room
  /// For prototyping: Uses fully offline prototype service (no socket dependencies)
  Future<void> createRoom({
    required String roomName,
    required String hostId,
    required int maxPlayers,
    required int questionCount,
    int? timeLimitPerQuestion,
    String? serverUrl,
    bool usePrototypeMode = true, // Use fully offline prototype mode (no sockets)
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    // Use prototype mode (fully offline, no sockets)
    if (usePrototypeMode) {
      final room = PrototypeRoomService.createRoom(
        roomName: roomName,
        hostId: hostId,
        maxPlayers: maxPlayers,
        questionCount: questionCount,
        timeLimitPerQuestion: timeLimitPerQuestion,
        hostUsername: 'Host',
      );
      
      state = state.copyWith(
        room: room,
        isLoading: false,
        isHost: true,
        error: null,
      );
      return;
    }

    // Original network-based code (kept for future use)
    try {
      if (!_networkService.isConnected) {
        final url = serverUrl ?? 'http://192.168.0.100:3000';
        await _networkService.initialize(url);
      }

      final roomId = await _networkService.createRoom(
        roomName: roomName,
        hostId: hostId,
        maxPlayers: maxPlayers,
        questionCount: questionCount,
        timeLimitPerQuestion: timeLimitPerQuestion,
      );

      state = state.copyWith(
        isLoading: false,
        isHost: true,
      );
    } catch (e) {
      // Fallback to prototype mode
      final room = PrototypeRoomService.createRoom(
        roomName: roomName,
        hostId: hostId,
        maxPlayers: maxPlayers,
        questionCount: questionCount,
        timeLimitPerQuestion: timeLimitPerQuestion,
      );
      
      state = state.copyWith(
        room: room,
        isLoading: false,
        isHost: true,
        error: 'Using prototype mode (fully offline).',
      );
    }
  }

  /// Join a room (fully offline prototype mode)
  Future<void> joinRoom({
    required String roomId,
    required String playerId,
    required String username,
    String? serverUrl,
    bool usePrototypeMode = true, // Use fully offline prototype mode
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    // Use prototype mode (fully offline, no sockets)
    if (usePrototypeMode) {
      final success = PrototypeRoomService.joinRoom(
        roomId: roomId,
        playerId: playerId,
        username: username,
      );
      
      if (success) {
        final room = PrototypeRoomService.getCurrentRoom();
        if (room != null) {
          state = state.copyWith(
            room: room,
            isLoading: false,
            isHost: PrototypeRoomService.isHost(playerId),
            error: null,
          );
        } else {
          state = state.copyWith(
            isLoading: false,
            error: 'Room not found or full',
          );
        }
      } else {
        state = state.copyWith(
          isLoading: false,
          error: 'Failed to join room. Room may be full or not found.',
        );
      }
      return;
    }

    // Original network-based code (kept for future use)
    try {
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
  void leaveRoom({String? playerId}) {
    if (state.room != null && playerId != null) {
      PrototypeRoomService.leaveRoom(playerId);
      final updatedRoom = PrototypeRoomService.getCurrentRoom();
      if (updatedRoom != null) {
        state = state.copyWith(room: updatedRoom);
        return;
      }
    }
    PrototypeRoomService.clearRoom();
    state = RoomState();
  }

  /// Add dummy players to room for prototyping
  void _addDummyPlayersIfNeeded() {
    if (state.room == null) return;
    
    final currentPlayerCount = state.room!.players.length;
    final maxPlayers = state.room!.maxPlayers;
    
    // Add dummy players if we have less than 2 players
    if (currentPlayerCount < 2 && maxPlayers >= 2) {
      PrototypeRoomService.addDummyPlayers(count: 2 - currentPlayerCount);
      final updatedRoom = PrototypeRoomService.getCurrentRoom();
      if (updatedRoom != null) {
        state = state.copyWith(room: updatedRoom);
      }
    }
  }

  /// Manually add dummy players (for testing/prototyping)
  void addDummyPlayers({int count = 2}) {
    if (state.room == null) return;
    
    PrototypeRoomService.addDummyPlayers(count: count);
    final updatedRoom = PrototypeRoomService.getCurrentRoom();
    if (updatedRoom != null) {
      state = state.copyWith(room: updatedRoom);
    }
  }

  /// Start quiz (host only)
  void startQuiz() {
    if (!state.isHost) {
      throw Exception('Only host can start quiz');
    }
    
    if (!state.canStartQuiz) {
      throw Exception('Need at least 2 players to start quiz');
    }
    
    // Use prototype service (fully offline, no sockets)
    final success = PrototypeRoomService.startQuiz();
    if (success) {
      final updatedRoom = PrototypeRoomService.getCurrentRoom();
      if (updatedRoom != null) {
        state = state.copyWith(room: updatedRoom);
      }
    } else {
      throw Exception('Failed to start quiz');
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

