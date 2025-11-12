class Flashcard {
  final String id;
  String front;
  String back;
  int timesReviewed;
  DateTime? lastReviewed;

  Flashcard({
    required this.id,
    required this.front,
    required this.back,
    this.timesReviewed = 0,
    this.lastReviewed,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'front': front,
      'back': back,
      'timesReviewed': timesReviewed,
      'lastReviewed': lastReviewed?.toIso8601String(),
    };
  }

  factory Flashcard.fromJson(Map<String, dynamic> json) {
    return Flashcard(
      id: json['id'] as String,
      front: json['front'] as String,
      back: json['back'] as String,
      timesReviewed: json['timesReviewed'] as int? ?? 0,
      lastReviewed: json['lastReviewed'] != null
          ? DateTime.parse(json['lastReviewed'] as String)
          : null,
    );
  }

  Flashcard copyWith({
    String? id,
    String? front,
    String? back,
    int? timesReviewed,
    DateTime? lastReviewed,
  }) {
    return Flashcard(
      id: id ?? this.id,
      front: front ?? this.front,
      back: back ?? this.back,
      timesReviewed: timesReviewed ?? this.timesReviewed,
      lastReviewed: lastReviewed ?? this.lastReviewed,
    );
  }
}

