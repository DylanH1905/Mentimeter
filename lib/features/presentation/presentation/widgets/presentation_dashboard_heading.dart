import 'package:flutter/material.dart';


class PresentationDashboardHeading extends StatelessWidget {
  const PresentationDashboardHeading({
    super.key,
    required this.compact,
    required this.onCreate,
  });

  final bool compact;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final intro = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your workspace',
          style: TextStyle(
            color: colors.primary,
            fontSize: 13,
            fontWeight: FontWeight.w700,
            letterSpacing: .5,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          'Presentations',
          style: TextStyle(
            color: colors.onSurface,
            fontSize: compact ? 28 : 32,
            fontWeight: FontWeight.w800,
            letterSpacing: -1,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          'Find and organize all your presentations in one place.',
          style: TextStyle(color: colors.onSurfaceVariant, fontSize: 15),
        ),
      ],
    );
    final createButton = FilledButton.icon(
      onPressed: onCreate,
      icon: const Icon(Icons.add_rounded),
      label: const Text('New presentation'),
      style: FilledButton.styleFrom(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );

    if (compact) {
      return intro;
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: intro),
        createButton,
      ],
    );
  }
}
