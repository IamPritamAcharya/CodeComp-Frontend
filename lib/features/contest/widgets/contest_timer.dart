import 'dart:async';
import 'package:flutter/material.dart';

class ContestTimer extends StatefulWidget {
  final int durationMs;

  const ContestTimer({super.key, required this.durationMs});

  @override
  State<ContestTimer> createState() => _ContestTimerState();
}

class _ContestTimerState extends State<ContestTimer> {
  late int remaining;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    remaining = widget.durationMs ~/ 1000;

    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (remaining > 0) {
        setState(() => remaining--);
      } else {
        timer?.cancel();
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  String formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return "$m:${s.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      formatTime(remaining),
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    );
  }
}