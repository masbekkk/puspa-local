import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:local_flora_app/models/quiz_room.dart';
import 'package:local_flora_app/models/player.dart';

/// Message types for socket communication
enum MessageType {
  joinRoom,
  leaveRoom,
  playerJoined,
  playerLeft,
  startQuiz,
  questionStart,
  answerSubmit,
  scoreUpdate,
  quizComplete,
  error,
}

/// Network service for multiplayer quiz functionality
/// 
/// Handles socket communication for room creation, joining, and quiz synchronization.
class NetworkService {
  IO.Socket? _socket;
  String? _currentRoomId;
  bool _isHost = false;
  
  // Stream controllers for events
  final _roomUpdateController = StreamController<QuizRoom>.broadcast();
  final _playerJoinedController = StreamController<Player>.broadcast();
  final _playerLeftController = StreamController<String>.broadcast();
  final _quizStartController = StreamController<Map<String, dynamic>>.broadcast();
  final _questionStartController = StreamController<Map<String, dynamic>>.broadcast();
  final _scoreUpdateController = StreamController<Map<String, dynamic>>.broadcast();
  final _quizCompleteController = StreamController<Map<String, dynamic>>.broadcast();
  final _errorController = StreamController<String>.broadcast();

  // Public streams
  Stream<QuizRoom> get roomUpdates => _roomUpdateController.stream;
  Stream<Player> get playerJoined => _playerJoinedController.stream;
  Stream<String> get playerLeft => _playerLeftController.stream;
  Stream<Map<String, dynamic>> get quizStart => _quizStartController.stream;
  Stream<Map<String, dynamic>> get questionStart => _questionStartController.stream;
  Stream<Map<String, dynamic>> get scoreUpdate => _scoreUpdateController.stream;
  Stream<Map<String, dynamic>> get quizComplete => _quizCompleteController.stream;
  Stream<String> get errors => _errorController.stream;

  bool get isConnected => _socket?.connected ?? false;
  bool get isHost => _isHost;
  String? get currentRoomId => _currentRoomId;

  /// Set host status (for offline mode)
  void setHostStatus(bool isHost) {
    _isHost = isHost;
    debugPrint('Host status set to: $isHost');
  }

  /// Set current room ID (for offline mode)
  void setCurrentRoomId(String roomId) {
    _currentRoomId = roomId;
    debugPrint('Current room ID set to: $roomId');
  }

  /// Initialize socket connection
  Future<void> initialize(String serverUrl) async {
    try {
      _socket = IO.io(
        serverUrl,
        IO.OptionBuilder()
            .setTransports(['websocket'])
            .setTimeout(5000)
            .enableAutoConnect()
            .build(),
      );

      _setupEventHandlers();
      
      await _socket!.connect();
    } catch (e) {
      _errorController.add('Failed to connect: $e');
      rethrow;
    }
  }

  /// Setup socket event handlers
  void _setupEventHandlers() {
    _socket!.onConnect((_) {
      print('Socket connected');
    });

    _socket!.onDisconnect((_) {
      print('Socket disconnected');
      _errorController.add('Connection lost');
    });

    _socket!.onError((error) {
      print('Socket error: $error');
      _errorController.add('Connection error: $error');
    });

    // Room events
    _socket!.on('roomUpdate', (data) {
      try {
        final room = QuizRoom.fromJson(data as Map<String, dynamic>);
        _roomUpdateController.add(room);
      } catch (e) {
        print('Error parsing room update: $e');
      }
    });

    _socket!.on('playerJoined', (data) {
      try {
        final player = Player.fromJson(data as Map<String, dynamic>);
        _playerJoinedController.add(player);
      } catch (e) {
        print('Error parsing player joined: $e');
      }
    });

    _socket!.on('playerLeft', (data) {
      final playerId = data['playerId'] as String;
      _playerLeftController.add(playerId);
    });

    // Quiz events
    _socket!.on('quizStart', (data) {
      _quizStartController.add(data as Map<String, dynamic>);
    });

    _socket!.on('questionStart', (data) {
      _questionStartController.add(data as Map<String, dynamic>);
    });

    _socket!.on('scoreUpdate', (data) {
      _scoreUpdateController.add(data as Map<String, dynamic>);
    });

    _socket!.on('quizComplete', (data) {
      _quizCompleteController.add(data as Map<String, dynamic>);
    });

    _socket!.on('error', (data) {
      final errorMsg = data['message'] as String? ?? 'Unknown error';
      _errorController.add(errorMsg);
    });
  }

  /// Create a room (host)
  Future<String> createRoom({
    required String roomName,
    required String hostId,
    required int maxPlayers,
    required int questionCount,
    int? timeLimitPerQuestion,
  }) async {
    if (!isConnected) {
      throw Exception('Not connected to server');
    }

    final roomData = {
      'roomName': roomName,
      'hostId': hostId,
      'maxPlayers': maxPlayers,
      'questionCount': questionCount,
      'timeLimitPerQuestion': timeLimitPerQuestion,
    };

    final completer = Completer<String>();
    
    _socket!.emitWithAck('createRoom', roomData, ack: (response) {
      if (response['success'] == true) {
        final roomId = response['roomId'] as String;
        _currentRoomId = roomId;
        _isHost = true;
        completer.complete(roomId);
      } else {
        completer.completeError(response['error'] ?? 'Failed to create room');
      }
    });

    return completer.future.timeout(
      const Duration(seconds: 5),
      onTimeout: () => throw Exception('Create room timeout'),
    );
  }

  /// Join a room
  Future<void> joinRoom({
    required String roomId,
    required String playerId,
    required String username,
  }) async {
    if (!isConnected) {
      throw Exception('Not connected to server');
    }

    final joinData = {
      'roomId': roomId,
      'playerId': playerId,
      'username': username,
    };

    final completer = Completer<void>();
    
    _socket!.emitWithAck('joinRoom', joinData, ack: (response) {
      if (response['success'] == true) {
        _currentRoomId = roomId;
        _isHost = false;
        completer.complete();
      } else {
        completer.completeError(response['error'] ?? 'Failed to join room');
      }
    });

    await completer.future.timeout(
      const Duration(seconds: 5),
      onTimeout: () => throw Exception('Join room timeout'),
    );
  }

  /// Leave current room
  void leaveRoom() {
    if (_socket != null && _currentRoomId != null) {
      _socket!.emit('leaveRoom', {'roomId': _currentRoomId});
      _currentRoomId = null;
      _isHost = false;
    }
  }

  /// Start quiz (host only)
  void startQuiz() {
    // Allow start if we're in offline mode or if host check passes
    if (_currentRoomId == null) {
      throw Exception('Not in a room');
    }
    
    // If not connected, this is likely offline mode - allow it
    if (!isConnected) {
      debugPrint('Network not connected - allowing quiz start for offline mode');
      return;
    }
    
    // Online mode: check host status
    if (!_isHost) {
      throw Exception('Only host can start quiz');
    }
    
    _socket!.emit('startQuiz', {'roomId': _currentRoomId});
  }

  /// Send question to players (host only)
  void sendQuestion({
    required String questionId,
    required Map<String, dynamic> questionData,
  }) {
    if (!_isHost || _currentRoomId == null) {
      throw Exception('Only host can send questions');
    }
    _socket!.emit('questionStart', {
      'roomId': _currentRoomId,
      'questionId': questionId,
      'question': questionData,
    });
  }

  /// Submit answer
  void submitAnswer({
    required String questionId,
    required List<int> selectedAnswers,
  }) {
    if (_currentRoomId == null) {
      throw Exception('Not in a room');
    }
    _socket!.emit('answerSubmit', {
      'roomId': _currentRoomId,
      'questionId': questionId,
      'answers': selectedAnswers,
    });
  }

  /// Broadcast score update (host only)
  void broadcastScoreUpdate(Map<String, dynamic> scores) {
    if (!_isHost || _currentRoomId == null) {
      throw Exception('Only host can broadcast scores');
    }
    _socket!.emit('scoreUpdate', {
      'roomId': _currentRoomId,
      'scores': scores,
    });
  }

  /// Broadcast quiz completion (host only)
  void broadcastQuizComplete(Map<String, dynamic> results) {
    if (!_isHost || _currentRoomId == null) {
      throw Exception('Only host can complete quiz');
    }
    _socket!.emit('quizComplete', {
      'roomId': _currentRoomId,
      'results': results,
    });
  }

  /// Dispose resources
  void dispose() {
    leaveRoom();
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
    
    _roomUpdateController.close();
    _playerJoinedController.close();
    _playerLeftController.close();
    _quizStartController.close();
    _questionStartController.close();
    _scoreUpdateController.close();
    _quizCompleteController.close();
    _errorController.close();
  }
}

/// Simple local server implementation for testing
/// In production, this would be replaced with a proper backend server
class LocalServerConfig {
  // For local network testing
  // In production, replace with actual server URL
  static String getLocalServerUrl(String localIp, {int port = 3000}) {
    return 'http://$localIp:$port';
  }
  
  // Default server URL (for demo purposes)
  static const String defaultServerUrl = 'http://192.168.0.100:3000';
}

