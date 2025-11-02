import 'package:flutter/material.dart';
import 'package:local_flora_app/constants/routes.dart';
import 'package:local_flora_app/providers/quiz_provider.dart';

/// Quiz Results Screen
/// 
/// Displays quiz completion results with score, accuracy, and summary.
class QuizResultsScreen extends StatelessWidget {
  final QuizState quizState;

  const QuizResultsScreen({
    super.key,
    required this.quizState,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = (quizState.score / quizState.totalQuestions * 100);
    final accuracy = quizState.accuracy * 100;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz Results'),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Score circle with enhanced display
            Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    Theme.of(context).primaryColor,
                    Theme.of(context).primaryColor.withOpacity(0.7),
                  ],
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${quizState.score}',
                      style: const TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const Text(
                      'Points',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),
                    Text(
                      '${quizState.results.values.where((v) => v).length}/${quizState.totalQuestions}',
                      style: const TextStyle(
                        fontSize: 18,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Percentage
            Text(
              '${percentage.toStringAsFixed(0)}%',
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              _getScoreMessage(percentage),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
            const SizedBox(height: 32),
            // Statistics
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStatCard(
                  context,
                  'Correct',
                  '${quizState.results.values.where((v) => v).length}',
                  Colors.green,
                  Icons.check_circle,
                ),
                _buildStatCard(
                  context,
                  'Incorrect',
                  '${quizState.results.values.where((v) => !v).length}',
                  Colors.red,
                  Icons.cancel,
                ),
                _buildStatCard(
                  context,
                  'Accuracy',
                  '${accuracy.toStringAsFixed(0)}%',
                  Colors.blue,
                  Icons.analytics,
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Additional metrics
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStatCard(
                  context,
                  'Total Points',
                  '${quizState.score}',
                  Theme.of(context).primaryColor,
                  Icons.stars,
                ),
                if (quizState.consecutiveCorrect > 0)
                  _buildStatCard(
                    context,
                    'Best Streak',
                    '${quizState.consecutiveCorrect}',
                    Colors.orange,
                    Icons.local_fire_department,
                  ),
              ],
            ),
            const SizedBox(height: 32),
            // Summary
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Summary',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    ...quizState.questions.asMap().entries.map((entry) {
                      final index = entry.key;
                      final question = entry.value;
                      final isCorrect = quizState.results[question.id] ?? false;
                      final points = quizState.questionScores[question.id] ?? 0;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isCorrect
                                    ? Colors.green.withOpacity(0.1)
                                    : Colors.red.withOpacity(0.1),
                              ),
                              child: Icon(
                                isCorrect ? Icons.check : Icons.close,
                                color: isCorrect ? Colors.green : Colors.red,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Q${index + 1}: ${question.question}',
                                style: Theme.of(context).textTheme.bodyMedium,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (isCorrect)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.green.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.star,
                                      size: 14,
                                      color: Colors.green,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '+$points',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.popUntil(
                        context,
                        (route) => route.settings.name == Routes.home,
                      );
                    },
                    child: const Text('Back to Home'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      // Navigate back to quiz to retry
                      Navigator.pop(context);
                      // QuizNotifier will need to be reset by parent
                    },
                    child: const Text('Try Again'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String label,
    String value,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
        ],
      ),
    );
  }

  String _getScoreMessage(double percentage) {
    if (percentage >= 90) {
      return 'Excellent! 🌟';
    } else if (percentage >= 75) {
      return 'Great Job! 👏';
    } else if (percentage >= 60) {
      return 'Good Effort! 👍';
    } else if (percentage >= 50) {
      return 'Keep Practicing! 💪';
    } else {
      return 'Try Again! 📚';
    }
  }
}

