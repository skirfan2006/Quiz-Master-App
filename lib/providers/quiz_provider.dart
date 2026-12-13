import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/question.dart';
import '../services/local_storage_service.dart';
import '../services/question_repository.dart';

class QuizProvider extends ChangeNotifier {
  final LocalStorageService _storage = LocalStorageService();
  final Random _random = Random();
  List<Question> _custom = [];
  List<Question> _questions = [];
  String category = 'All Topics';
  int currentIndex = 0;
  int? selectedIndex;
  int correct = 0;
  int wrong = 0;
  int skipped = 0;
  bool loading = false;
  String? error;

  List<Question> get customQuestions => List.unmodifiable(_custom);
  List<Question> get questions => List.unmodifiable(_questions);
  Question get currentQuestion => _questions[currentIndex];
  bool get isLast => currentIndex == _questions.length - 1;
  int get total => _questions.length;
  int get percent => total == 0 ? 0 : (correct * 100 / total).round();

  Future<void> initialize() async {
    _custom = await _storage.loadCustomQuestions();
    notifyListeners();
  }

  List<Question> available(String selectedCategory) {
    final built = QuestionRepository.builtInFor(selectedCategory);
    return [...built, ..._custom.where((q) =>
      selectedCategory == 'All Topics' || q.category == selectedCategory)];
  }

  Future<void> addQuestion(Question question) async {
    _custom = [..._custom, question];
    await _storage.saveCustomQuestions(_custom);
    // The pool changed. Reset queues so new questions are eligible immediately.
    await _storage.clearQueues();
    notifyListeners();
  }

  Future<void> startQuiz(String selectedCategory) async {
    category = selectedCategory;
    currentIndex = 0;
    selectedIndex = null;
    correct = 0;
    wrong = 0;
    skipped = 0;
    error = null;
    loading = true;
    notifyListeners();
    try {
      final bank = available(selectedCategory);
      if (bank.isEmpty) throw StateError('No questions available for this category.');
      final allIds = List<int>.generate(bank.length, (i) => i);
      final last = (await _storage.getLast(category)).where((x) => x >= 0 && x < bank.length).toSet();
      final saved = await _storage.getRemaining(category);
      var remaining = saved.where((x) => x >= 0 && x < bank.length).toSet().toList();
      final count = min(10, bank.length);
      if (remaining.length < count) {
        // Avoid immediate repeats across cycles when enough questions exist.
        final fresh = allIds.where((x) => !last.contains(x)).toList()..shuffle(_random);
        final previous = allIds.where(last.contains).toList()..shuffle(_random);
        remaining = [...fresh, ...previous];
      }
      final chosen = remaining.take(count).toList();
      await _storage.saveQueue(category, remaining.skip(count).toList(), chosen);
      _questions = chosen.map((id) {
        final q = bank[id];
        final options = List<String>.from(q.options);
        final answer = q.options[q.correctIndex];
        options.shuffle(_random);
        return Question(text: q.text, options: options,
          correctIndex: options.indexOf(answer), explanation: q.explanation,
          category: q.category);
      }).toList()..shuffle(_random);
    } catch (e) {
      error = e.toString();
      _questions = [];
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void select(int index) {
    selectedIndex = index;
    notifyListeners();
  }

  // Returns true when the quiz has ended.
  bool next({bool skip = false}) {
    if (!skip && selectedIndex == null) return false;
    if (skip) {
      skipped++;
    } else if (selectedIndex == currentQuestion.correctIndex) {
      correct++;
    } else {
      wrong++;
    }
    if (isLast) {
      notifyListeners();
      return true;
    }
    currentIndex++;
    selectedIndex = null;
    notifyListeners();
    return false;
  }
}
