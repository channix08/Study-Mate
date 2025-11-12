import 'flashcard.dart';

class Deck {
  final String id;
  String name;
  String? description;
  List<Flashcard> flashcards;
  int totalReviewed;
  DateTime createdAt;
  DateTime updatedAt;

  Deck({
    required this.id,
    required this.name,
    this.description,
    List<Flashcard>? flashcards,
    this.totalReviewed = 0,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : flashcards = flashcards ?? [],
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  int get cardCount => flashcards.length;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'flashcards': flashcards.map((f) => f.toJson()).toList(),
      'totalReviewed': totalReviewed,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Deck.fromJson(Map<String, dynamic> json) {
    return Deck(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      flashcards: (json['flashcards'] as List<dynamic>?)
              ?.map((f) => Flashcard.fromJson(f as Map<String, dynamic>))
              .toList() ??
          [],
      totalReviewed: json['totalReviewed'] as int? ?? 0,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Deck copyWith({
    String? id,
    String? name,
    String? description,
    List<Flashcard>? flashcards,
    int? totalReviewed,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Deck(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      flashcards: flashcards ?? this.flashcards,
      totalReviewed: totalReviewed ?? this.totalReviewed,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

