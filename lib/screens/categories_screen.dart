import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/quiz_provider.dart';
import '../services/question_repository.dart';
import 'quiz_screen.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const icons = [Icons.apps, Icons.computer, Icons.calculate,
      Icons.science, Icons.public];
    return Scaffold(
      appBar: AppBar(title: const Text('Choose a Category')),
      body: Consumer<QuizProvider>(builder: (context, provider, _) =>
        ListView(padding: const EdgeInsets.all(20), children: [
          const Text('Select a topic to start your quiz',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          const SizedBox(height: 14),
          for (var i = 0; i < QuestionRepository.categories.length; i++)
            Card(child: ListTile(
              leading: CircleAvatar(backgroundColor: const Color(0xFFFFE0BD),
                child: Icon(icons[i], color: const Color(0xFFAA5400))),
              title: Text(QuestionRepository.categories[i],
                style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${provider.available(QuestionRepository.categories[i]).length} questions available'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                final category = QuestionRepository.categories[i];
                await provider.startQuiz(category);
                if (!context.mounted) return;
                if (provider.error != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(provider.error!)));
                  return;
                }
                Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const QuizScreen()));
              },
            )),
        ])),
    );
  }
}
