import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mentimeter/core/themes/app_colors.dart';
import 'package:mentimeter/features/authentication/presentation/providers/reset_password_provider.dart';
import 'package:mentimeter/features/authentication/presentation/widgets/fogot_password/fields/fields.dart';
import 'package:mentimeter/features/authentication/presentation/widgets/fogot_password/reset_button.dart';

class ResetPasswordForm extends ConsumerWidget {
  final GlobalKey<FormState> formKey;

  const ResetPasswordForm({super.key, required this.formKey});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final errorMessage = ref.watch(
      resetPasswordControllerProvider.select((state) => state.errorMessage),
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
              'Reset your password',
              style: TextStyle(
                color: AppColors.ink,
                fontSize: 25,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 7),
            const Text(
              'If you have forgotten your password, enter your email address and we will send you a link to reset it.',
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
            const PasswordField(),
            const SizedBox(height: 10),
            const ConfirmPasswordField(),
            const SizedBox(height: 23),
            ResetPasswordButton(formKey: formKey),
          ],
        ),
      ),
    );
  }
}
