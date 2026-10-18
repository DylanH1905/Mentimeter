import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mentimeter/features/authentication/presentation/providers/reset_password_provider.dart';

class PasswordField extends ConsumerWidget {
  const PasswordField({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TextFormField(
      decoration: const InputDecoration(labelText: 'Password'),
      obscureText: true,
      textInputAction: TextInputAction.next,
      validator: _validatePassword,
      onChanged: (value) {
        ref.read(resetPasswordControllerProvider.notifier).setNewPassword(value);
      },
    );
  }

  String? _validatePassword(String? value) {
    final password = (value ?? '').trim();

    if (password.length < 8) return 'Use at least 8 characters.';

    if (!RegExp(r'[A-Z]').hasMatch(password)) {
      return 'Include at least one uppercase letter.';
    }

    if (!RegExp(r'[a-z]').hasMatch(password)) {
      return 'Include at least one lowercase letter.';
    }

    if (!RegExp(r'[0-9]').hasMatch(password)) {
      return 'Include at least one number.';
    }

    if (!RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=~`\[\]\\/;]').hasMatch(password)) {
      return 'Include at least one special character.';
    }

    return null;
  }
}
