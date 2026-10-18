import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mentimeter/core/themes/app_colors.dart';
import 'package:mentimeter/features/authentication/presentation/providers/auth_provider.dart';
import 'package:mentimeter/features/authentication/presentation/widgets/brand.dart';
import 'package:mentimeter/features/home/presentation/widgets/home_content.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    
    if (auth.isLoading) {
      return const Scaffold(
        backgroundColor: AppColors.paper,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: auth.isAuthenticated
          ? Theme.of(context).scaffoldBackgroundColor
          : AppColors.paper,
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
                      if (auth.isAuthenticated)
                        HomeLoggedInContent(user: auth.user)
                      else
                        const HomeGuestContent(),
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
