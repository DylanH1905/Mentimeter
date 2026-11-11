import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:mentimeter/core/themes/app_colors.dart';

/// Renders a horizontal bar chart for multiple choice or scale questions.
class ReportBarChart extends StatelessWidget {
  const ReportBarChart({super.key, required this.answerCounts});

  final Map<String, int> answerCounts;

  @override
  Widget build(BuildContext context) {
    if (answerCounts.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text('No responses yet.'),
        ),
      );
    }
    final maxVal = answerCounts.values.fold(0, (a, b) => a > b ? a : b);
    final total = answerCounts.values.fold(0, (a, b) => a + b);
    final entries = answerCounts.entries.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final entry in entries) ...[
          _BarRow(
            label: entry.key,
            count: entry.value,
            total: total,
            maxValue: maxVal == 0 ? 1 : maxVal,
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _BarRow extends StatelessWidget {
  const _BarRow({
    required this.label,
    required this.count,
    required this.total,
    required this.maxValue,
  });

  final String label;
  final int count;
  final int total;
  final int maxValue;

  @override
  Widget build(BuildContext context) {
    final pct = total == 0 ? 0.0 : count / total;
    final barFraction = count / maxValue;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  color: AppColors.ink,
                  fontSize: 13,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '$count (${(pct * 100).toStringAsFixed(0)}%)',
              style: const TextStyle(color: AppColors.muted, fontSize: 13),
            ),
          ],
        ),
        const SizedBox(height: 4),
        LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              children: [
                Container(
                  height: 10,
                  width: constraints.maxWidth,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeOut,
                  height: 10,
                  width: constraints.maxWidth * barFraction,
                  decoration: BoxDecoration(
                    color: AppColors.green,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// Places the most frequent word at the center and spirals remaining words out.
class ReportWordCloud extends StatelessWidget {
  const ReportWordCloud({super.key, required this.words});

  final List<String> words;

  @override
  Widget build(BuildContext context) {
    if (words.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text('No responses yet.'),
        ),
      );
    }
    final freq = <String, int>{};
    final displayWords = <String, String>{};
    for (final w in words) {
      final key = w.trim().toLowerCase();
      if (key.isNotEmpty) {
        freq[key] = (freq[key] ?? 0) + 1;
        displayWords.putIfAbsent(key, () => w.trim());
      }
    }
    final cloudWords =
        freq.entries
            .map((entry) => MapEntry(displayWords[entry.key]!, entry.value))
            .toList()
          ..sort((a, b) {
            final byCount = b.value.compareTo(a.value);
            return byCount != 0 ? byCount : a.key.compareTo(b.key);
          });

    return SizedBox(
      height: 320,
      width: double.infinity,
      child: CustomPaint(
        painter: _WordCloudPainter(
          words: cloudWords.take(30).toList(),
          textDirection: Directionality.of(context),
          baseStyle:
              Theme.of(context).textTheme.bodyLarge
                  ?.copyWith(fontWeight: FontWeight.w600) ??
              const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _WordCloudPainter extends CustomPainter {
  _WordCloudPainter({
    required this.words,
    required this.textDirection,
    required this.baseStyle,
  });

  final List<MapEntry<String, int>> words;
  final TextDirection textDirection;
  final TextStyle baseStyle;

  static const _colors = [
    AppColors.green,
    AppColors.coral,
    Color(0xFF7B6FAE),
    Color(0xFF2E9E8A),
    Color(0xFFBF7A30),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (words.isEmpty || size.isEmpty) return;

    final maxCount = words.first.value;
    final placed = <Rect>[];
    final center = Offset(size.width / 2, size.height / 2);
    final maxFontSize = (size.width * 0.12).clamp(22.0, 48.0).toDouble();
    const minFontSize = 12.0;

    for (var index = 0; index < words.length; index++) {
      final word = words[index];
      var fontSize =
          minFontSize +
          (maxFontSize - minFontSize) *
              (word.value / maxCount).clamp(0.0, 1.0).toDouble();
      var textPainter = TextPainter(
        text: TextSpan(
          text: word.key,
          style: baseStyle.copyWith(
            color: _colors[index % _colors.length],
            fontSize: fontSize,
            fontWeight: index == 0 ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
        textDirection: textDirection,
        maxLines: 1,
      )..layout();
      final maxWordWidth = math.max(size.width - 8, 0.0);
      if (maxWordWidth == 0) return;
      if (textPainter.width > maxWordWidth) {
        fontSize *= maxWordWidth / textPainter.width;
        textPainter = TextPainter(
          text: TextSpan(
            text: word.key,
            style: baseStyle.copyWith(
              color: _colors[index % _colors.length],
              fontSize: fontSize,
              fontWeight: index == 0 ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
          textDirection: textDirection,
          maxLines: 1,
        )..layout();
      }

      final position = index == 0
          ? center
          : _findSpiralPosition(size, center, textPainter.size, placed);
      if (position == null) continue;

      final textRect = Rect.fromCenter(
        center: position,
        width: textPainter.width,
        height: textPainter.height,
      );
      placed.add(textRect.inflate(3));
      textPainter.paint(canvas, Offset(textRect.left, textRect.top));
    }
  }

  Offset? _findSpiralPosition(
    Size size,
    Offset center,
    Size wordSize,
    List<Rect> placed,
  ) {
    const angleStep = 0.24;
    const radiusGrowth = 2.8;
    final maxRadius = size.shortestSide * 0.48;

    for (var step = 1; step <= 2400; step++) {
      final angle = step * angleStep;
      final radius = radiusGrowth * angle;
      if (radius > maxRadius) return null;

      final candidate = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      final rect = Rect.fromCenter(
        center: candidate,
        width: wordSize.width,
        height: wordSize.height,
      );
      if (rect.left < 4 ||
          rect.top < 4 ||
          rect.right > size.width - 4 ||
          rect.bottom > size.height - 4) {
        continue;
      }
      if (placed.every((other) => !other.overlaps(rect.inflate(3)))) {
        return candidate;
      }
    }
    return null;
  }

  @override
  bool shouldRepaint(covariant _WordCloudPainter oldDelegate) =>
      oldDelegate.words != words ||
      oldDelegate.textDirection != textDirection ||
      oldDelegate.baseStyle != baseStyle;
}

/// Open-ended response list.
class ReportOpenEndedList extends StatelessWidget {
  const ReportOpenEndedList({super.key, required this.answers});

  final List<String> answers;

  @override
  Widget build(BuildContext context) {
    if (answers.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text('No responses yet.'),
        ),
      );
    }
    return Column(
      children: [
        for (var i = 0; i < answers.length; i++) ...[
          _AnswerCard(answer: answers[i], index: i),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _AnswerCard extends StatelessWidget {
  const _AnswerCard({required this.answer, required this.index});

  final String answer;
  final int index;

  @override
  Widget build(BuildContext context) {
    final isEven = index % 2 == 0;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isEven ? AppColors.field : AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.format_quote_rounded,
            size: 20,
            color: AppColors.green.withOpacity(0.6),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              answer,
              style: const TextStyle(color: AppColors.ink, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

// Re-export convenience - type chip
class SlideTypeChip extends StatelessWidget {
  const SlideTypeChip({super.key, required this.type});

  final String type;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (type) {
      'multiple_choice' => ('Multiple Choice', const Color(0xFF2E9E8A)),
      'word_cloud' => ('Word Cloud', AppColors.coral),
      'scale' => ('Scale', const Color(0xFF7B6FAE)),
      'open_ended' => ('Open-ended', AppColors.muted),
      _ => (type, AppColors.muted),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}
