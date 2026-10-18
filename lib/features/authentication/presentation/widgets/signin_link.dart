import 'package:flutter/material.dart';
import 'package:mentimeter/core/themes/app_colors.dart';

class SignInLink extends StatelessWidget {
  const SignInLink({super.key, required this.onPressed, this.message = "Already have an account?"});

  final VoidCallback onPressed;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          message ?? "Already have an account?",
          style: TextStyle(color: AppColors.muted, fontSize: 14),
        ),
        TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.green,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text(
            'Sign in',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}