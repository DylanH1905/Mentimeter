import 'package:flutter/material.dart';

import '../../../../../core/themes/app_colors.dart';

class SlideBuilderTopBar extends StatelessWidget {
  const SlideBuilderTopBar({
    super.key,
    required this.presentationName,
    required this.onAddSlide,
    required this.onDone,
  });

  final String presentationName;
  final VoidCallback onAddSlide;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) => Container(
        height: 68,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(bottom: BorderSide(color: AppColors.border)),
        ),
        child: Row(children: [
          IconButton(
            onPressed: () => Navigator.maybePop(context),
            icon: const Icon(Icons.arrow_back_rounded),
            tooltip: 'Back',
          ),
          const SizedBox(width: 8),
          const Icon(Icons.slideshow_rounded, color: AppColors.green),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              presentationName,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const Icon(Icons.cloud_done_outlined,
              size: 18, color: AppColors.muted),
          const SizedBox(width: 7),
          const Text('All changes saved',
              style: TextStyle(color: AppColors.muted, fontSize: 13)),
          const SizedBox(width: 16),
          OutlinedButton.icon(
            onPressed: onAddSlide,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add slide'),
          ),
          const SizedBox(width: 10),
          FilledButton(
            onPressed: onDone,
            style: FilledButton.styleFrom(backgroundColor: AppColors.green),
            child: const Text('Done'),
          ),
        ]),
      );
}
