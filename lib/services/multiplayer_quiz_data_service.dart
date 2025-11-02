import 'package:local_flora_app/models/quiz_question.dart';
import 'package:local_flora_app/models/quiz_room.dart';
import 'package:local_flora_app/models/player.dart';
import 'package:local_flora_app/models/flora.dart';
import 'package:local_flora_app/models/leaderboard.dart';

/// Service for providing dummy/mock data for multiplayer quiz competitions
/// Used for prototyping and testing purposes
class MultiplayerQuizDataService {
  /// Get dummy quiz questions for multiplayer competition
  /// Returns a mix of different question types about various flora
  static List<QuizQuestion> getDummyQuizQuestions() {
    return [
      // Question 1: Multiple Choice - Rose
      QuizQuestion(
        id: 'mq_1',
        floraId: 'flora_rose',
        question: 'What is the scientific name of the Rose?',
        type: QuestionType.multipleChoice,
        options: [
          'Rosa damascena',
          'Rosa rubiginosa',
          'Rosa gallica',
          'All of the above',
        ],
        correctAnswers: [3], // All of the above
        explanation: 'Rose belongs to the genus Rosa, and there are many species including Rosa damascena, Rosa rubiginosa, and Rosa gallica.',
      ),
      
      // Question 2: True/False - Lavender
      QuizQuestion(
        id: 'mq_2',
        floraId: 'flora_lavender',
        question: 'Lavender is native to the Mediterranean region.',
        type: QuestionType.trueFalse,
        options: ['True', 'False'],
        correctAnswers: [0], // True
        explanation: 'Yes, lavender is native to the Mediterranean, Middle East, and India. It thrives in sunny, dry climates.',
      ),
      
      // Question 3: Multiple Answer - Ginger
      QuizQuestion(
        id: 'mq_3',
        floraId: 'flora_ginger',
        question: 'Which of the following are health benefits of Ginger? (Select all that apply)',
        type: QuestionType.multipleAnswer,
        options: [
          'Aids digestion',
          'Reduces nausea',
          'Anti-inflammatory properties',
          'Cures all diseases',
        ],
        correctAnswers: [0, 1, 2], // First three options
        explanation: 'Ginger has been shown to aid digestion, reduce nausea, and has anti-inflammatory properties. However, it does not cure all diseases.',
      ),
      
      // Question 4: Multiple Choice - General Flora
      QuizQuestion(
        id: 'mq_4',
        floraId: 'flora_general',
        question: 'What is the primary function of chlorophyll in plants?',
        type: QuestionType.multipleChoice,
        options: [
          'To give plants their green color',
          'To absorb sunlight for photosynthesis',
          'To transport water',
          'To store food',
        ],
        correctAnswers: [1], // Absorb sunlight for photosynthesis
        explanation: 'Chlorophyll absorbs light energy from the sun and uses it to convert carbon dioxide and water into glucose through photosynthesis.',
      ),
      
      // Question 5: True/False - General Flora
      QuizQuestion(
        id: 'mq_5',
        floraId: 'flora_general',
        question: 'All plants produce oxygen during the day and carbon dioxide at night.',
        type: QuestionType.trueFalse,
        options: ['True', 'False'],
        correctAnswers: [1], // False
        explanation: 'While plants do produce oxygen during photosynthesis (day), they continuously respire and produce carbon dioxide both day and night.',
      ),
      
      // Question 6: Multiple Choice - Rose
      QuizQuestion(
        id: 'mq_6',
        floraId: 'flora_rose',
        question: 'What is the best time to plant roses?',
        type: QuestionType.multipleChoice,
        options: [
          'Mid-summer',
          'Late fall or early spring',
          'Mid-winter',
          'Any time of year',
        ],
        correctAnswers: [1], // Late fall or early spring
        explanation: 'Roses should be planted in late fall (after leaves drop) or early spring (before leaves emerge) when they are dormant.',
      ),
      
      // Question 7: Multiple Answer - Lavender
      QuizQuestion(
        id: 'mq_7',
        floraId: 'flora_lavender',
        question: 'Lavender can be used for which purposes? (Select all that apply)',
        type: QuestionType.multipleAnswer,
        options: [
          'Aromatherapy',
          'Cooking',
          'Skin care',
          'Furniture making',
        ],
        correctAnswers: [0, 1, 2], // First three options
        explanation: 'Lavender is commonly used in aromatherapy, cooking (especially in French cuisine), and skin care products. It is not typically used for furniture making.',
      ),
      
      // Question 8: Multiple Choice - Ginger
      QuizQuestion(
        id: 'mq_8',
        floraId: 'flora_ginger',
        question: 'Which part of the ginger plant is most commonly used?',
        type: QuestionType.multipleChoice,
        options: [
          'The leaves',
          'The root (rhizome)',
          'The flowers',
          'The seeds',
        ],
        correctAnswers: [1], // The root (rhizome)
        explanation: 'The ginger root, actually a rhizome (underground stem), is the most commonly used part of the plant for culinary and medicinal purposes.',
      ),
      
      // Question 9: True/False - General Flora
      QuizQuestion(
        id: 'mq_9',
        floraId: 'flora_general',
        question: 'Plants can communicate with each other through chemical signals.',
        type: QuestionType.trueFalse,
        options: ['True', 'False'],
        correctAnswers: [0], // True
        explanation: 'Yes! Plants can communicate through chemical signals (volatile organic compounds) to warn neighboring plants of threats or attract beneficial insects.',
      ),
      
      // Question 10: Multiple Choice - General Flora
      QuizQuestion(
        id: 'mq_10',
        floraId: 'flora_general',
        question: 'What is the largest flower in the world?',
        type: QuestionType.multipleChoice,
        options: [
          'Sunflower',
          'Rafflesia arnoldii',
          'Lotus',
          'Hibiscus',
        ],
        correctAnswers: [1], // Rafflesia arnoldii
        explanation: 'The Rafflesia arnoldii, found in Southeast Asia, produces the largest individual flower, which can be over 3 feet (1 meter) in diameter.',
      ),
    ];
  }

  /// Get a subset of dummy questions (for quick testing)
  static List<QuizQuestion> getDummyQuizQuestionsShort() {
    return getDummyQuizQuestions().take(5).toList();
  }

  /// Create a dummy quiz room for testing
  static QuizRoom createDummyRoom({
    String? roomId,
    String? roomName,
    String? hostId,
    String? hostUsername,
    int? maxPlayers,
    int? questionCount,
  }) {
    final questions = questionCount != null && questionCount <= 5
        ? getDummyQuizQuestionsShort()
        : getDummyQuizQuestions();
    
    return QuizRoom(
      roomId: roomId ?? 'ROOM_${DateTime.now().millisecondsSinceEpoch}',
      roomName: roomName ?? 'Practice Room',
      hostId: hostId ?? 'host_${DateTime.now().millisecondsSinceEpoch}',
      players: [
        Player(
          playerId: hostId ?? 'host_${DateTime.now().millisecondsSinceEpoch}',
          username: hostUsername ?? 'Host',
          score: 0,
          accuracy: 0.0,
        ),
      ],
      questions: questions.take(questionCount ?? questions.length).toList(),
      status: RoomStatus.waiting,
      createdAt: DateTime.now(),
      maxPlayers: maxPlayers ?? 10,
      questionCount: questionCount ?? questions.length,
      timeLimitPerQuestion: 30, // 30 seconds per question
    );
  }

  /// Get dummy players for testing (simulates multiple players joining)
  static List<Player> getDummyPlayers({int count = 5}) {
    final dummyNames = [
      'Alice',
      'Bob',
      'Charlie',
      'Diana',
      'Eve',
      'Frank',
      'Grace',
      'Henry',
      'Iris',
      'Jack',
    ];

    return List.generate(
      count.clamp(1, dummyNames.length),
      (index) => Player(
        playerId: 'player_${index + 1}',
        username: dummyNames[index],
        score: (index * 10) % 100, // Varied scores for testing
        accuracy: (50 + (index * 5)).toDouble(),
        joinedAt: DateTime.now().subtract(Duration(minutes: index)),
      ),
    );
  }

  /// Get a sample flora with quiz questions for testing
  static Flora getDummyFloraWithQuestions() {
    return Flora(
      id: 'flora_test',
      commonName: 'Test Plant',
      scientificName: 'Plantus Testicus',
      description: 'A sample plant for testing multiplayer quiz functionality.',
      healthBenefits: [
        'Test benefit 1',
        'Test benefit 2',
      ],
      habitat: 'Test habitat',
      imageUrl: '',
      arContentUrl: 'https://example.com/test-ar',
      quizQuestions: getDummyQuizQuestionsShort(),
    );
  }

  /// Shuffle questions for variety in competitions
  static List<QuizQuestion> shuffleQuestions(List<QuizQuestion> questions) {
    final shuffled = List<QuizQuestion>.from(questions);
    shuffled.shuffle();
    return shuffled;
  }

  /// Create dummy leaderboard with players and scores
  /// Simulates a completed quiz with varied scores
  static Leaderboard createDummyLeaderboard({
    required List<Player> players,
    int? questionCount,
  }) {
    final qCount = questionCount ?? 10;
    
    // Generate realistic scores and answers for each player
    final playersWithScores = players.map((player) {
      // Generate random score between 0 and max possible score
      // Max score = questionCount * 100 (100 points per question)
      final maxScore = qCount * 100;
      final scoreRange = (maxScore * 0.4).toInt(); // Score range (40% to 100% of max)
      final minScore = (maxScore * 0.4).toInt();
      final randomScore = minScore + (DateTime.now().millisecondsSinceEpoch % scoreRange);
      
      // Calculate accuracy based on score
      final accuracy = (randomScore / maxScore * 100).clamp(0.0, 100.0);
      
      // Generate answers map
      final answers = <String, bool>{};
      for (int i = 0; i < qCount; i++) {
        final questionId = 'mq_${i + 1}';
        // 60-90% correct answers
        final isCorrect = (i % 10) < (7 + (DateTime.now().millisecondsSinceEpoch % 3));
        answers[questionId] = isCorrect;
      }
      
      return Player(
        playerId: player.playerId,
        username: player.username,
        score: randomScore,
        accuracy: accuracy,
        answers: answers,
        joinedAt: player.joinedAt,
      );
    }).toList();
    
    // Create leaderboard from players
    return Leaderboard.fromPlayers(playersWithScores);
  }

  /// Create a dummy leaderboard with predefined players and scores
  /// Useful for quick testing and demos
  static Leaderboard createDummyLeaderboardQuick() {
    final dummyPlayers = getDummyPlayers(count: 5);
    
    // Set specific scores for variety
    final playersWithScores = [
      dummyPlayers[0].copyWith(score: 850, accuracy: 85.0),
      dummyPlayers[1].copyWith(score: 720, accuracy: 72.0),
      dummyPlayers[2].copyWith(score: 680, accuracy: 68.0),
      dummyPlayers[3].copyWith(score: 550, accuracy: 55.0),
      dummyPlayers[4].copyWith(score: 420, accuracy: 42.0),
    ];
    
    return Leaderboard.fromPlayers(playersWithScores);
  }
}

