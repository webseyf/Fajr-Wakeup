import 'dart:math';
import 'package:flutter/material.dart';

class MathChallenge extends StatefulWidget {
  final VoidCallback onComplete;
  final int difficulty;

  const MathChallenge({super.key, required this.onComplete, this.difficulty = 1});

  @override
  State<MathChallenge> createState() => _MathChallengeState();
}

class _MathChallengeState extends State<MathChallenge> {
  late int _num1;
  late int _num2;
  late int _answer;
  final TextEditingController _controller = TextEditingController();
  String? _error;

  @override
  void initState() {
    super.initState();
    _generateProblem();
  }

  void _generateProblem() {
    final random = Random();
    int max = widget.difficulty * 50; 
    _num1 = random.nextInt(max) + 1;
    _num2 = random.nextInt(max) + 1;
    _answer = _num1 + _num2;
  }

  void _checkAnswer() {
    if (_controller.text.isEmpty) return;
    if (int.tryParse(_controller.text) == _answer) {
      widget.onComplete();
    } else {
      setState(() {
        _error = 'Incorrect, try again';
        _controller.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Solve to dismiss:', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            Text('$_num1 + $_num2 = ?', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              decoration: InputDecoration(
                errorText: _error,
                border: const OutlineInputBorder(),
              ),
              onSubmitted: (_) => _checkAnswer(),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _checkAnswer,
              child: const Text('Submit'),
            ),
          ],
        ),
      ),
    );
  }
}
