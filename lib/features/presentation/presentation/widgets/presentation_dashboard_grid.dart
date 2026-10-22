import 'package:flutter/material.dart';

import '../../../../core/themes/app_colors.dart';
import 'presentation_dashboard_item.dart';

class PresentationDashboardGrid extends StatelessWidget {
  const PresentationDashboardGrid({
    super.key,
    required this.items,
    required this.columns,
    required this.onOpen,
    required this.onActions,
    required this.onStart,
  });

  final List<PresentationDashboardItem> items;
  final int columns;
  final ValueChanged<PresentationDashboardItem> onOpen;
  final ValueChanged<PresentationDashboardItem> onActions;
  final ValueChanged<PresentationDashboardItem> onStart;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    if (items.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 58, horizontal: 20),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colors.outlineVariant),
        ),
        child: Column(
          children: [
            Icon(Icons.search_off_rounded, size: 34, color: colors.onSurfaceVariant),
            SizedBox(height: 12),
            Text(
              'No presentations found',
              style: TextStyle(
                color: colors.onSurface,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
            SizedBox(height: 5),
            Text(
              'Try a different search or clear your filters.',
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 16.0;
        final width =
            (constraints.maxWidth - (columns - 1) * spacing) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final item in items)
              SizedBox(
                width: width,
                child: _PresentationCard(
                  item: item,
                  onTap: () => onOpen(item),
                  onActions: () => onActions(item),
                  onStart: () => onStart(item),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _PresentationCard extends StatelessWidget {
  const _PresentationCard({
    required this.item,
    required this.onTap,
    required this.onActions,
    required this.onStart,
  });

  final PresentationDashboardItem item;
  final VoidCallback onTap;
  final VoidCallback onActions;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surface,
    borderRadius: BorderRadius.circular(15),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _PresentationCardArtwork(item: item, onActions: onActions),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 12, 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 13),
                  Wrap(
                    spacing: 6,
                    children: [
                      for (final tag in item.tags.take(2))
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            tag,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 13),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: onStart,
                      icon: Icon(
                        item.hasActiveSession ? Icons.stop_rounded : Icons.play_arrow_rounded,
                        size: 18,
                      ),
                      label: Text(item.hasActiveSession ? 'Stop session' : 'Start session'),
                      style: item.hasActiveSession
                          ? FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error)
                          : null,
                    ),
                  ),
                  const SizedBox(height: 13),
                  Row(
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        size: 14,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          item.edited,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.person_outline_rounded,
                        size: 16,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _PresentationCardArtwork extends StatelessWidget {
  const _PresentationCardArtwork({required this.item, required this.onActions});

  final PresentationDashboardItem item;
  final VoidCallback onActions;

  @override
  Widget build(BuildContext context) => Container(
    height: 132,
    width: double.infinity,
    decoration: BoxDecoration(
      color: item.tint,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
    ),
    child: Stack(
      children: [
        Positioned(
          left: 20,
          top: 18,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .8),
              borderRadius: BorderRadius.circular(7),
            ),
            child: Text(
              item.category,
              style: const TextStyle(
                color: AppColors.ink,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        Center(
          child: Icon(
            item.icon,
            size: 46,
            color: AppColors.green.withValues(alpha: .72),
          ),
        ),
        Positioned(
          right: 10,
          top: 8,
          child: IconButton(
            onPressed: onActions,
            icon: const Icon(Icons.more_horiz_rounded),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withValues(alpha: .8),
              foregroundColor: AppColors.ink,
              visualDensity: VisualDensity.compact,
            ),
          ),
        ),
      ],
    ),
  );
}
