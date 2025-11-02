import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_flora_app/models/quiz_question.dart';

/// Quiz State class
class QuizState {
  final List<QuizQuestion> questions;
  final int currentQuestionIndex;
  final Map<String, List<int>> answers; // questionId -> selected answer indices
  final Map<String, bool> results; // questionId -> isCorrect
  final bool isCompleted;
  final int score;
  final int totalQuestions;
  final int consecutiveCorrect; // For bonus points
  final Map<String, int> questionScores; // questionId -> points earned
  final DateTime? startTime;
  final Map<String, Duration> questionTimes; // questionId -> time spent

  QuizState({
    required this.questions,
    this.currentQuestionIndex = 0,
    Map<String, List<int>>? answers,
    Map<String, bool>? results,
    this.isCompleted = false,
    this.score = 0,
    this.consecutiveCorrect = 0,
    Map<String, int>? questionScores,
    this.startTime,
    Map<String, Duration>? questionTimes,
  })  : answers = answers ?? {},
        results = results ?? {},
        totalQuestions = questions.length,
        questionScores = questionScores ?? {},
        questionTimes = questionTimes ?? {};

  QuizState copyWith({
    List<QuizQuestion>? questions,
    int? currentQuestionIndex,
    Map<String, List<int>>? answers,
    Map<String, bool>? results,
    bool? isCompleted,
    int? score,
    int? consecutiveCorrect,
    Map<String, int>? questionScores,
    DateTime? startTime,
    Map<String, Duration>? questionTimes,
  }) {
    return QuizState(
      questions: questions ?? this.questions,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      answers: answers ?? this.answers,
      results: results ?? this.results,
      isCompleted: isCompleted ?? this.isCompleted,
      score: score ?? this.score,
      consecutiveCorrect: consecutiveCorrect ?? this.consecutiveCorrect,
      questionScores: questionScores ?? this.questionScores,
      startTime: startTime ?? this.startTime,
      questionTimes: questionTimes ?? this.questionTimes,
    );
  }

  QuizQuestion? get currentQuestion {
    if (currentQuestionIndex >= 0 && currentQuestionIndex < questions.length) {
      return questions[currentQuestionIndex];
    }
    return null;
  }

  double get accuracy {
    if (results.isEmpty) return 0.0;
    final correctCount = results.values.where((v) => v).length;
    return correctCount / results.length;
  }

  bool get hasNextQuestion => currentQuestionIndex < questions.length - 1;
  bool get hasPreviousQuestion => currentQuestionIndex > 0;
}

/// Quiz Notifier for managing quiz state
class QuizNotifier extends StateNotifier<QuizState> {
  DateTime? _currentQuestionStartTime;

  QuizNotifier({required List<QuizQuestion> questions})
      : super(QuizState(
          questions: questions,
          startTime: DateTime.now(),
        )) {
    _currentQuestionStartTime = DateTime.now();
  }

  /// Submit answer for current question
  void submitAnswer(List<int> selectedAnswers) {
    final question = state.currentQuestion;
    if (question == null) return;

    final isCorrect = question.isCorrect(selectedAnswers);
    final newAnswers = Map<String, List<int>>.from(state.answers);
    final newResults = Map<String, bool>.from(state.results);
    final newQuestionScores = Map<String, int>.from(state.questionScores);
    final newQuestionTimes = Map<String, Duration>.from(state.questionTimes);

    newAnswers[question.id] = selectedAnswers;
    newResults[question.id] = isCorrect;

    // Calculate time spent on question
    if (_currentQuestionStartTime != null) {
      final timeSpent = DateTime.now().difference(_currentQuestionStartTime!);
      newQuestionTimes[question.id] = timeSpent;
    }

    // Calculate points (base points + bonus for consecutive correct)
    int points = isCorrect ? 10 : 0;
    int newConsecutiveCorrect = 0;

    if (isCorrect) {
      // Bonus for consecutive correct answers
      final consecutiveBonus = state.consecutiveCorrect * 2;
      points += consecutiveBonus;
      newConsecutiveCorrect = state.consecutiveCorrect + 1;
    } else {
      newConsecutiveCorrect = 0;
    }

    newQuestionScores[question.id] = points;

    // Calculate total score
    final newScore = newQuestionScores.values.fold<int>(
      0,
      (sum, points) => sum + points,
    );

    state = state.copyWith(
      answers: newAnswers,
      results: newResults,
      score: newScore,
      consecutiveCorrect: newConsecutiveCorrect,
      questionScores: newQuestionScores,
      questionTimes: newQuestionTimes,
    );
  }

  /// Move to next question
  void nextQuestion() {
    if (state.hasNextQuestion) {
      _currentQuestionStartTime = DateTime.now();
      state = state.copyWith(
        currentQuestionIndex: state.currentQuestionIndex + 1,
      );
    } else {
      // Quiz completed
      state = state.copyWith(isCompleted: true);
    }
  }

  /// Move to previous question
  void previousQuestion() {
    if (state.hasPreviousQuestion) {
      state = state.copyWith(
        currentQuestionIndex: state.currentQuestionIndex - 1,
      );
    }
  }

  /// Jump to specific question
  void goToQuestion(int index) {
    if (index >= 0 && index < state.questions.length) {
      _currentQuestionStartTime = DateTime.now();
      state = state.copyWith(currentQuestionIndex: index);
    }
  }

  /// Reset quiz
  void reset() {
    _currentQuestionStartTime = DateTime.now();
    state = QuizState(
      questions: state.questions,
      startTime: DateTime.now(),
    );
  }

  /// Get total time spent on quiz
  Duration getTotalTime() {
    if (state.startTime == null) return Duration.zero;
    return DateTime.now().difference(state.startTime!);
  }

  /// Get average time per question
  Duration getAverageTimePerQuestion() {
    if (state.questionTimes.isEmpty) return Duration.zero;
    final totalMicroseconds = state.questionTimes.values.fold<int>(
      0,
      (sum, duration) => sum + duration.inMicroseconds,
    );
    return Duration(microseconds: totalMicroseconds ~/ state.questionTimes.length);
  }

  /// Get selected answers for a question
  List<int> getSelectedAnswers(String questionId) {
    return state.answers[questionId] ?? [];
  }

  /// Check if question has been answered
  bool isQuestionAnswered(String questionId) {
    return state.answers.containsKey(questionId);
  }

  /// Check if question was answered correctly
  bool? isQuestionCorrect(String questionId) {
    return state.results[questionId];
  }
}

/// Provider for quiz state
final quizProvider =
    StateNotifierProvider.family<QuizNotifier, QuizState, List<QuizQuestion>>(
  (ref, questions) => QuizNotifier(questions: questions),
);

