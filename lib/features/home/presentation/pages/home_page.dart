import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:mentimeter/core/themes/app_colors.dart';
import 'package:mentimeter/features/authentication/presentation/providers/auth_provider.dart';
import 'package:mentimeter/features/authentication/presentation/widgets/brand.dart';
import 'package:mentimeter/features/home/presentation/widgets/hone_cta.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final isLoggedIn = auth.isAuthenticated;
    final user = auth.user;
    final role = user?.role.trim().toLowerCase() ?? '';

    final isAdmin = role == 'admin';
    final isHost = role == 'host' || isAdmin;

    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 850;

            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 48 : 22,
                vertical: 32,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const AppBrand(),
                      const SizedBox(height: 36),

                      if (isLoggedIn) ...[
                        _buildAccountCard(
                          context: context,
                          ref: ref,
                          name: user?.displayName ?? 'User',
                          email: user?.email ?? '',
                          role: user?.role ?? 'User',
                        ),
                        const SizedBox(height: 32),

                        Text(
                          isAdmin
                              ? 'Admin workspace'
                              : isHost
                              ? 'Ready to host?'
                              : 'Welcome to Mentimeter',
                          style: const TextStyle(
                            color: AppColors.ink,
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
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 15,
                          ),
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
                                    'Trang quản lý presentation chưa được cấu hình.',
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

                        OutlinedButton.icon(
                          onPressed: () async {
                            ref.read(authControllerProvider.notifier).logout();

                            if (context.mounted) {
                              context.go('/');
                            }
                          },
                          icon: const Icon(Icons.logout_rounded),
                          label: const Text('Sign out'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.ink,
                            minimumSize: const Size(double.infinity, 48),
                            side: const BorderSide(color: AppColors.muted),
                          ),
                        ),
                      ] else ...[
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
                          style: TextStyle(
                            color: AppColors.muted,
                            fontSize: 15,
                          ),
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
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildAccountCard({
    required BuildContext context,
    required WidgetRef ref,
    required String name,
    required String email,
    required String role,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.green.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: AppColors.green,
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : 'U',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.muted, fontSize: 13),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.green.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    role,
                    style: const TextStyle(
                      color: AppColors.green,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Account menu',
            onSelected: (value) async {
              if (value == 'logout') {
                ref.read(authControllerProvider.notifier).logout();

                if (context.mounted) {
                  context.go('/');
                }
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout_rounded),
                    SizedBox(width: 10),
                    Text('Sign out'),
                  ],
                ),
              ),
            ],
            child: const Padding(
              padding: EdgeInsets.all(8),
              child: Icon(Icons.more_vert_rounded, color: AppColors.ink),
            ),
          ),
        ],
      ),
    );
  }
}
