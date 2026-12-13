import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/question.dart';
import '../providers/quiz_provider.dart';
import '../services/question_repository.dart';

class AddQuestionScreen extends StatefulWidget {
  const AddQuestionScreen({super.key});
  @override
  State<AddQuestionScreen> createState() => _AddQuestionScreenState();
}

class _AddQuestionScreenState extends State<AddQuestionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _question = TextEditingController();
  final _explanation = TextEditingController();
  final _answers = List.generate(4, (_) => TextEditingController());
  String _category = 'Technology';
  int _correctIndex = 0;
  bool _saving = false;

  @override
  void dispose() {
    _question.dispose();
    _explanation.dispose();
    for (final c in _answers) { c.dispose(); }
    super.dispose();
  }

  String? _required(String? value) => value == null || value.trim().isEmpty
    ? 'This field is required' : null;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final cleaned = _answers.map((c) => c.text.trim()).toList();
    if (cleaned.toSet().length != 4) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('All four answer options must be different.')));
      return;
    }
    setState(() => _saving = true);
    try {
      await context.read<QuizProvider>().addQuestion(Question(
        text: _question.text.trim(), options: cleaned,
        correctIndex: _correctIndex,
        explanation: _explanation.text.trim(), category: _category,
      ));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Custom question saved on this device.')));
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to save question: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Add Custom Question')),
    body: SafeArea(child: Center(child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 650),
      child: Form(key: _formKey, child: ListView(
        padding: const EdgeInsets.all(20), children: [
          const Text('Create your own multiple-choice question',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _category,
            decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
            items: QuestionRepository.categories.skip(1)
              .map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
            onChanged: (v) => setState(() => _category = v!),
          ),
          const SizedBox(height: 14),
          TextFormField(controller: _question,
            decoration: const InputDecoration(labelText: 'Question', border: OutlineInputBorder()),
            maxLines: 2, validator: _required),
          const SizedBox(height: 14),
          for (var i = 0; i < 4; i++) ...[
            TextFormField(controller: _answers[i],
              decoration: InputDecoration(labelText: 'Option ${i + 1}',
                border: const OutlineInputBorder()), validator: _required),
            const SizedBox(height: 12),
          ],
          DropdownButtonFormField<int>(
            value: _correctIndex,
            decoration: const InputDecoration(labelText: 'Correct option',
              border: OutlineInputBorder()),
            items: List.generate(4, (i) => DropdownMenuItem(
              value: i, child: Text('Option ${i + 1}'))),
            onChanged: (v) => setState(() => _correctIndex = v!),
          ),
          const SizedBox(height: 14),
          TextFormField(controller: _explanation,
            decoration: const InputDecoration(labelText: 'Explanation (optional)',
              border: OutlineInputBorder()), maxLines: 2),
          const SizedBox(height: 20),
          FilledButton.icon(onPressed: _saving ? null : _save,
            icon: const Icon(Icons.save),
            label: Text(_saving ? 'Saving...' : 'Save Question')),
        ]),
      ),
    ))),
  );
}
