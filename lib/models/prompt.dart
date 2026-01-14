class Prompt {
  Prompt({
    required this.id,
    required this.text,
    required this.category,
  });

  final String id;
  final String text;
  final String category;

  factory Prompt.fromMap(Map<String, dynamic> map) {
    return Prompt(
      id: map['id'] as String,
      text: map['text'] as String,
      category: map['category'] as String,
    );
  }
}
