import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

class ShakeChallenge extends StatefulWidget {
  final VoidCallback onComplete;
  final int requiredShakes;

  const ShakeChallenge({super.key, required this.onComplete, this.requiredShakes = 20});

  @override
  State<ShakeChallenge> createState() => _ShakeChallengeState();
}

class _ShakeChallengeState extends State<ShakeChallenge> {
  int _shakes = 0;
  StreamSubscription? _subscription;
  static const double _shakeThreshold = 15.0; // Gravity is ~9.8, so 15 is a strong shake

  @override
  void initState() {
    super.initState();
    _startListening();
  }

  void _startListening() {
    _subscription = userAccelerometerEvents.listen((UserAccelerometerEvent event) {
      if (event.x.abs() > _shakeThreshold || 
          event.y.abs() > _shakeThreshold || 
          event.z.abs() > _shakeThreshold) {
            _incrementShake();
      }
    });
  }

  void _incrementShake() {
    setState(() {
      _shakes++;
    });
    if (_shakes >= widget.requiredShakes) {
      _subscription?.cancel();
      widget.onComplete();
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.vibration, size: 64),
            const SizedBox(height: 16),
            Text('Shake your phone!', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            LinearProgressIndicator(value: _shakes / widget.requiredShakes),
            const SizedBox(height: 8),
            Text('$_shakes / ${widget.requiredShakes}'),
          ],
        ),
      ),
    );
  }
}
