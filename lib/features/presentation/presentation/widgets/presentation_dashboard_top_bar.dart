import 'package:flutter/material.dart';

import '../../../../core/widgets/account_menu_button.dart';

class PresentationDashboardTopBar extends StatelessWidget {
  const PresentationDashboardTopBar({
    super.key,
    required this.compact,
    required this.onBack,
  });

  final bool compact;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => Container(
    height: 68,
    padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 24),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      border: Border(bottom: BorderSide(color: Theme.of(context).colorScheme.outlineVariant)),
    ),
    child: Row(
      children: [
        IconButton(
          tooltip: 'Back to home',
          onPressed: onBack,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        if (compact)
          Expanded(
            child: Text(
              'Presentations',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
          )
        else ...[
          const SizedBox(width: 8),
          Text(
            'mentimeter',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 19,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(width: 10),
          Text('/', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          const SizedBox(width: 10),
          Text(
            'My presentations',
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w600),
          ),
        ],
        const Spacer(),
        const AccountMenuButton(),
      ],
    ),
  );
}
