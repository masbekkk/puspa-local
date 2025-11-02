/// Player model for multiplayer quiz competitions
class Player {
  final String playerId;
  final String username;
  int score;
  double accuracy;
  final Map<String, bool> answers; // questionId -> isCorrect
  final DateTime joinedAt;

  Player({
    required this.playerId,
    required this.username,
    this.score = 0,
    this.accuracy = 0.0,
    Map<String, bool>? answers,
    DateTime? joinedAt,
  })  : answers = answers ?? {},
        joinedAt = joinedAt ?? DateTime.now();

  /// Create Player from JSON
  factory Player.fromJson(Map<String, dynamic> json) {
    return Player(
      playerId: json['playerId'] as String,
      username: json['username'] as String,
      score: json['score'] as int? ?? 0,
      accuracy: (json['accuracy'] as num?)?.toDouble() ?? 0.0,
      answers: json['answers'] != null
          ? Map<String, bool>.from(json['answers'] as Map)
          : {},
      joinedAt: json['joinedAt'] != null
          ? DateTime.parse(json['joinedAt'] as String)
          : DateTime.now(),
    );
  }

  /// Convert Player to JSON
  Map<String, dynamic> toJson() {
    return {
      'playerId': playerId,
      'username': username,
      'score': score,
      'accuracy': accuracy,
      'answers': answers,
      'joinedAt': joinedAt.toIso8601String(),
    };
  }

  /// Update accuracy based on answers
  void updateAccuracy() {
    if (answers.isEmpty) {
      accuracy = 0.0;
      return;
    }
    final correctCount = answers.values.where((isCorrect) => isCorrect).length;
    accuracy = (correctCount / answers.length) * 100;
  }

  /// Create a copy of Player with modified fields
  Player copyWith({
    String? playerId,
    String? username,
    int? score,
    double? accuracy,
    Map<String, bool>? answers,
    DateTime? joinedAt,
  }) {
    return Player(
      playerId: playerId ?? this.playerId,
      username: username ?? this.username,
      score: score ?? this.score,
      accuracy: accuracy ?? this.accuracy,
      answers: answers ?? this.answers,
      joinedAt: joinedAt ?? this.joinedAt,
    );
  }
}

