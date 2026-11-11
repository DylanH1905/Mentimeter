import 'package:flutter/material.dart';

class HostMultipleChoiceWidget extends StatelessWidget {
  const HostMultipleChoiceWidget({
    super.key,
    required this.options,
    required this.optionImageUrls,
    required this.optionCounts,
    required this.correctOptions,
  });

  final List options;
  final List optionImageUrls;
  final List<int> optionCounts;
  final List<int> correctOptions;

  @override
  Widget build(BuildContext context) {
    if (options.isEmpty) {
      return const Text(
        'No answer options configured.',
        style: TextStyle(color: Colors.white70),
      );
    }

    final counts = List<int>.generate(
      options.length,
      (index) => index < optionCounts.length ? optionCounts[index] : 0,
    );
    final maxCount = counts.fold<int>(0, (max, count) => count > max ? count : max);
    final totalVotes = counts.fold<int>(0, (total, count) => total + count);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < options.length; index++) ...[
          _OptionResultBar(
            label: options[index].toString(),
            imageUrl: index < optionImageUrls.length &&
                    optionImageUrls[index] is String
                ? optionImageUrls[index] as String
                : null,
            count: counts[index],
            totalVotes: totalVotes,
            maxCount: maxCount,
            isCorrect: correctOptions.contains(index),
          ),
          if (index < options.length - 1) const SizedBox(height: 12),
        ],
        const SizedBox(height: 8),
        Text(
          '$totalVotes ${totalVotes == 1 ? 'vote' : 'votes'}',
          textAlign: TextAlign.end,
          style: const TextStyle(color: Colors.white60, fontSize: 12),
        ),
      ],
    );
  }
}

class _OptionResultBar extends StatelessWidget {
  const _OptionResultBar({
    required this.label,
    required this.imageUrl,
    required this.count,
    required this.totalVotes,
    required this.maxCount,
    required this.isCorrect,
  });

  final String label;
  final String? imageUrl;
  final int count;
  final int totalVotes;
  final int maxCount;
  final bool isCorrect;

  @override
  Widget build(BuildContext context) {
    final fraction = maxCount == 0 ? 0.0 : count / maxCount;
    final percentage = totalVotes == 0 ? 0 : (count * 100 / totalVotes).round();
    final color = isCorrect ? const Color(0xFFD8F078) : const Color(0xFF91A49A);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            if (isCorrect) ...[
              const Icon(Icons.check_circle, color: Color(0xFFD8F078), size: 18),
              const SizedBox(width: 8),
            ],
            if (imageUrl != null && imageUrl!.isNotEmpty) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: Image.network(
                  imageUrl!,
                  width: 32,
                  height: 32,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const Icon(
                    Icons.broken_image_outlined,
                    color: Colors.white54,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 14),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '$count ($percentage%)',
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LayoutBuilder(
            builder: (context, constraints) => Stack(
              children: [
                Container(
                  height: 10,
                  color: Colors.white.withValues(alpha: .12),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 350),
                  width: constraints.maxWidth * fraction,
                  height: 10,
                  color: color,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
