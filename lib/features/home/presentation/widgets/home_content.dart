import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:mentimeter/core/themes/app_colors.dart';
import 'package:mentimeter/features/authentication/data/models/auth_model.dart';
import 'package:mentimeter/features/home/presentation/widgets/home_account_card.dart';
import 'package:mentimeter/features/home/presentation/widgets/hone_cta.dart';

class HomeLoggedInContent extends StatelessWidget {
  const HomeLoggedInContent({super.key, required this.user});

  final AuthModel? user;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final role = user?.role.trim().toLowerCase() ?? '';
    final isAdmin = role == 'admin';
    final isHost = role == 'host' || isAdmin;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeAccountCard(
          name: user?.displayName ?? 'User',
          email: user?.email ?? '',
          role: user?.role ?? 'User',
          avatar: user?.avatar ?? '',
        ),
        const SizedBox(height: 32),
        Text(
          isAdmin
              ? 'Admin workspace'
              : isHost
              ? 'Ready to host?'
              : 'Welcome to Mentimeter',
          style: TextStyle(
            color: colors.onSurface,
            fontSize: 28,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          isAdmin
              ? 'Manage your Mentimeter experience.'
              : isHost
              ? 'Start hosting your next presentation.'
              : 'Join a live session or explore Mentimeter.',
          style: TextStyle(color: colors.onSurfaceVariant, fontSize: 15),
        ),
        const SizedBox(height: 28),
        if (isHost) ...[
          HomeCta(
            icon: Icons.present_to_all_rounded,
            title: isAdmin ? 'Admin tools' : 'Host',
            subtitle: isAdmin
                ? 'Administration features'
                : 'Create and manage presentations',
            color: AppColors.coral,
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Trang quáº£n lÃ½ presentation chÆ°a Ä‘Æ°á»£c cáº¥u hÃ¬nh.',
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
        ],
        HomeCta(
          icon: Icons.groups_rounded,
          title: 'Audience',
          subtitle: 'Join a live session with a code or QR',
          color: AppColors.green,
          onTap: () => context.go('/join'),
        ),
        const SizedBox(height: 16),
        const HomeSignOutButton(),
      ],
    );
  }
}

class HomeGuestContent extends StatelessWidget {
  const HomeGuestContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "You're joining as...",
          style: TextStyle(
            color: AppColors.ink,
            fontSize: 28,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Choose how you want to use Mentimeter.',
          style: TextStyle(color: AppColors.muted, fontSize: 15),
        ),
        const SizedBox(height: 32),
        HomeCta(
          icon: Icons.groups_rounded,
          title: 'Audience',
          subtitle: 'Join a live session with a code or QR',
          color: AppColors.green,
          onTap: () => context.go('/join'),
        ),
        const SizedBox(height: 16),
        HomeCta(
          icon: Icons.login_rounded,
          title: 'Host',
          subtitle: 'Sign in to run your presentation',
          color: AppColors.coral,
          onTap: () => context.go('/login'),
        ),
        const SizedBox(height: 16),
        HomeCta(
          icon: Icons.person_add_alt_1_rounded,
          title: 'New host? Create an account',
          subtitle: "Don't have an account yet? Sign up free",
          color: AppColors.ink,
          onTap: () => context.go('/register'),
        ),
      ],
    );
  }
}
