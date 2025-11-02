import 'package:local_flora_app/models/quiz_question.dart';

/// Flora model representing plant/flora information
class Flora {
  final String id;
  final String commonName;
  final String scientificName;
  final String description;
  final List<String> healthBenefits;
  final String habitat;
  final String? imageUrl;
  final String arContentUrl; // QR code links to this URL
  final List<QuizQuestion> quizQuestions;

  const Flora({
    required this.id,
    required this.commonName,
    required this.scientificName,
    required this.description,
    required this.healthBenefits,
    required this.habitat,
    this.imageUrl,
    required this.arContentUrl,
    required this.quizQuestions,
  });

  /// Create Flora from JSON
  factory Flora.fromJson(Map<String, dynamic> json) {
    return Flora(
      id: json['id'] as String,
      commonName: json['commonName'] as String,
      scientificName: json['scientificName'] as String,
      description: json['description'] as String,
      healthBenefits: List<String>.from(json['healthBenefits'] as List),
      habitat: json['habitat'] as String,
      imageUrl: json['imageUrl'] as String?,
      arContentUrl: json['arContentUrl'] as String,
      quizQuestions: (json['quizQuestions'] as List?)
              ?.map((q) => QuizQuestion.fromJson(q as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  /// Convert Flora to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'commonName': commonName,
      'scientificName': scientificName,
      'description': description,
      'healthBenefits': healthBenefits,
      'habitat': habitat,
      'imageUrl': imageUrl,
      'arContentUrl': arContentUrl,
      'quizQuestions': quizQuestions.map((q) => q.toJson()).toList(),
    };
  }

  /// Create a copy of Flora with modified fields
  Flora copyWith({
    String? id,
    String? commonName,
    String? scientificName,
    String? description,
    List<String>? healthBenefits,
    String? habitat,
    String? imageUrl,
    String? arContentUrl,
    List<QuizQuestion>? quizQuestions,
  }) {
    return Flora(
      id: id ?? this.id,
      commonName: commonName ?? this.commonName,
      scientificName: scientificName ?? this.scientificName,
      description: description ?? this.description,
      healthBenefits: healthBenefits ?? this.healthBenefits,
      habitat: habitat ?? this.habitat,
      imageUrl: imageUrl ?? this.imageUrl,
      arContentUrl: arContentUrl ?? this.arContentUrl,
      quizQuestions: quizQuestions ?? this.quizQuestions,
    );
  }
}

