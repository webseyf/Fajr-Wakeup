import 'package:flutter/material.dart';

class QuizChallenge extends StatefulWidget {
  final VoidCallback onComplete;

  const QuizChallenge({super.key, required this.onComplete});

  @override
  State<QuizChallenge> createState() => _QuizChallengeState();
}

class _QuizChallengeState extends State<QuizChallenge> {
  // Simple hardcoded questions for offline usage. Ideally stored in a separate file or DB.
  final List<Map<String, Object>> _questions = [
    {
      'question': 'How many Rakats are there in Fajr Fard prayer?',
      'options': ['2', '4', '3', '1'],
      'answer': 0,
    },
    {
      'question': 'Which Surah is known as the Heart of the Quran?',
      'options': ['Surah Al-Mulk', 'Surah Yaseen', 'Surah Al-Baqarah', 'Surah Al-Fatiha'],
      'answer': 1,
    },
    {
      'question': 'What is the first month of the Islamic Calendar?',
      'options': ['Ramadan', 'Muharram', 'Shawwal', 'Safar'],
      'answer': 1,
    },
  ];
  
  late Map<String, Object> _currentQuestion;
  int _correctAnswerIndex = -1;

  @override
  void initState() {
    super.initState();
    _currentQuestion = _questions[DateTime.now().second % _questions.length]; // Random-ish
    _correctAnswerIndex = _currentQuestion['answer'] as int;
  }

  void _handleAnswer(int index) {
    if (index == _correctAnswerIndex) {
      widget.onComplete();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Incorrect, try again!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final options = _currentQuestion['options'] as List<String>;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Islamic Quiz:', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            Text(_currentQuestion['question'] as String, 
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ...List.generate(options.length, (index) {
              return SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _handleAnswer(index),
                  child: Text(options[index]),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
