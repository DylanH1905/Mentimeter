import 'package:flutter/material.dart';

import '../../../../../core/themes/app_colors.dart';

class SlideBuilderPreview extends StatelessWidget {
  const SlideBuilderPreview({
    super.key,
    required this.type,
    required this.question,
    required this.options,
    required this.optionImageUrls,
    required this.allowMultiple,
    required this.showResults,
    required this.showLabels,
    required this.scaleMin,
    required this.scaleMax,
    required this.scaleStyle,
    required this.slideNumber,
    required this.slideCount,
    required this.backgroundImage,
  });

  final String type;
  final String question;
  final List<String> options;
  final List<String> optionImageUrls;
  final bool allowMultiple;
  final bool showResults;
  final bool showLabels;
  final int scaleMin;
  final int scaleMax;
  final String scaleStyle;
  final int slideNumber;
  final int slideCount;
  final String? backgroundImage;

  String get _subtitle => switch (type) {
    'Multiple Choice' => 'Choose one or more answers',
    'Word Cloud' => 'Collect short, memorable responses',
    'Rating / Scale' => 'Measure opinions on a scale',
    'Q&A' => 'Ask and upvote questions from the audience',
    'Ranking' => 'Show scores from earlier scored questions',
    'Luckydraw' => 'Randomly draw a winner from live participants',
    _ => 'Invite a written response',
  };

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Text(
            'LIVE PREVIEW',
            style: TextStyle(
              fontSize: 12,
              letterSpacing: 1.3,
              fontWeight: FontWeight.w800,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const Spacer(),
          Icon(
            Icons.desktop_windows_outlined,
            size: 17,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 7),
          Text(
            'Audience view',
            style: TextStyle(
              fontSize: 13,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      const SizedBox(height: 14),
      Container(
        height: 500,
        width: double.infinity,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: const Color(0xFF202D25),
          image: backgroundImage == null
              ? null
              : DecorationImage(
                  image: AssetImage(backgroundImage!),
                  fit: BoxFit.cover,
                  colorFilter: ColorFilter.mode(
                    Colors.black.withValues(alpha: .3),
                    BlendMode.darken,
                  ),
                ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
              color: Color(0x161C2820),
              blurRadius: 24,
              offset: Offset(0, 12),
            ),
          ],
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: backgroundImage == null
                    ? const Color(0xFF29372E)
                    : const Color(0xDC29372E),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withValues(alpha: .08)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 9,
                        height: 9,
                        decoration: const BoxDecoration(
                          color: AppColors.lime,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        type.toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.lime,
                          fontSize: 11,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '$slideNumber / $slideCount',
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Text(
                    question.isEmpty
                        ? 'Your question will appear here'
                        : question,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      height: 1.2,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 23),
                  _answers(),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      const Icon(
                        Icons.phone_iphone_rounded,
                        size: 15,
                        color: Colors.white54,
                      ),
                      const SizedBox(width: 7),
                      const Text(
                        'menti.com',
                        style: TextStyle(color: Colors.white54, fontSize: 12),
                      ),
                      const Spacer(),
                      Text(
                        showResults ? 'Results visible' : 'Results hidden',
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 14),
      Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.tips_and_updates_outlined,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _subtitle,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _answers() => switch (type) {
    'Multiple Choice' => Column(
      children: [
        for (var i = 0; i < options.length; i++)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .07),
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: Colors.white.withValues(alpha: .1)),
            ),
            child: Row(
              children: [
                Icon(
                  allowMultiple
                      ? Icons.check_box_outline_blank
                      : Icons.radio_button_unchecked,
                  size: 17,
                  color: Colors.white60,
                ),
                const SizedBox(width: 10),
                if (i < optionImageUrls.length &&
                    optionImageUrls[i].isNotEmpty) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Image.network(
                      optionImageUrls[i],
                      width: 42,
                      height: 42,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const SizedBox(
                        width: 42,
                        height: 42,
                        child: Icon(
                          Icons.broken_image_outlined,
                          color: Colors.white54,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Text(
                    options[i].isEmpty ? 'Option ${i + 1}' : options[i],
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
    'Word Cloud' => Container(
      height: 105,
      alignment: Alignment.center,
      child: const Wrap(
        alignment: WrapAlignment.center,
        spacing: 14,
        runSpacing: 10,
        children: [
          Text(
            'Creativity',
            style: TextStyle(
              color: AppColors.lime,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text('Focus', style: TextStyle(color: Colors.white, fontSize: 18)),
          Text(
            'Balance',
            style: TextStyle(color: Color(0xFFB5C9B8), fontSize: 15),
          ),
          Text(
            'Curiosity',
            style: TextStyle(color: Colors.white70, fontSize: 19),
          ),
        ],
      ),
    ),
    'Q&A' => Column(
      children: [
        for (final question in [
          ('What should we focus on next?', 8),
          ('How will this affect the team?', 5),
        ])
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .07),
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: Colors.white.withValues(alpha: .1)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.thumb_up_outlined,
                  color: AppColors.lime,
                  size: 17,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    question.$1,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ),
                Text(
                  '${question.$2}',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
      ],
    ),
    'Rating / Scale' => Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var n = scaleMin; n <= scaleMax; n++)
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: scaleStyle == 'Numbers'
                    ? Text(
                        '$n',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      )
                    : Icon(
                        scaleStyle == 'Stars'
                            ? Icons.star_outline
                            : Icons.favorite_border,
                        color: Colors.white,
                        size: 20,
                      ),
              ),
          ],
        ),
        if (showLabels)
          const Padding(
            padding: EdgeInsets.only(top: 9),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Low',
                  style: TextStyle(color: Colors.white54, fontSize: 11),
                ),
                Text(
                  'High',
                  style: TextStyle(color: Colors.white54, fontSize: 11),
                ),
              ],
            ),
          ),
      ],
    ),
    'Ranking' => Container(
      height: 105,
      alignment: Alignment.center,
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.leaderboard_outlined, color: AppColors.lime, size: 36),
          SizedBox(height: 8),
          Text(
            'Participant leaderboard',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ],
      ),
    ),
    'Luckydraw' => Container(
      height: 105,
      alignment: Alignment.center,
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.casino_outlined, color: AppColors.lime, size: 36),
          SizedBox(height: 8),
          Text(
            'The host starts the draw',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ],
      ),
    ),
    _ => Container(
      height: 90,
      padding: const EdgeInsets.all(13),
      alignment: Alignment.topLeft,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .07),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: Colors.white.withValues(alpha: .14)),
      ),
      child: const Text(
        'Type your answer here…',
        style: TextStyle(color: Colors.white54, fontSize: 13),
      ),
    ),
  };
}
