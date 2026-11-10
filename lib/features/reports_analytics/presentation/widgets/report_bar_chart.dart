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

/// Word cloud widget - displays words sized by frequency.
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
    // Count word frequencies
    final freq = <String, int>{};
    for (final w in words) {
      final key = w.trim().toLowerCase();
      if (key.isNotEmpty) freq[key] = (freq[key] ?? 0) + 1;
    }
    final sorted = freq.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top = sorted.take(30).toList();
    final maxFreq = top.isEmpty ? 1 : top.first.value;

    const colors = [
      AppColors.green,
      AppColors.coral,
      Color(0xFF7B6FAE),
      Color(0xFF2E9E8A),
      Color(0xFFBF7A30),
    ];

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 10,
      runSpacing: 10,
      children: [
        for (var i = 0; i < top.length; i++) ...[
          _WordChip(
            word: top[i].key,
            count: top[i].value,
            maxCount: maxFreq,
            color: colors[i % colors.length],
          ),
        ],
      ],
    );
  }
}

class _WordChip extends StatelessWidget {
  const _WordChip({
    required this.word,
    required this.count,
    required this.maxCount,
    required this.color,
  });

  final String word;
  final int count;
  final int maxCount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scale = 0.7 + (count / maxCount) * 0.9; // 0.7 to 1.6
    final fontSize = (13 * scale).clamp(11.0, 24.0);
    return Tooltip(
      message: '$count response${count == 1 ? '' : 's'}',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Text(
          word,
          style: TextStyle(
            color: color,
            fontSize: fontSize,
            fontWeight: count == maxCount ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }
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
          Icon(Icons.format_quote_rounded, size: 20, color: AppColors.green.withOpacity(0.6)),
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
