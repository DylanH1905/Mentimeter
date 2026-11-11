import 'dart:async';

import 'package:flutter/material.dart';

class QuestionCountdown extends StatefulWidget {
  const QuestionCountdown({
    super.key,
    required this.durationInSeconds,
    this.onCompleted,
  });

  final int durationInSeconds;
  final VoidCallback? onCompleted;

  @override
  State<QuestionCountdown> createState() => _QuestionCountdownState();
}

class _QuestionCountdownState extends State<QuestionCountdown> {
  Timer? _timer;
  late DateTime _startedAt;
  late int _durationSeconds;
  late int _remainingSeconds;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didUpdateWidget(covariant QuestionCountdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.durationInSeconds != widget.durationInSeconds) {
      _timer?.cancel();
      _start();
    }
  }

  void _start() {
    _startedAt = DateTime.now();
    _durationSeconds = widget.durationInSeconds.clamp(0, 3600).toInt();
    _remainingSeconds = _durationSeconds;
    if (_remainingSeconds == 0) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final elapsed = DateTime.now().difference(_startedAt).inSeconds;
      final remaining = (_durationSeconds - elapsed).clamp(0, 3600).toInt();
      if (remaining == _remainingSeconds) return;
      setState(() => _remainingSeconds = remaining);
      if (remaining == 0) {
        _timer?.cancel();
        widget.onCompleted?.call();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final minutes = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_remainingSeconds % 60).toString().padLeft(2, '0');
    final label = '$minutes:$seconds';
    final colors = Theme.of(context).colorScheme;
    final color = _remainingSeconds <= 10 ? colors.error : colors.primary;

    return Semantics(
      label: 'Time remaining: $label',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.timer_outlined, size: 20, color: color),
              const SizedBox(width: 8),
              Text(
                label,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(color: color, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
