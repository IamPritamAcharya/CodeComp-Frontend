import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_theme.dart';

class ContestTimer extends StatefulWidget {
  final int? startTime;

  final int? duration;

  const ContestTimer({
    super.key,
    required this.startTime,
    required this.duration,
  });

  @override
  State<ContestTimer> createState() => _ContestTimerState();
}

class _ContestTimerState extends State<ContestTimer> {
  Timer? _timer;

  int _remainingSeconds = 0;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _computeRemaining();
    _startTimer();
  }

  @override
  void didUpdateWidget(ContestTimer old) {
    super.didUpdateWidget(old);

    if (old.startTime != widget.startTime || old.duration != widget.duration) {
      _computeRemaining();
    }
  }

  void _computeRemaining() {
    if (widget.startTime == null || widget.duration == null) {
      setState(() {
        _ready = false;
        _remainingSeconds = 0;
      });
      return;
    }
    final elapsed = DateTime.now().millisecondsSinceEpoch - widget.startTime!;
    final remaining = widget.duration! - elapsed;
    setState(() {
      _ready = true;
      _remainingSeconds = remaining > 0 ? (remaining / 1000).ceil() : 0;
    });
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_ready) return;
      if (_remainingSeconds > 0) {
        _computeRemaining();
      } else {
        _timer?.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  bool get _isUrgent => _remainingSeconds < 120;
  bool get _isCritical => _remainingSeconds < 60;

  Color get _color {
    if (!_ready) return AppColors.textMuted;
    if (_isCritical) return AppColors.error;
    if (_isUrgent) return AppColors.warning;
    return AppColors.textPrimary;
  }

  String _format(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _isCritical && _ready
                ? Icons.warning_amber_rounded
                : Icons.timer_outlined,
            size: 16,
            color: _color,
          ),
          const SizedBox(width: 6),
          Text(
            _ready ? _format(_remainingSeconds) : '--:--',
            style: GoogleFonts.jetBrainsMono(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: _color,
            ),
          ),
        ],
      ),
    );
  }
}
