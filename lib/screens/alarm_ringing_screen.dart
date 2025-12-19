import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/audio_service.dart';
import 'challenges/math_challenge.dart';
import 'challenges/quiz_challenge.dart';
import 'challenges/shake_challenge.dart';

import 'package:wakelock_plus/wakelock_plus.dart';

class AlarmRingingScreen extends StatefulWidget {
  final String challengeType; 
  // We might pass parameters via route arguments in real app, simplistic for now.

  const AlarmRingingScreen({super.key, required this.challengeType});

  @override
  State<AlarmRingingScreen> createState() => _AlarmRingingScreenState();
}

class _AlarmRingingScreenState extends State<AlarmRingingScreen> with WidgetsBindingObserver {
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Start playing sound
    Provider.of<AudioService>(context, listen: false).playAlarmLoop();
    // Enable WakeLock
    WakelockPlus.enable();
  }

  void _stopAlarm() {
    Provider.of<AudioService>(context, listen: false).stopAlarm();
    WakelockPlus.disable();
    Navigator.of(context).pop();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // If user tries to minimize, maybe bring back? 
    // Android "Full Screen Intent" usually keeps it on top.
    super.didChangeAppLifecycleState(state);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Prevent back button
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: Colors.redAccent,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 1.0, end: 1.2),
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeInOut,
                builder: (context, scale, child) {
                  return Transform.scale(scale: scale, child: child);
                },
                onEnd: () {
                   setState(() {}); // Trigger rebuild to loop animation simplistic way
                },
                child: const Icon(Icons.alarm, size: 80, color: Colors.white),
              ),
              const SizedBox(height: 20),
              const Text(
                'WAKE UP!',
                style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 20),
              _buildChallenge(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChallenge() {
    switch (widget.challengeType) {
      case 'quiz':
        return QuizChallenge(onComplete: _stopAlarm);
      case 'shake':
        return ShakeChallenge(onComplete: _stopAlarm);
      case 'math':
      default:
        return MathChallenge(onComplete: _stopAlarm);
    }
  }
}
