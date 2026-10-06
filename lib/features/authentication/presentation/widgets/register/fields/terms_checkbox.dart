import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mentimeter/core/themes/app_colors.dart';

class TermsCheckbox extends ConsumerWidget {
  const TermsCheckbox({
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        Checkbox(
          value: false,
          onChanged: (value) {},
        ),
        const Expanded(
          child: Text(
            'I accept the terms and conditions',
            style: TextStyle(color: AppColors.muted, fontSize: 14),
          ),
        ),
      ],
    );
  }
}