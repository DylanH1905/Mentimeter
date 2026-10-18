import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mentimeter/core/themes/app_colors.dart';
import 'package:mentimeter/features/authentication/presentation/widgets/register/index.dart';
import 'package:mentimeter/features/authentication/presentation/widgets/brand.dart';
import 'package:mentimeter/features/authentication/presentation/widgets/signin_link.dart';
import 'package:mentimeter/features/authentication/presentation/widgets/audience_art_work.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mentimeter/features/authentication/presentation/providers/register_provider.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    ref.listen(
      registerControllerProvider.select((state) => state.errorMessage),
      (previous, next) {
        if (next == null || next.isEmpty || next == previous) {
          return;
        }

        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(next),
              behavior: SnackBarBehavior.floating,
              backgroundColor: Colors.red.shade700,
            ),
          );
      },
    );

    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 850;
            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 48 : 22,
                vertical: isWide ? 36 : 24,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: isWide ? _buildWideLayout() : _buildNarrowLayout(),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildNarrowLayout() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppBrand(),
        const SizedBox(height: 34),
        const RegisterIntro(isCompact: true),
        const SizedBox(height: 26),
        RegisterForm(formKey: _formKey),
        const SizedBox(height: 22),
        SignInLink(onPressed: () => context.go('/login')),
      ],
    );
  }

  Widget _buildWideLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          flex: 9,
          child: Padding(
            padding: const EdgeInsets.only(right: 52),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppBrand(),
                const SizedBox(height: 66),
                const RegisterIntro(isCompact: false),
                const SizedBox(height: 40),
                const AudienceArtwork(),
              ],
            ),
          ),
        ),
        Expanded(
          flex: 8,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RegisterForm(formKey: _formKey),
              const SizedBox(height: 22),
              SignInLink(onPressed: () => context.go('/login')),
            ],
          ),
        ),
      ],
    );
  }
}
