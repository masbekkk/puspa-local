import 'package:local_flora_app/models/player.dart';
import 'package:local_flora_app/models/quiz_question.dart';

/// Room status enumeration
enum RoomStatus {
  waiting,
  inProgress,
  completed,
}

/// Quiz room model for multiplayer competitions
class QuizRoom {
  final String roomId;
  final String roomName;
  final String hostId;
  final List<Player> players;
  final List<QuizQuestion> questions;
  final RoomStatus status;
  final DateTime createdAt;
  final int maxPlayers;
  final int questionCount;
  final int? timeLimitPerQuestion;

  const QuizRoom({
    required this.roomId,
    required this.roomName,
    required this.hostId,
    required this.players,
    required this.questions,
    required this.status,
    required this.createdAt,
    required this.maxPlayers,
    required this.questionCount,
    this.timeLimitPerQuestion,
  });

  /// Create QuizRoom from JSON
  factory QuizRoom.fromJson(Map<String, dynamic> json) {
    return QuizRoom(
      roomId: json['roomId'] as String,
      roomName: json['roomName'] as String,
      hostId: json['hostId'] as String,
      players: (json['players'] as List?)
              ?.map((p) => Player.fromJson(p as Map<String, dynamic>))
              .toList() ??
          [],
      questions: (json['questions'] as List?)
              ?.map((q) => QuizQuestion.fromJson(q as Map<String, dynamic>))
              .toList() ??
          [],
      status: RoomStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => RoomStatus.waiting,
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
      maxPlayers: json['maxPlayers'] as int,
      questionCount: json['questionCount'] as int,
      timeLimitPerQuestion: json['timeLimitPerQuestion'] as int?,
    );
  }

  /// Convert QuizRoom to JSON
  Map<String, dynamic> toJson() {
    return {
      'roomId': roomId,
      'roomName': roomName,
      'hostId': hostId,
      'players': players.map((p) => p.toJson()).toList(),
      'questions': questions.map((q) => q.toJson()).toList(),
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'maxPlayers': maxPlayers,
      'questionCount': questionCount,
      'timeLimitPerQuestion': timeLimitPerQuestion,
    };
  }

  /// Check if room is full
  bool get isFull => players.length >= maxPlayers;

  /// Check if user is host
  bool isHost(String userId) => hostId == userId;

  /// Create a copy of QuizRoom with modified fields
  QuizRoom copyWith({
    String? roomId,
    String? roomName,
    String? hostId,
    List<Player>? players,
    List<QuizQuestion>? questions,
    RoomStatus? status,
    DateTime? createdAt,
    int? maxPlayers,
    int? questionCount,
    int? timeLimitPerQuestion,
  }) {
    return QuizRoom(
      roomId: roomId ?? this.roomId,
      roomName: roomName ?? this.roomName,
      hostId: hostId ?? this.hostId,
      players: players ?? this.players,
      questions: questions ?? this.questions,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      maxPlayers: maxPlayers ?? this.maxPlayers,
      questionCount: questionCount ?? this.questionCount,
      timeLimitPerQuestion: timeLimitPerQuestion ?? this.timeLimitPerQuestion,
    );
  }
}

