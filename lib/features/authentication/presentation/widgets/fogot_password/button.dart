import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mentimeter/core/themes/app_colors.dart';
import 'package:mentimeter/features/authentication/presentation/providers/forgot_password_provider.dart';

class ForgotPasswordButton extends ConsumerWidget {
  final GlobalKey<FormState> formKey;
  const ForgotPasswordButton({super.key, required this.formKey});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSubmitting = ref.watch(
      forgotPasswordControllerProvider.select((state) => state.isLoading),
    );

    return SizedBox(
      width: double.infinity,
      height: 54,
      child: FilledButton(
        onPressed: isSubmitting
            ? null
            : () async {
                if (formKey.currentState?.validate() ?? false) {
                  final success = await ref
                      .read(forgotPasswordControllerProvider.notifier)
                      .submit();
                  if (success && context.mounted) {
                    context.go('/');
                  }
                }
              },
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.green,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(9),
          ),
        ),
        child: isSubmitting
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Text(
                'Send reset link',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
      ),
    );
  }
}
