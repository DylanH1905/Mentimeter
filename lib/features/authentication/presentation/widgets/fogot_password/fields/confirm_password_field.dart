import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../providers/reset_password_provider.dart';

class ConfirmPasswordField extends ConsumerStatefulWidget {
  const ConfirmPasswordField({super.key});

  @override
  ConsumerState<ConfirmPasswordField> createState() =>
      _ConfirmPasswordFieldState();
}

class _ConfirmPasswordFieldState extends ConsumerState<ConfirmPasswordField> {
  bool _obscurePassword = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      decoration: InputDecoration(
        labelText: 'Confirm Password',
        suffixIcon: IconButton(
          tooltip: _obscurePassword ? 'Show password' : 'Hide password',
          icon: Icon(
            _obscurePassword
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
          ),
          onPressed: () {
            setState(() {
              _obscurePassword = !_obscurePassword;
            });
          },
        ),
      ),
      obscureText: _obscurePassword,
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