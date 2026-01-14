class Entry {
  Entry({
    required this.id,
    required this.date,
    required this.promptId,
    required this.promptText,
    required this.lines,
    required this.mood,
    required this.tags,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String date;
  final String promptId;
  final String promptText;
  final List<String> lines;
  final int mood;
  final List<String> tags;
  final int createdAt;
  final int updatedAt;

  Entry copyWith({
    String? promptId,
    String? promptText,
    List<String>? lines,
    int? mood,
    List<String>? tags,
    int? updatedAt,
  }) {
    return Entry(
      id: id,
      date: date,
      promptId: promptId ?? this.promptId,
      promptText: promptText ?? this.promptText,
      lines: lines ?? this.lines,
      mood: mood ?? this.mood,
      tags: tags ?? this.tags,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date,
      'promptId': promptId,
      'promptText': promptText,
      'lines': lines,
      'mood': mood,
      'tags': tags,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  factory Entry.fromMap(Map<dynamic, dynamic> map) {
    return Entry(
      id: map['id'] as String,
      date: map['date'] as String,
      promptId: map['promptId'] as String,
      promptText: map['promptText'] as String,
      lines: List<String>.from(map['lines'] as List),
      mood: map['mood'] as int,
      tags: List<String>.from(map['tags'] as List),
      createdAt: map['createdAt'] as int,
      updatedAt: map['updatedAt'] as int,
    );
  }
}
