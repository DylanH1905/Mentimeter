import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mentimeter/core/themes/app_colors.dart';
import 'package:mentimeter/features/authentication/presentation/widgets/brand.dart';
import 'package:mentimeter/features/home/presentation/widgets/hone_cta.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: constraints.maxWidth >= 850 ? 48 : 22,
                vertical: 32,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const AppBrand(),
                      const SizedBox(height: 40),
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
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
