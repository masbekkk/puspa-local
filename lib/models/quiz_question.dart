/// Question type enumeration
enum QuestionType {
  multipleChoice,
  multipleAnswer,
  trueFalse,
  imageIdentification,
}

/// Quiz question model
class QuizQuestion {
  final String id;
  final String floraId;
  final String question;
  final QuestionType type;
  final List<String> options;
  final List<int> correctAnswers; // Indices of correct answers
  final String explanation;

  const QuizQuestion({
    required this.id,
    required this.floraId,
    required this.question,
    required this.type,
    required this.options,
    required this.correctAnswers,
    required this.explanation,
  });

  /// Create QuizQuestion from JSON
  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    return QuizQuestion(
      id: json['id'] as String,
      floraId: json['floraId'] as String,
      question: json['question'] as String,
      type: QuestionType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => QuestionType.multipleChoice,
      ),
      options: List<String>.from(json['options'] as List),
      correctAnswers: List<int>.from(json['correctAnswers'] as List),
      explanation: json['explanation'] as String,
    );
  }

  /// Convert QuizQuestion to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'floraId': floraId,
      'question': question,
      'type': type.name,
      'options': options,
      'correctAnswers': correctAnswers,
      'explanation': explanation,
    };
  }

  /// Create a copy of QuizQuestion with modified fields
  QuizQuestion copyWith({
    String? id,
    String? floraId,
    String? question,
    QuestionType? type,
    List<String>? options,
    List<int>? correctAnswers,
    String? explanation,
  }) {
    return QuizQuestion(
      id: id ?? this.id,
      floraId: floraId ?? this.floraId,
      question: question ?? this.question,
      type: type ?? this.type,
      options: options ?? this.options,
      correctAnswers: correctAnswers ?? this.correctAnswers,
      explanation: explanation ?? this.explanation,
    );
  }

  /// Check if the provided answers are correct
  bool isCorrect(List<int> selectedAnswers) {
    if (selectedAnswers.length != correctAnswers.length) {
      return false;
    }
    final sortedSelected = List<int>.from(selectedAnswers)..sort();
    final sortedCorrect = List<int>.from(correctAnswers)..sort();
    return sortedSelected.toString() == sortedCorrect.toString();
  }
}

