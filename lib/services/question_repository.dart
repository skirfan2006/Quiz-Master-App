import '../models/question.dart';
import 'question_bank.dart';

class QuestionRepository {
  static const categories = [
    'All Topics', 'Technology', 'Mathematics', 'Science', 'General Knowledge',
  ];

  // The original 60 questions retain their order. A category is attached by
  // index so the original question bank remains easy for teammates to edit.
  static String categoryForBuiltIn(int index) {
    if ({7, 35, 36, 37, 38, 39, 53, 54}.contains(index)) return 'Mathematics';
    if ({3, 5, 40, 41, 42, 43, 44, 45, 46, 55}.contains(index)) return 'Science';
    if (index == 0 || index == 8 || (index >= 47 && index <= 52)) {
      return 'General Knowledge';
    }
    return 'Technology';
  }

  static List<Question> builtInFor(String category) {
    final output = <Question>[];
    for (var i = 0; i < QuestionBank.questions.length; i++) {
      final q = QuestionBank.questions[i];
      final assigned = categoryForBuiltIn(i);
      if (category == 'All Topics' || category == assigned) {
        output.add(Question(text: q.text, options: q.options,
          correctIndex: q.correctIndex, explanation: q.explanation,
          category: assigned));
      }
    }
    return output;
  }
}
