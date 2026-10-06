import 'package:flutter/material.dart';
import 'package:mentimeter/core/themes/app_colors.dart';

class RegisterIntro extends StatelessWidget {
  const RegisterIntro({super.key, required this.isCompact});

  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Make every\nvoice count.',
          style: TextStyle(
            color: AppColors.ink,
            fontSize: isCompact ? 36 : 52,
            height: 1.06,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Create your presenter account and bring your next session to life.',
          style: TextStyle(color: AppColors.muted, fontSize: 16, height: 1.5),
        ),
      ],
    );
  }
}