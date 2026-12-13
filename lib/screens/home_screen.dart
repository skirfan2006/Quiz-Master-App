import 'package:flutter/material.dart';
import 'categories_screen.dart';
import 'add_question_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/quiz_home_background.png'),
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),
        ),
        child: SafeArea(child: LayoutBuilder(builder: (context, constraints) {
          return SingleChildScrollView(child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Column(children: [
                  const SizedBox(height: 16),
                  Text('QUIZ MASTER', textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      color: Colors.white, fontWeight: FontWeight.w900,
                      shadows: [const Shadow(color: Colors.black38, blurRadius: 10)])),
                  const SizedBox(height: 8),
                  const Text('Challenge Your Knowledge!',
                    style: TextStyle(color: Colors.white, fontSize: 17,
                      fontWeight: FontWeight.w600)),
                ]),
                const SizedBox(height: 300),
                Column(children: [
                  SizedBox(width: double.infinity, child: FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: Colors.black,
                      foregroundColor: Colors.white),
                    onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const CategoriesScreen())),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('START QUIZ', style: TextStyle(fontWeight: FontWeight.bold)),
                  )),
                  const SizedBox(height: 12),
                  SizedBox(width: double.infinity, child: FilledButton.tonalIcon(
                    style: FilledButton.styleFrom(backgroundColor: Colors.white,
                      foregroundColor: Colors.black87),
                    onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const AddQuestionScreen())),
                    icon: const Icon(Icons.add_circle_outline),
                    label: const Text('ADD CUSTOM QUESTION'),
                  )),
                  const SizedBox(height: 12),
                ]),
              ]),
            ),
          ));
        })),
      ),
    );
  }
}
