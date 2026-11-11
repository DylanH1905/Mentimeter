import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../themes/app_colors.dart';
import '../../features/authentication/presentation/providers/auth_provider.dart';

class AccountMenuButton extends ConsumerWidget {
  const AccountMenuButton({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final avatar = user?.avatar.trim() ?? '';
    final name = user?.displayName.trim() ?? '';

    return PopupMenuButton<String>(
      tooltip: 'Account menu',
      position: PopupMenuPosition.under,
      onSelected: (value) async {
        if (value == 'reports') {
          context.go('/reports');
        } else if (value == 'settings') {
          context.go('/profile');
        } else if (value == 'sign_out') {
          await ref.read(authControllerProvider.notifier).logout();
          if (context.mounted) context.go('/');
        }
      },
      itemBuilder: (_) => const [
        PopupMenuItem(
          value: 'reports',
          child: Row(
            children: [
              Icon(Icons.analytics_outlined),
              SizedBox(width: 10),
              Text('Reports & History'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'settings',
          child: Row(
            children: [
              Icon(Icons.settings_outlined),
              SizedBox(width: 10),
              Text('Settings'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'sign_out',
          child: Row(
            children: [
              Icon(Icons.logout_rounded),
              SizedBox(width: 10),
              Text('Sign out'),
            ],
          ),
        ),
      ],
      child:
          child ??
          Padding(
            padding: const EdgeInsets.all(8),
            child: CircleAvatar(
              radius: 17,
              backgroundColor: AppColors.green.withValues(alpha: .12),
              child: avatar.isNotEmpty
                  ? Text(avatar, style: const TextStyle(fontSize: 19))
                  : Text(
                      name.isNotEmpty ? name[0].toUpperCase() : '?',
                      style: const TextStyle(
                        color: AppColors.green,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ),
    );
  }
}
