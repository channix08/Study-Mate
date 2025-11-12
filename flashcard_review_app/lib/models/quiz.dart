import 'question.dart';

class Quiz {
  final String id;
  String title;
  String? description;
  List<Question> questions;
  DateTime createdAt;
  DateTime updatedAt;
  List<QuizAttempt> attempts;

  Quiz({
    required this.id,
    required this.title,
    this.description,
    List<Question>? questions,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<QuizAttempt>? attempts,
  })  : questions = questions ?? [],
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now(),
        attempts = attempts ?? [];

  int get questionCount => questions.length;

  double get averageScore {
    if (attempts.isEmpty) return 0.0;
    final totalScore = attempts.fold<double>(
      0.0,
      (sum, attempt) => sum + attempt.score,
    );
    return totalScore / attempts.length;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'questions': questions.map((q) => q.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'attempts': attempts.map((a) => a.toJson()).toList(),
    };
  }

  factory Quiz.fromJson(Map<String, dynamic> json) {
    return Quiz(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      questions: (json['questions'] as List<dynamic>?)
              ?.map((q) => Question.fromJson(q as Map<String, dynamic>))
              .toList() ??
          [],
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      attempts: (json['attempts'] as List<dynamic>?)
              ?.map((a) => QuizAttempt.fromJson(a as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Quiz copyWith({
    String? id,
    String? title,
    String? description,
    List<Question>? questions,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<QuizAttempt>? attempts,
  }) {
    return Quiz(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      questions: questions ?? this.questions,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      attempts: attempts ?? this.attempts,
    );
  }
}

class QuizAttempt {
  final String id;
  final DateTime timestamp;
  final int score;
  final int totalQuestions;
  final Map<String, int> answers; // questionId -> selectedOptionIndex
  final int? timeTakenSeconds; // Time taken in seconds (null if no timer)

  QuizAttempt({
    required this.id,
    required this.timestamp,
    required this.score,
    required this.totalQuestions,
    required this.answers,
    this.timeTakenSeconds,
  });

  double get percentage => (score / totalQuestions) * 100;
  
  int get wrongAnswers => totalQuestions - score;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'score': score,
      'totalQuestions': totalQuestions,
      'answers': answers.map((key, value) => MapEntry(key, value)),
      'timeTakenSeconds': timeTakenSeconds,
    };
  }

  factory QuizAttempt.fromJson(Map<String, dynamic> json) {
    return QuizAttempt(
      id: json['id'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      score: json['score'] as int,
      totalQuestions: json['totalQuestions'] as int,
      answers: Map<String, int>.from(
        (json['answers'] as Map).map((key, value) => MapEntry(key as String, value as int)),
      ),
      timeTakenSeconds: json['timeTakenSeconds'] as int?,
    );
  }
}

