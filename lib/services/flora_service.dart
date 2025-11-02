import 'package:local_flora_app/models/flora.dart';
import 'package:local_flora_app/models/quiz_question.dart';

/// Service for managing flora data
/// 
/// This service handles:
/// - Fetching flora by URL/ID
/// - Matching QR code URLs to flora data
/// - Mock data for testing
/// - Future: API integration and offline caching
class FloraService {
  // Mock flora data for development
  // TODO: Replace with API/database integration
  static final Map<String, Flora> _mockFloraMap = {
    'https://example.com/ar/rose': _createMockRose(),
    'https://example.com/ar/lavender': _createMockLavender(),
    'https://example.com/ar/ginger': _createMockGinger(),
  };

  static Flora _createMockRose() {
    return Flora(
      id: 'flora-001',
      commonName: 'Rose',
      scientificName: 'Rosa damascena',
      description:
          'Roses are woody perennial flowering plants known for their beautiful, fragrant flowers. They have been cultivated for thousands of years and come in many varieties and colors.',
      healthBenefits: [
        'Rich in Vitamin C and antioxidants',
        'Supports skin health and hydration',
        'Helps reduce inflammation',
        'May improve mood and reduce stress',
        'Contains anti-aging properties',
      ],
      habitat:
          'Roses prefer well-drained soil with full sun exposure. They are commonly found in gardens, parks, and temperate regions worldwide.',
      imageUrl: null,
      arContentUrl: 'https://example.com/ar/rose',
      quizQuestions: [
        QuizQuestion(
          id: 'q-rose-1',
          floraId: 'flora-001',
          question: 'What is the scientific name of the Rose?',
          type: QuestionType.multipleChoice,
          options: [
            'Rosa damascena',
            'Rosa indica',
            'Rosa alba',
            'Rosa canina',
          ],
          correctAnswers: [0],
          explanation:
              'Rosa damascena is the scientific name for the Damask Rose, one of the most common varieties.',
        ),
        QuizQuestion(
          id: 'q-rose-2',
          floraId: 'flora-001',
          question: 'Which vitamins are found in roses?',
          type: QuestionType.multipleAnswer,
          options: [
            'Vitamin C',
            'Vitamin A',
            'Vitamin E',
            'Vitamin K',
          ],
          correctAnswers: [0, 2],
          explanation:
              'Roses are particularly rich in Vitamin C and Vitamin E, which are powerful antioxidants.',
        ),
        QuizQuestion(
          id: 'q-rose-3',
          floraId: 'flora-001',
          question: 'Roses prefer full sun exposure. True or False?',
          type: QuestionType.trueFalse,
          options: ['True', 'False'],
          correctAnswers: [0],
          explanation:
              'Roses thrive in full sun exposure, requiring at least 6 hours of direct sunlight per day.',
        ),
      ],
    );
  }

  static Flora _createMockLavender() {
    return Flora(
      id: 'flora-002',
      commonName: 'Lavender',
      scientificName: 'Lavandula angustifolia',
      description:
          'Lavender is a fragrant flowering plant in the mint family. It is known for its calming aroma and beautiful purple flowers. Lavender has been used for centuries in aromatherapy, cooking, and traditional medicine.',
      healthBenefits: [
        'Promotes relaxation and reduces anxiety',
        'Helps improve sleep quality',
        'Natural antiseptic and anti-inflammatory',
        'May relieve headaches and migraines',
        'Supports skin health',
      ],
      habitat:
          'Lavender thrives in dry, well-drained soil and full sun. It is native to the Mediterranean region but is now cultivated worldwide in temperate climates.',
      imageUrl: null,
      arContentUrl: 'https://example.com/ar/lavender',
      quizQuestions: [
        QuizQuestion(
          id: 'q-lavender-1',
          floraId: 'flora-002',
          question: 'What family does Lavender belong to?',
          type: QuestionType.multipleChoice,
          options: [
            'Mint family',
            'Rose family',
            'Daisy family',
            'Orchid family',
          ],
          correctAnswers: [0],
          explanation:
              'Lavender belongs to the Lamiaceae family, also known as the mint family.',
        ),
        QuizQuestion(
          id: 'q-lavender-2',
          floraId: 'flora-002',
          question: 'Lavender is known for its calming properties. True or False?',
          type: QuestionType.trueFalse,
          options: ['True', 'False'],
          correctAnswers: [0],
          explanation:
              'Lavender is widely used in aromatherapy for its calming and relaxing properties.',
        ),
      ],
    );
  }

  static Flora _createMockGinger() {
    return Flora(
      id: 'flora-003',
      commonName: 'Ginger',
      scientificName: 'Zingiber officinale',
      description:
          'Ginger is a flowering plant whose rhizome, ginger root, is widely used as a spice and folk medicine. It has a spicy, pungent flavor and is commonly used in cooking and traditional medicine.',
      healthBenefits: [
        'Aids digestion and reduces nausea',
        'Helps reduce inflammation and pain',
        'May lower blood sugar levels',
        'Supports immune system',
        'May reduce risk of heart disease',
      ],
      habitat:
          'Ginger prefers warm, humid climates with rich, well-drained soil. It is native to Southeast Asia but is now cultivated in tropical and subtropical regions worldwide.',
      imageUrl: null,
      arContentUrl: 'https://example.com/ar/ginger',
      quizQuestions: [
        QuizQuestion(
          id: 'q-ginger-1',
          floraId: 'flora-003',
          question: 'Which part of the ginger plant is commonly used?',
          type: QuestionType.multipleChoice,
          options: [
            'Rhizome',
            'Leaves',
            'Flowers',
            'Seeds',
          ],
          correctAnswers: [0],
          explanation:
              'The rhizome (underground stem) of the ginger plant is the part commonly used as a spice.',
        ),
        QuizQuestion(
          id: 'q-ginger-2',
          floraId: 'flora-003',
          question: 'Ginger is effective for treating nausea. True or False?',
          type: QuestionType.trueFalse,
          options: ['True', 'False'],
          correctAnswers: [0],
          explanation:
              'Ginger has been scientifically proven to be effective in reducing nausea, especially morning sickness and motion sickness.',
        ),
      ],
    );
  }

  /// Get flora by AR content URL (from QR code)
  Future<Flora?> getFloraByUrl(String url) async {
    // Normalize URL (remove trailing slash, etc.)
    final normalizedUrl = url.trim().replaceAll(RegExp(r'/$'), '');
    
    // Try exact match first
    if (_mockFloraMap.containsKey(normalizedUrl)) {
      return _mockFloraMap[normalizedUrl];
    }

    // Try partial match (in case URL has query parameters)
    for (final entry in _mockFloraMap.entries) {
      if (normalizedUrl.contains(entry.key) || entry.key.contains(normalizedUrl)) {
        return entry.value;
      }
    }

    // If no match found, return null
    return null;
  }

  /// Get flora by ID
  Future<Flora?> getFloraById(String id) async {
    for (final flora in _mockFloraMap.values) {
      if (flora.id == id) {
        return flora;
      }
    }
    return null;
  }

  /// Get all flora (for browsing)
  Future<List<Flora>> getAllFlora() async {
    return _mockFloraMap.values.toList();
  }

  /// Save flora to local database
  Future<void> saveFlora(Flora flora) async {
    // TODO: Implement database save
    // For now, just add to mock map if not exists
    if (!_mockFloraMap.containsKey(flora.arContentUrl)) {
      _mockFloraMap[flora.arContentUrl] = flora;
    }
  }
}

