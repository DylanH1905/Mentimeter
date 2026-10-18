import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mentimeter/core/themes/app_colors.dart';
import 'package:mentimeter/features/authentication/presentation/providers/reset_password_provider.dart';
import 'package:mentimeter/features/authentication/presentation/widgets/fogot_password/reset_password_form.dart';
import 'package:mentimeter/features/authentication/presentation/widgets/widgets.dart';

class ResetPasswordPage extends ConsumerStatefulWidget {
  const ResetPasswordPage({
    super.key,
    required this.email,
    required this.token,
  });

  final String email;
  final String token;

  @override
  ConsumerState<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends ConsumerState<ResetPasswordPage> {
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      if (!mounted) return;

      final controller = ref.read(resetPasswordControllerProvider.notifier);

      controller.setEmail(widget.email);
      controller.setToken(widget.token);
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(
      resetPasswordControllerProvider.select((state) => state.errorMessage),
      (previous, next) {
        if (next == null || next.isEmpty || next == previous) {
          return;
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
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

  Widget _buildWideLayout() {
    return Row(
      children: [
        const Expanded(child: AppBrand()),
        const SizedBox(width: 40),
        Expanded(child: ResetPasswordForm(formKey: _formKey)),
        const SizedBox(width: 20),
        SignInLink(onPressed: () => context.go('/login'), message: "Back to sign in"),
      ],
    );
  }

  Widget _buildNarrowLayout() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppBrand(),
        const SizedBox(height: 30),
        ResetPasswordForm(formKey: _formKey),
        const SizedBox(height: 30),
        SignInLink(onPressed: () => context.go('/login'), message: "Back to sign in"),
      ],
    );
  }
}
