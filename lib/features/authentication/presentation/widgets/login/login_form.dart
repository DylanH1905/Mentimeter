import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mentimeter/core/themes/app_colors.dart';
import 'package:mentimeter/features/authentication/presentation/providers/login_provider.dart';
import 'package:mentimeter/features/authentication/presentation/widgets/login/button.dart';
import 'package:mentimeter/features/authentication/presentation/widgets/login/fields/fields.dart';

class LoginForm extends ConsumerWidget {
  final GlobalKey<FormState> formKey;

  const LoginForm({super.key, required this.formKey});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final errorMessage = ref.watch(
      loginControllerProvider.select((state) => state.errorMessage),
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 28,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Sign in to your account',
              style: TextStyle(
                color: AppColors.ink,
                fontSize: 25,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 7),
            const Text(
              'Enter your details to continue.',
              style: TextStyle(color: AppColors.muted, fontSize: 14),
            ),
            if (errorMessage != null) ...[
              const SizedBox(height: 13),
              Text(
                errorMessage,
                style: const TextStyle(color: AppColors.coral, fontSize: 13),
              ),
            ],
            const SizedBox(height: 23),
            const LoginEmailField(),
            const SizedBox(height: 15),
            const LoginPasswordField(),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => context.go('/forgot-password'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.green,
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'Forgot password?',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 7),
            LoginButton(formKey: formKey),
          ],
        ),
      ),
    );
  }
}
