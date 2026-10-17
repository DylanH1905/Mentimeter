import 'package:flutter/material.dart';
import 'package:mentimeter/core/themes/app_colors.dart';

class LoginIntro extends StatelessWidget {
  const LoginIntro({super.key, required this.isCompact});

  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Welcome\nback.',
          style: TextStyle(
            color: AppColors.ink,
            fontSize: isCompact ? 36 : 52,
            height: 1.06,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Sign in to run your next session and see live results.',
          style: TextStyle(color: AppColors.muted, fontSize: 16, height: 1.5),
        ),
      ],
    );
  }
}
