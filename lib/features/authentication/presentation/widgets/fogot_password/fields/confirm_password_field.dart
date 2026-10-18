import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../providers/reset_password_provider.dart';

class ConfirmPasswordField extends ConsumerWidget {
  const ConfirmPasswordField({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TextFormField(
      decoration: const InputDecoration(labelText: 'Confirm Password'),
      obscureText: true,
      textInputAction: TextInputAction.done,
      validator: (String? value) => _validateConfirmPassword(ref, value),
      onChanged: (value) {
        ref.read(resetPasswordControllerProvider.notifier).setConfirmPassword(value);
      },
    );
  }

  String? _validateConfirmPassword(WidgetRef ref, String? value) {
    final confirmPassword = (value ?? '').trim();
    if (confirmPassword.isEmpty) {
      return 'Please confirm your password.';
    }

    final password = ref.read(resetPasswordControllerProvider.notifier).newPassword;
    if (confirmPassword != password) {
      return 'Your passwords do not match.';
    }

    return null;
  }
}