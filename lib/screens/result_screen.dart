import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/quiz_provider.dart';
import '../widgets/result_donut_chart.dart';
import 'categories_screen.dart';
import 'home_screen.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final q = context.watch<QuizProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Quiz Results'), automaticallyImplyLeading: false),
      body: SafeArea(child: Center(child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 500),
          child: Column(children: [
            const Text('Your Quiz Performance', textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
            const SizedBox(height: 18),
            Card(color: Colors.white, child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(children: [
                const Text('Answer Breakdown',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                ResultDonutChart(correct: q.correct, wrong: q.wrong,
                  skipped: q.skipped, total: q.total),
                const SizedBox(height: 18),
                _row(const Color(0xFF3A35AA), 'Correct answers', q.correct, q.total),
                _row(const Color(0xFFFF7C66), 'Wrong answers', q.wrong, q.total),
                _row(const Color(0xFF15C9DB), 'Not attempted', q.skipped, q.total),
              ]),
            )),
            const SizedBox(height: 10),
            Text('Total correct: ${q.correct}/${q.total} (${q.percent}%)',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            SizedBox(width: double.infinity, child: FilledButton.icon(
              onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const CategoriesScreen()),
                (route) => false),
              icon: const Icon(Icons.refresh),
              label: const Text('Choose Next Quiz'),
            )),
            const SizedBox(height: 10),
            SizedBox(width: double.infinity, child: OutlinedButton.icon(
              onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const HomeScreen()), (route) => false),
              icon: const Icon(Icons.home), label: const Text('Back to Home'),
            )),
          ])),
      ))),
    );
  }

  Widget _row(Color color, String label, int value, int total) =>
    Padding(padding: const EdgeInsets.symmetric(vertical: 7), child: Row(children: [
      Container(width: 14, height: 14, decoration: BoxDecoration(
        color: color, borderRadius: BorderRadius.circular(4))),
      const SizedBox(width: 10),
      Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
      Text('$value (${total == 0 ? 0 : (value * 100 / total).round()}%)'),
    ]));
}
