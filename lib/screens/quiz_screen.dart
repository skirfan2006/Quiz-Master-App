import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/quiz_provider.dart';
import '../widgets/answer_option.dart';
import 'result_screen.dart';

class QuizScreen extends StatelessWidget {
  const QuizScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Consumer<QuizProvider>(builder: (context, quiz, _) {
      if (quiz.questions.isEmpty) {
        return const Scaffold(body: Center(child: Text('No quiz started. Choose a category.')));
      }
      final q = quiz.currentQuestion;
      return Scaffold(
        appBar: AppBar(title: Text(quiz.category)),
        body: SafeArea(child: Center(child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: Padding(padding: const EdgeInsets.all(18), child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Question ${quiz.currentIndex + 1} of ${quiz.total}',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                Text('${quiz.currentIndex + 1}/${quiz.total}'),
              ]),
              const SizedBox(height: 10),
              LinearProgressIndicator(value: (quiz.currentIndex + 1) / quiz.total,
                minHeight: 8, borderRadius: BorderRadius.circular(8)),
              const SizedBox(height: 20),
              Expanded(child: ListView(children: [
                Card(color: const Color(0xFFFFE6CC), child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Text(q.text, style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.bold)))),
                const SizedBox(height: 18),
                for (var i = 0; i < q.options.length; i++)
                  AnswerOption(text: q.options[i], index: i,
                    isSelected: quiz.selectedIndex == i,
                    onTap: () => quiz.select(i)),
              ])),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: OutlinedButton.icon(
                  onPressed: () {
                    if (quiz.next(skip: true)) {
                      Navigator.pushReplacement(context,
                        MaterialPageRoute(builder: (_) => const ResultScreen()));
                    }
                  },
                  icon: const Icon(Icons.skip_next), label: const Text('Skip'),
                )),
                const SizedBox(width: 12),
                Expanded(child: FilledButton(
                  onPressed: quiz.selectedIndex == null ? null : () {
                    if (quiz.next()) {
                      Navigator.pushReplacement(context,
                        MaterialPageRoute(builder: (_) => const ResultScreen()));
                    }
                  },
                  child: Text(quiz.isLast ? 'Finish Quiz' : 'Next'),
                )),
              ]),
            ],
          )))),
        ),
      );
    });
  }
}
