import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/question.dart';

class LocalStorageService {
  static const _customKey = 'custom_questions_v3';
  static const _remainingPrefix = 'remaining_questions_v3_';
  static const _lastPrefix = 'last_questions_v3_';

  Future<List<Question>> loadCustomQuestions() async {
    final prefs = await SharedPreferences.getInstance();
    try {
      return (prefs.getStringList(_customKey) ?? [])
          .map((s) => Question.fromJson(jsonDecode(s) as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveCustomQuestions(List<Question> questions) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_customKey,
      questions.map((q) => jsonEncode(q.toJson())).toList());
  }

  Future<List<int>> getRemaining(String category) async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList('$_remainingPrefix$category') ?? [])
      .map(int.tryParse).whereType<int>().toList();
  }

  Future<List<int>> getLast(String category) async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList('$_lastPrefix$category') ?? [])
      .map(int.tryParse).whereType<int>().toList();
  }

  Future<void> saveQueue(String category, List<int> remaining, List<int> last) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('$_remainingPrefix$category', remaining.map((e) => '$e').toList());
    await prefs.setStringList('$_lastPrefix$category', last.map((e) => '$e').toList());
  }

  Future<void> clearQueues() async {
    final prefs = await SharedPreferences.getInstance();
    for (final key in prefs.getKeys().where((k) =>
      k.startsWith(_remainingPrefix) || k.startsWith(_lastPrefix)).toList()) {
      await prefs.remove(key);
    }
  }
}
