class Question {
  final String text;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final String category;

  const Question({required this.text, required this.options,
    required this.correctIndex, required this.explanation,
    this.category = 'General Knowledge'});

  Map<String, dynamic> toJson() => {
    'text': text, 'options': options, 'correctIndex': correctIndex,
    'explanation': explanation, 'category': category,
  };

  factory Question.fromJson(Map<String, dynamic> json) => Question(
    text: json['text'] as String,
    options: List<String>.from(json['options'] as List),
    correctIndex: json['correctIndex'] as int,
    explanation: json['explanation'] as String? ?? '',
    category: json['category'] as String? ?? 'General Knowledge',
  );
}
