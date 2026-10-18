import 'package:flutter/material.dart';

class SlideBuilderTopBar extends StatelessWidget {
  const SlideBuilderTopBar({
    super.key,
    required this.presentationName,
    required this.onDone,
  });

  final String presentationName;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) => Container(
        height: 68,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          border: Border(bottom: BorderSide(color: Theme.of(context).colorScheme.outlineVariant)),
        ),
        child: Row(children: [
          IconButton(
            onPressed: () => Navigator.maybePop(context),
            icon: const Icon(Icons.arrow_back_rounded),
            tooltip: 'Back',
          ),
          const SizedBox(width: 8),
          Icon(Icons.slideshow_rounded, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              presentationName,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Icon(Icons.cloud_done_outlined,
              size: 18, color: Theme.of(context).colorScheme.onSurfaceVariant),
          const SizedBox(width: 7),
          Text('All changes saved',
              style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13)),
          const SizedBox(width: 16),
          FilledButton(
            onPressed: onDone,
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.primary),
            child: const Text('Done'),
          ),
        ]),
      );
}
