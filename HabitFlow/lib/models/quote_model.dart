class Quote {
  const Quote({required this.id, required this.text, required this.author});
  final int id;
  final String text;
  final String author;

  factory Quote.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final text = json['quote'];
    final author = json['author'];
    if (id is! int ||
        text is! String ||
        text.trim().isEmpty ||
        author is! String ||
        author.trim().isEmpty) {
      throw const FormatException('Invalid quote response');
    }
    return Quote(id: id, text: text.trim(), author: author.trim());
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'quote': text,
        'author': author,
      };

  static const fallback = Quote(
    id: -1,
    text: 'Small steps, repeated daily, create lasting change.',
    author: 'HabitFlow',
  );
}
