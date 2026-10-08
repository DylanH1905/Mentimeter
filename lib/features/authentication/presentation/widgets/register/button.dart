import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mentimeter/features/authentication/presentation/providers/register_provider.dart';
import 'package:mentimeter/core/themes/app_colors.dart';

class RegisterButton extends ConsumerWidget {
  final GlobalKey<FormState> formKey;
  const RegisterButton({super.key, required this.formKey});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSubmitting = ref.watch(
      registerControllerProvider.select((state) => state.isSubmitting ?? false),
    );

    return SizedBox(
      width: double.infinity,
      height: 54,
      child: FilledButton(
        onPressed: isSubmitting
            ? null
            : () {
                if (formKey.currentState?.validate() ?? false) {
                  ref.read(registerControllerProvider.notifier).submit();
                }
              },
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.green,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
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
                'Create account',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
      ),
    );
  }
}
