import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mentimeter/core/themes/app_colors.dart';

import '../../../providers/register_provider.dart';

class TermsCheckbox extends ConsumerWidget {
  const TermsCheckbox({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        FormField<bool>(
          initialValue: ref.watch(
            registerControllerProvider.select((state) => state.termsAccepted),
          ),
          builder: (state) {
            return Checkbox(
              value: state.value,
              onChanged: (value) {
                state.didChange(value);
                ref
                    .read(registerControllerProvider.notifier)
                    .setTermsAccepted(value ?? false);
              },
            );
          },
          validator: (value) {
            if (!(value ?? false)) {
              return 'You must accept the terms and conditions.';
            }
            return "Oke";
          },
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
