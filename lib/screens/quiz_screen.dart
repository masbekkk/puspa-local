import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_flora_app/constants/routes.dart';
import 'package:local_flora_app/models/flora.dart';
import 'package:local_flora_app/models/quiz_question.dart';
import 'package:local_flora_app/providers/quiz_provider.dart';
import 'package:local_flora_app/widgets/animations/success_animation.dart';
import 'package:local_flora_app/widgets/animations/error_animation.dart';
import 'package:local_flora_app/widgets/animations/confetti_animation.dart';
import 'package:local_flora_app/widgets/shake_animation.dart';

/// Quiz Screen
/// 
/// Displays quiz questions and handles answer submission.
/// Supports multiple question types: multiple choice, multiple answer, true/false.
class QuizScreen extends ConsumerStatefulWidget {
  final Flora flora;

  const QuizScreen({
    super.key,
    required this.flora,
  });

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  List<int> _selectedAnswers = [];
  bool _hasSubmitted = false;
  bool _showAnimation = false;
  bool? _isCorrectAnswer;
  bool _showConfetti = false;

  @override
  Widget build(BuildContext context) {
    final questions = widget.flora.quizQuestions;
    if (questions.isEmpty) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.quiz_outlined, size: 64, color: Colors.grey),
              const SizedBox(height: 16),
              const Text(
                'No quiz questions available',
                style: TextStyle(fontSize: 18),
              ),
            ],
          ),
        ),
      );
    }

    final quizNotifier = ref.watch(quizProvider(questions).notifier);
    final quizState = ref.watch(quizProvider(questions));
    final currentQuestion = quizState.currentQuestion;

    if (quizState.isCompleted) {
      // Navigate to results screen
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(
          context,
          Routes.quizResults,
          arguments: quizState,
        );
      });
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (currentQuestion == null) {
      return const Scaffold(
        body: Center(child: Text('Error loading question')),
      );
    }

    // Reset local state when question changes
    if (_selectedAnswers.isEmpty || !_hasSubmitted) {
      final existingAnswers =
          quizNotifier.getSelectedAnswers(currentQuestion.id);
      if (existingAnswers.isNotEmpty) {
        _selectedAnswers = List.from(existingAnswers);
        _hasSubmitted = true;
      } else {
        _selectedAnswers = [];
        _hasSubmitted = false;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Quiz - ${widget.flora.commonName}'),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          // Progress indicator
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Question ${quizState.currentQuestionIndex + 1} of ${quizState.totalQuestions}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Score: ${quizState.score} pts',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        if (quizState.consecutiveCorrect > 0)
                          Text(
                            'Streak: ${quizState.consecutiveCorrect}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.orange[700],
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: (quizState.currentQuestionIndex + 1) /
                      quizState.totalQuestions,
                  backgroundColor: Colors.grey[300],
                  color: Theme.of(context).primaryColor,
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          // Question content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Question type indicator
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      _getQuestionTypeLabel(currentQuestion.type),
                      style: TextStyle(
                        color: Theme.of(context).primaryColor,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Question text
                  Text(
                    currentQuestion.question,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 24),
                  // Answer options
                  _buildAnswerOptions(currentQuestion),
                  const SizedBox(height: 24),
                  // Animation overlay
                  if (_showAnimation)
                    Center(
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          if (_showConfetti && _isCorrectAnswer == true)
                            ConfettiAnimation(
                              onComplete: () {
                                setState(() {
                                  _showConfetti = false;
                                });
                              },
                            ),
                          _isCorrectAnswer == true
                              ? SuccessAnimation(
                                  onComplete: () {
                                    setState(() {
                                      _showAnimation = false;
                                    });
                                  },
                                )
                              : _isCorrectAnswer == false
                                  ? ErrorAnimation(
                                      onComplete: () {
                                        setState(() {
                                          _showAnimation = false;
                                        });
                                      },
                                    )
                                  : const SizedBox.shrink(),
                          // Success message
                          if (_isCorrectAnswer == true)
                            Positioned(
                              top: 180,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.green.withOpacity(0.9),
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                child: const Text(
                                  'Great Job!',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          // Error message
                          if (_isCorrectAnswer == false)
                            Positioned(
                              top: 180,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.red.withOpacity(0.9),
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                child: const Text(
                                  'Try Again!',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 24),
                  // Explanation (shown after submission)
                  if (_hasSubmitted)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: _getResultColor(
                                quizNotifier.isQuestionCorrect(
                                  currentQuestion.id,
                                ))!
                            .withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _getResultColor(
                                  quizNotifier.isQuestionCorrect(
                                    currentQuestion.id,
                                  ))!,
                          width: 2,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                quizNotifier.isQuestionCorrect(
                                          currentQuestion.id,
                                        ) == true
                                    ? Icons.check_circle
                                    : Icons.cancel,
                                color: _getResultColor(
                                  quizNotifier.isQuestionCorrect(
                                    currentQuestion.id,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                quizNotifier.isQuestionCorrect(
                                          currentQuestion.id,
                                        ) == true
                                    ? 'Correct!'
                                    : 'Incorrect',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: _getResultColor(
                                    quizNotifier.isQuestionCorrect(
                                      currentQuestion.id,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            currentQuestion.explanation,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          // Navigation buttons
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton.icon(
                  onPressed: quizState.hasPreviousQuestion && _hasSubmitted
                      ? () {
                          setState(() {
                            _hasSubmitted = false;
                            _selectedAnswers = [];
                          });
                          quizNotifier.previousQuestion();
                        }
                      : null,
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Previous'),
                ),
                if (!_hasSubmitted)
                  ElevatedButton.icon(
                    onPressed: _selectedAnswers.isNotEmpty && !_showAnimation
                        ? () {
                            final isCorrect = currentQuestion.isCorrect(_selectedAnswers);
                            setState(() {
                              _hasSubmitted = true;
                              _showAnimation = true;
                              _isCorrectAnswer = isCorrect;
                              if (isCorrect) {
                                _showConfetti = true;
                              }
                            });
                            quizNotifier.submitAnswer(_selectedAnswers);
                            
                            // Auto-hide animation after delay
                            Future.delayed(const Duration(milliseconds: 2000), () {
                              if (mounted) {
                                setState(() {
                                  _showAnimation = false;
                                  _showConfetti = false;
                                });
                              }
                            });
                          }
                        : null,
                    icon: const Icon(Icons.check),
                    label: const Text('Submit'),
                  )
                else
                  ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        _hasSubmitted = false;
                        _selectedAnswers = [];
                      });
                      quizNotifier.nextQuestion();
                    },
                    icon: const Icon(Icons.arrow_forward),
                    label: Text(quizState.hasNextQuestion ? 'Next' : 'Finish'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnswerOptions(QuizQuestion question) {
    switch (question.type) {
      case QuestionType.multipleChoice:
      case QuestionType.imageIdentification:
        return _buildMultipleChoiceOptions(question);
      case QuestionType.multipleAnswer:
        return _buildMultipleAnswerOptions(question);
      case QuestionType.trueFalse:
        return _buildTrueFalseOptions(question);
    }
  }

  Widget _buildMultipleChoiceOptions(QuizQuestion question) {
    return Column(
      children: question.options.asMap().entries.map((entry) {
        final index = entry.key;
        final option = entry.value;
        final isSelected = _selectedAnswers.contains(index);
        final isCorrect = question.correctAnswers.contains(index);
        final showResult = _hasSubmitted;

        Color? backgroundColor;
        Color? borderColor;
        if (showResult) {
          if (isCorrect) {
            backgroundColor = Colors.green.withOpacity(0.1);
            borderColor = Colors.green;
          } else if (isSelected && !isCorrect) {
            backgroundColor = Colors.red.withOpacity(0.1);
            borderColor = Colors.red;
          }
        } else if (isSelected) {
          backgroundColor = Theme.of(context).primaryColor.withOpacity(0.1);
          borderColor = Theme.of(context).primaryColor;
        }

        final needsShake = showResult && isSelected && !isCorrect;
        
        Widget optionWidget = InkWell(
          onTap: _hasSubmitted
              ? null
              : () {
                  setState(() {
                    _selectedAnswers = [index];
                  });
                },
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: backgroundColor,
              border: Border.all(
                color: borderColor ?? Colors.grey[300]!,
                width: 2,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: borderColor ?? Colors.grey,
                      width: 2,
                    ),
                    color: isSelected
                        ? borderColor ?? Theme.of(context).primaryColor
                        : Colors.transparent,
                  ),
                  child: isSelected
                      ? const Icon(
                          Icons.check,
                          size: 16,
                          color: Colors.white,
                        )
                      : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    option,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
                if (showResult && isCorrect)
                  const Icon(Icons.check_circle, color: Colors.green),
                if (showResult && isSelected && !isCorrect)
                  const Icon(Icons.cancel, color: Colors.red),
              ],
            ),
          ),
        );

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: needsShake
              ? ShakeAnimation(
                  child: optionWidget,
                  duration: const Duration(milliseconds: 500),
                )
              : optionWidget,
        );
      }).toList(),
    );
  }

  Widget _buildMultipleAnswerOptions(QuizQuestion question) {
    return Column(
      children: question.options.asMap().entries.map((entry) {
        final index = entry.key;
        final option = entry.value;
        final isSelected = _selectedAnswers.contains(index);
        final isCorrect = question.correctAnswers.contains(index);
        final showResult = _hasSubmitted;

        Color? backgroundColor;
        Color? borderColor;
        if (showResult) {
          if (isCorrect) {
            backgroundColor = Colors.green.withOpacity(0.1);
            borderColor = Colors.green;
          } else if (isSelected && !isCorrect) {
            backgroundColor = Colors.red.withOpacity(0.1);
            borderColor = Colors.red;
          }
        } else if (isSelected) {
          backgroundColor = Theme.of(context).primaryColor.withOpacity(0.1);
          borderColor = Theme.of(context).primaryColor;
        }

        final needsShake = showResult && isSelected && !isCorrect;
        
        Widget optionWidget = InkWell(
          onTap: _hasSubmitted
              ? null
              : () {
                  setState(() {
                    if (isSelected) {
                      _selectedAnswers.remove(index);
                    } else {
                      _selectedAnswers.add(index);
                    }
                  });
                },
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: backgroundColor,
              border: Border.all(
                color: borderColor ?? Colors.grey[300]!,
                width: 2,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: borderColor ?? Colors.grey,
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(4),
                    color: isSelected
                        ? borderColor ?? Theme.of(context).primaryColor
                        : Colors.transparent,
                  ),
                  child: isSelected
                      ? const Icon(
                          Icons.check,
                          size: 16,
                          color: Colors.white,
                        )
                      : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    option,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
                if (showResult && isCorrect)
                  const Icon(Icons.check_circle, color: Colors.green),
                if (showResult && isSelected && !isCorrect)
                  const Icon(Icons.cancel, color: Colors.red),
              ],
            ),
          ),
        );

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: needsShake
              ? ShakeAnimation(
                  child: optionWidget,
                  duration: const Duration(milliseconds: 500),
                )
              : optionWidget,
        );
      }).toList(),
    );
  }

  Widget _buildShakeableButton({
    required Widget child,
    required bool needsShake,
  }) {
    if (needsShake) {
      return ShakeAnimation(
        child: child,
        duration: const Duration(milliseconds: 500),
      );
    }
    return child;
  }

  Widget _buildTrueFalseOptions(QuizQuestion question) {
    return Row(
      children: [
        Expanded(
          child: _buildTrueFalseButton(question, 0, 'True'),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildTrueFalseButton(question, 1, 'False'),
        ),
      ],
    );
  }

  Widget _buildTrueFalseButton(
      QuizQuestion question, int index, String label) {
    final isSelected = _selectedAnswers.contains(index);
    final isCorrect = question.correctAnswers.contains(index);
    final showResult = _hasSubmitted;
    final needsShake = showResult && isSelected && !isCorrect;

    Color? backgroundColor;
    Color? borderColor;
    if (showResult) {
      if (isCorrect) {
        backgroundColor = Colors.green.withOpacity(0.1);
        borderColor = Colors.green;
      } else if (isSelected && !isCorrect) {
        backgroundColor = Colors.red.withOpacity(0.1);
        borderColor = Colors.red;
      }
    } else if (isSelected) {
      backgroundColor = Theme.of(context).primaryColor.withOpacity(0.1);
      borderColor = Theme.of(context).primaryColor;
    }

    Widget button = InkWell(
      onTap: _hasSubmitted
          ? null
          : () {
              setState(() {
                _selectedAnswers = [index];
              });
            },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(
          color: backgroundColor,
          border: Border.all(
            color: borderColor ?? Colors.grey[300]!,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: borderColor ?? Colors.grey,
              ),
            ),
            if (showResult && isCorrect)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Icon(Icons.check_circle, color: Colors.green),
              ),
            if (showResult && isSelected && !isCorrect)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Icon(Icons.cancel, color: Colors.red),
              ),
          ],
        ),
      ),
    );

    return _buildShakeableButton(
      needsShake: needsShake,
      child: button,
    );
  }

  String _getQuestionTypeLabel(QuestionType type) {
    switch (type) {
      case QuestionType.multipleChoice:
        return 'Multiple Choice';
      case QuestionType.multipleAnswer:
        return 'Multiple Answer';
      case QuestionType.trueFalse:
        return 'True / False';
      case QuestionType.imageIdentification:
        return 'Image Identification';
    }
  }

  Color? _getResultColor(bool? isCorrect) {
    if (isCorrect == null) return null;
    return isCorrect ? Colors.green : Colors.red;
  }
}

